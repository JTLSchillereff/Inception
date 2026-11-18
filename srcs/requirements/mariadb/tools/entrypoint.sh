#!/bin/sh
set -eu

. /usr/local/lib/inception-db.sh
validate_database_settings
read_hex_secret /run/secrets/db_root_password
root_password=$secret
read_hex_secret /run/secrets/db_password
db_password=$secret
unset secret

install -d -o mysql -g mysql -m 0750 /var/lib/mysql
install -d -o mysql -g mysql -m 0755 /run/mysqld
marker=/var/lib/mysql/.inception-initialized

if [ ! -f "$marker" ]; then
    # Refuse to reset or adopt an existing/partly initialized database silently.
    [ -z "$(find /var/lib/mysql -mindepth 1 -maxdepth 1 -print -quit)" ] \
        || fail 'Data exists without the initialization marker. Preserve it and investigate the previous startup.'

    printf '%s\n' 'MariaDB: initializing an empty data volume.'
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql \
        --auth-root-authentication-method=socket --skip-test-db > /dev/null

    bootstrap_socket=/run/mysqld/bootstrap.sock
    mariadbd --skip-networking --socket="$bootstrap_socket" \
        --pid-file=/run/mysqld/bootstrap.pid &
    bootstrap_pid=$!
    cleanup() {
        if kill -0 "$bootstrap_pid" 2>/dev/null; then
            kill -TERM "$bootstrap_pid" 2>/dev/null || :
            wait "$bootstrap_pid" 2>/dev/null || :
        fi
    }
    trap cleanup EXIT
    trap 'exit 143' HUP INT TERM

    attempt=0
    until timeout 2s mariadb --no-defaults --protocol=socket --socket="$bootstrap_socket" \
        --user=root --execute='SELECT 1' > /dev/null 2>&1; do
        kill -0 "$bootstrap_pid" 2>/dev/null || fail 'Bootstrap server stopped unexpectedly.'
        attempt=$((attempt + 1))
        [ "$attempt" -lt 30 ] || fail 'Bootstrap server did not become ready within 30 attempts.'
        sleep 1
    done

    # Client SQL errors may echo statements containing passwords; suppress that
    # stream and emit a generic failure instead. SQL is sent via standard input.
    grant_database=$(printf '%s' "$DB_NAME" | sed 's/_/\\_/g')
    if ! mariadb --no-defaults --protocol=socket --socket="$bootstrap_socket" \
        --user=root > /dev/null 2>&1 <<EOF
CREATE DATABASE \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER '$DB_USER'@'%' IDENTIFIED BY '$db_password';
GRANT ALL PRIVILEGES ON \`$grant_database\`.* TO '$DB_USER'@'%';
SET PASSWORD FOR 'root'@'localhost' = PASSWORD('$root_password');
EOF
    then
        fail 'Database/account initialization failed; preserve the volume and inspect the configuration.'
    fi

    kill -TERM "$bootstrap_pid"
    wait "$bootstrap_pid"
    trap - EXIT HUP INT TERM
    touch "$marker"
    printf '%s\n' 'MariaDB: initialization complete.'
else
    [ -d /var/lib/mysql/mysql ] || fail 'Initialization marker exists but system tables are missing.'
    printf '%s\n' 'MariaDB: preserving the existing database.'
fi

unset root_password db_password
# mariadbd stays in the foreground and drops privileges to the mysql OS user.
exec "$@"
