#!/bin/sh
set -eu
curl --fail --silent --show-error --noproxy '*' \
    --connect-timeout 2 --max-time 5 --tlsv1.2 \
    --cacert /run/secrets/tls_certificate \
    --resolve "$DOMAIN_NAME:443:127.0.0.1" \
    --output /dev/null "https://$DOMAIN_NAME/"
