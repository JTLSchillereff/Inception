#!/bin/sh

# Parse the public literal hostname only; never execute a dotenv file as shell.
read_domain() {
    [ -r "$1" ] || {
        printf '%s\n' 'Create srcs/.env from the example before TLS setup.' >&2
        exit 1
    }
    domain=$(sed -n 's/^[[:space:]]*DOMAIN_NAME[[:space:]]*=[[:space:]]*//p' "$1" \
        | sed "s/[[:space:]]*#.*$//; s/[[:space:]]*$//; s/^[\"']//; s/[\"']$//")
    case "$domain" in
        ''|*[!a-zA-Z0-9.-]*)
            printf '%s\n' 'DOMAIN_NAME must contain a literal DNS hostname in srcs/.env.' >&2
            exit 1
            ;;
    esac
}
