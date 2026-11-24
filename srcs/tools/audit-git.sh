#!/bin/sh
set -eu

fail() {
    printf '%s\n' "Secret audit: $*" >&2
    exit 2
}

[ "$#" -le 1 ] || fail 'Usage: audit-git.sh [secret-directory]'
project_root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
secret_dir=${1:-"$project_root/secrets"}
secret_dir=$(CDPATH= cd -- "$secret_dir" && pwd) \
    || fail 'The secret directory is unavailable.'
cd "$project_root"
git_root=$(git rev-parse --show-toplevel) \
    || fail 'The project must be a Git checkout.'
[ "$git_root" = "$project_root" ] \
    || fail 'Run this from a project with its own Git repository.'

# Build fixed-string pattern arguments without putting secret values in argv.
set --
for name in db_password.txt db_root_password.txt \
    wp_admin_password.txt wp_user_password.txt tls_private.key; do
    file=$secret_dir/$name
    [ -r "$file" ] && [ -s "$file" ] \
        || fail "Missing, unreadable, or empty file: $name"
    set -- "$@" -f "$file"
done

commits=$(git rev-list --all) || fail 'Cannot enumerate Git history.'
[ -n "$commits" ] || fail 'No reachable commits to inspect.'
failed=0
count=0
# Intentional word splitting: rev-list returns only hexadecimal commit IDs.
for commit in $commits; do
    count=$((count + 1))
    if git grep -l -F "$@" "$commit" -- .; then
        failed=1
    else
        result=$?
        [ "$result" -eq 1 ] || fail "Cannot scan commit $commit"
    fi
done

if [ "$failed" -ne 0 ]; then
    printf '%s\n' 'FAIL: secret-file patterns match the filenames above.'
    exit 1
fi
printf 'PASS: current secret-file patterns absent from %s commits.\n' "$count"
printf '%s\n' 'Scope: committed files reachable through local Git refs.'
