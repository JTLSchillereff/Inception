#!/bin/sh
set -eu
exec runuser -u www-data -- /usr/local/bin/wp \
    --path=/var/www/html --skip-plugins --skip-themes "$@"
