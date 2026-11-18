#!/bin/sh
set -eu
project_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
. "$project_root/srcs/tools/domain.sh"
read_domain "$project_root/srcs/.env"
command -v openssl > /dev/null || {
    printf '%s\n' 'Install openssl in the VM before TLS setup.' >&2
    exit 1
}
fail() {
    printf '%s\n' "TLS: $*" >&2
    exit 1
}

umask 077
secret_dir=$project_root/secrets
mkdir -p "$secret_dir"
chmod 0700 "$secret_dir"
key=$secret_dir/tls_private.key
certificate=$secret_dir/tls_certificate.crt

validate_pair() {
    openssl x509 -in "$certificate" -noout -checkend 0 > /dev/null 2>&1 \
        || fail 'Certificate is expired.'
    openssl verify -CAfile "$certificate" -purpose sslserver \
        -verify_hostname "$domain" "$certificate" > /dev/null 2>&1 \
        || fail 'Certificate verification failed or the hostname does not match DOMAIN_NAME.'
    key_public=$(openssl pkey -in "$key" -passin pass: -pubout 2>/dev/null) \
        || fail 'Private key must be readable and unencrypted.'
    certificate_public=$(openssl x509 -in "$certificate" -noout -pubkey 2>/dev/null) \
        || fail 'Cannot read the certificate public key.'
    [ "$key_public" = "$certificate_public" ] || fail 'Certificate and key do not match.'
    unset key_public certificate_public
}

if [ -e "$key" ] || [ -e "$certificate" ]; then
    [ -s "$key" ] && [ -s "$certificate" ] || fail 'Existing TLS pair is incomplete; preserve it and investigate.'
    validate_pair
    chmod 0600 "$key"
    chmod 0644 "$certificate"
    printf '%s\n' "Preserved TLS certificate for $domain"
    exit 0
fi

temporary=$(mktemp -d "$secret_dir/.tls.XXXXXX")
trap 'rm -rf "$temporary"' EXIT
trap 'exit 143' HUP INT TERM
openssl req -x509 -newkey rsa:2048 -sha256 -noenc -days 365 \
    -keyout "$temporary/key" -out "$temporary/certificate" \
    -subj "/CN=$domain" \
    -addext "subjectAltName=DNS:$domain" \
    -addext 'basicConstraints=critical,CA:FALSE' \
    -addext 'keyUsage=critical,digitalSignature,keyEncipherment' \
    -addext 'extendedKeyUsage=serverAuth' 2>/dev/null \
    || fail 'Certificate generation failed.'
# Do not overwrite credentials if another setup process created them.
ln "$temporary/key" "$key"
ln "$temporary/certificate" "$certificate"
chmod 0600 "$key"
chmod 0644 "$certificate"
validate_pair
printf '%s\n' "Created self-signed TLS certificate for $domain"
