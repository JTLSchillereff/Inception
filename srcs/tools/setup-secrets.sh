#!/bin/sh
set -eu

project_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
secret_dir=$project_root/secrets
command -v openssl > /dev/null || {
    printf '%s\n' 'Install openssl inside the VM before generating secrets.' >&2
    exit 1
}
umask 077
mkdir -p "$secret_dir"
chmod 0700 "$secret_dir"
temporary=
trap '[ -z "$temporary" ] || rm -f "$temporary"' EXIT
trap 'exit 143' HUP INT TERM

for name in db_root_password db_password wp_admin_password wp_user_password; do
    destination=$secret_dir/$name.txt
    if [ -e "$destination" ]; then
        [ -s "$destination" ] || {
            printf '%s\n' "Secret file $name.txt is empty; inspect it before continuing." >&2
            exit 1
        }
        chmod 0600 "$destination"
        printf '%s\n' "Preserved $name.txt"
        continue
    fi
    temporary=$(mktemp "$secret_dir/.generated.XXXXXX")
    openssl rand -hex 32 > "$temporary"
    # A hard link creates the destination atomically and refuses to overwrite.
    ln "$temporary" "$destination"
    rm -f "$temporary"
    temporary=
    printf '%s\n' "Created $name.txt"
done
