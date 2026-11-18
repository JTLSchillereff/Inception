#!/bin/sh
set -eu
case "${DOMAIN_NAME:-}" in
    ''|*[!a-zA-Z0-9.-]*)
        printf '%s\n' 'NGINX: DOMAIN_NAME must be a literal DNS hostname.' >&2
        exit 1
        ;;
esac
[ -r /run/secrets/tls_certificate ] && [ -r /run/secrets/tls_private_key ] || {
    printf '%s\n' 'NGINX: TLS certificate or private key is unavailable.' >&2
    exit 1
}

# Restrict substitution so NGINX's own $uri, $args, and FastCGI variables survive.
envsubst '$DOMAIN_NAME' < /etc/nginx/templates/inception.conf.template \
    > /etc/nginx/conf.d/inception.conf
nginx -t
exec "$@"
