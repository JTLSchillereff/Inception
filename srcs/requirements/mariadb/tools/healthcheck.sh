#!/bin/sh
set -eu

. /usr/local/lib/inception-db.sh
validate_database_settings
[ -f /var/lib/mysql/.inception-initialized ] || exit 1
read_hex_secret /run/secrets/db_password

umask 077
client_config=$(mktemp /run/mysqld/health-client.XXXXXX)
trap 'rm -f "$client_config"' EXIT
trap 'exit 143' HUP INT TERM
printf '[client]\npassword=%s\n' "$secret" > "$client_config"
unset secret

# Test real SQL access as the WordPress SQL account, not merely an open port.
mariadb --defaults-file="$client_config" --protocol=tcp \
    --host=127.0.0.1 --port=3306 --connect-timeout=3 \
    --user="$DB_USER" --database="$DB_NAME" \
    --batch --skip-column-names --execute='SELECT 1' > /dev/null 2>&1
