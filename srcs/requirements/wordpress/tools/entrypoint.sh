#!/bin/sh
set -eu

fail() {
    printf '%s\n' "WordPress: $*" >&2
    exit 1
}

for name in DB_NAME DB_USER DB_HOST DOMAIN_NAME WP_TITLE WP_ADMIN_USER WP_ADMIN_EMAIL WP_USER WP_USER_EMAIL; do
    value=$(printenv "$name") || fail "Missing setting $name."
    [ -n "$value" ] || fail "Empty setting $name."
done
case "$DOMAIN_NAME" in ''|*[!a-zA-Z0-9.-]*) fail 'Invalid website domain.' ;; esac
for value in "$WP_ADMIN_USER" "$WP_USER"; do
    case "$value" in ''|*[!a-zA-Z0-9_.-]*) fail 'Invalid website username.' ;; esac
done
case "$(printf '%s' "$WP_ADMIN_USER" | tr '[:upper:]' '[:lower:]')" in
    *admin*) fail 'The administrator username must not contain admin.' ;;
esac
[ "$WP_ADMIN_USER" != "$WP_USER" ] || fail 'Choose two different WordPress users.'
[ "$WP_ADMIN_EMAIL" != "$WP_USER_EMAIL" ] || fail 'Choose two different email addresses.'
php -r 'foreach (["WP_ADMIN_EMAIL", "WP_USER_EMAIL"] as $key) {
    if (!filter_var(getenv($key), FILTER_VALIDATE_EMAIL)) { exit(1); }
}' || fail 'Invalid WordPress email address.'

for name in db_password wp_admin_password wp_user_password; do
    file=/run/secrets/$name
    [ -r "$file" ] || fail "Cannot read secret file $name."
    value=$(cat "$file")
    case "$value" in ''|*[!0-9a-fA-F]*) fail 'Passwords must be 64 hexadecimal characters.' ;; esac
    [ "${#value}" -eq 64 ] || fail 'Passwords must be 64 hexadecimal characters.'
done
unset value

# Stage only the DB password for the www-data worker. Host secrets stay private.
install -d -o www-data -g www-data -m 0750 /run/wordpress
install -o www-data -g www-data -m 0400 /run/secrets/db_password /run/wordpress/db_password

site=/var/www/html
install -d -o www-data -g www-data -m 0755 "$site"
if [ ! -f "$site/.inception-files-ready" ]; then
    [ -z "$(find "$site" -mindepth 1 -maxdepth 1 -print -quit)" ] \
        || fail 'Website files exist without the files marker; preserve them and investigate.'
    cp -a /opt/wordpress/. "$site/"
    chown -R www-data:www-data "$site"
    install -o www-data -g www-data -m 0640 \
        /usr/local/share/inception/wp-config.php "$site/wp-config.php"
    runuser -u www-data -- php /usr/local/share/inception/create-salts.php
    touch "$site/.inception-files-ready"
fi
[ -f "$site/wp-config.php" ] && [ -f "$site/wp-salts.php" ] \
    || fail 'Existing WordPress configuration is incomplete; preserve the volume.'

attempt=0
until timeout 3s runuser -u www-data -- php /usr/local/share/inception/db-ready.php; do
    attempt=$((attempt + 1))
    [ "$attempt" -lt 30 ] || fail 'Database access did not become ready within 30 attempts.'
    sleep 1
done

if [ ! -f "$site/.inception-install-complete" ]; then
    if ! wpctl core is-installed > /dev/null 2>&1; then
        wpctl core install --url="https://$DOMAIN_NAME" --title="$WP_TITLE" \
            --admin_user="$WP_ADMIN_USER" --admin_email="$WP_ADMIN_EMAIL" \
            --skip-email --prompt=admin_password \
            < /run/secrets/wp_admin_password > /dev/null 2>&1 \
            || fail 'Initial WordPress installation failed; preserve both volumes.'
    fi
    if ! wpctl user get "$WP_USER" --field=ID > /dev/null 2>&1; then
        wpctl user create "$WP_USER" "$WP_USER_EMAIL" \
            --role=subscriber --prompt=user_pass --porcelain \
            < /run/secrets/wp_user_password > /dev/null 2>&1 \
            || fail 'Second WordPress user creation failed; preserve both volumes.'
    fi
    touch "$site/.inception-install-complete"
    printf '%s\n' 'WordPress: installation and initial user setup complete.'
else
    wpctl core is-installed > /dev/null 2>&1 \
        || fail 'Installation marker exists but WordPress tables are unavailable.'
    printf '%s\n' 'WordPress: preserving the existing website and users.'
fi

exec "$@"
