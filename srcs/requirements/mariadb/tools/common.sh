#!/bin/sh

fail() {
    printf '%s\n' "MariaDB: $*" >&2
    exit 1
}

validate_database_settings() {
    case "${DB_NAME:-}" in
        ''|*[!a-zA-Z0-9_]*) fail 'DB_NAME must contain only letters, digits, or underscores.' ;;
        mysql|information_schema|performance_schema|sys) fail 'Choose an application database name.' ;;
    esac
    case "${DB_USER:-}" in
        ''|*[!a-zA-Z0-9_]*) fail 'DB_USER must contain only letters, digits, or underscores.' ;;
        root|mysql) fail 'Choose a dedicated application SQL user.' ;;
    esac
    [ "${#DB_NAME}" -le 64 ] || fail 'DB_NAME is too long.'
    [ "${#DB_USER}" -le 32 ] || fail 'DB_USER is too long.'
}

# Set a shell variable, never log the value or export it to a process environment.
# The generated hex format also makes interpolation into SQL/client files safe.
read_hex_secret() {
    [ -r "$1" ] || fail 'A required secret file cannot be read.'
    secret=$(cat "$1")
    case "$secret" in
        ''|*[!0-9a-fA-F]*) fail 'Database secrets must be generated as 64 hexadecimal characters.' ;;
    esac
    [ "${#secret}" -eq 64 ] || fail 'Database secrets must be generated as 64 hexadecimal characters.'
}
