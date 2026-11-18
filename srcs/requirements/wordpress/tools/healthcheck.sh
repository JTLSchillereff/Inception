#!/bin/sh
set -eu
[ -f /var/www/html/.inception-install-complete ] || exit 1
response=$(timeout 5s env \
    SCRIPT_FILENAME=/usr/local/share/inception/health.php \
    SCRIPT_NAME=/inception-health.php REQUEST_URI=/inception-health.php \
    REQUEST_METHOD=GET SERVER_PROTOCOL=HTTP/1.1 \
    HTTP_HOST="$DOMAIN_NAME" SERVER_NAME="$DOMAIN_NAME" \
    HTTPS=on SERVER_PORT=443 \
    cgi-fcgi -bind -connect 127.0.0.1:9000 2>/dev/null)
printf '%s\n' "$response" | grep -qx 'wordpress-ready'
