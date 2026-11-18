#!/bin/sh
set -eu
project_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
. "$project_root/srcs/tools/domain.sh"
read_domain "$project_root/srcs/.env"

curl --fail --silent --show-error --noproxy '*' \
    --connect-timeout 3 --max-time 10 --tlsv1.2 \
    --cacert "$project_root/secrets/tls_certificate.crt" \
    --resolve "$domain:443:127.0.0.1" --output /dev/null \
    --write-out 'HTTPS homepage status: %{http_code}\n' "https://$domain/"
