# Local secrets

Only this guide belongs in version control. Other files directly under this directory, including nested contents, are ignored. Never commit real passwords, private keys, or database exports.

Local file contract:

| File | Intended consumer |
| --- | --- |
| `db_root_password.txt` | MariaDB initialization and authorized database administration |
| `db_password.txt` | MariaDB application-account setup and WordPress database access |
| `wp_admin_password.txt` | WordPress administrator setup |
| `wp_user_password.txt` | Second WordPress user's setup |
| `tls_private.key` | NGINX TLS private key, generated locally by `make tls` |
| `tls_certificate.crt` | NGINX self-signed public certificate, generated locally by `make tls` |

Real files are not supplied. From the project root inside the VM, run `make secrets` as `jleal`. The script requires OpenSSL and generates all four passwords as 64 hexadecimal characters using `openssl rand -hex 32`, without logging values. On the existing VM it preserves both database passwords and adds the two website passwords. This format is deliberately required by the custom startup scripts and makes database SQL/client-file interpolation safe. Existing nonempty files are preserved; empty existing files cause an error. The directory is mode 0700 and generated files are mode 0600. Do not paste passwords into chat, documentation, or logs.

Compose grants MariaDB `db_root_password` and `db_password` as files under `/run/secrets/`. Its entrypoint and health-check processes initially run as container root so they can read the protected files; the database server drops to the `mysql` OS user. Confidential values are not exported as environment variables. Root SQL access is local only, with a password and MariaDB's existing Unix-socket authentication retained for container-root maintenance. The application SQL account has privileges only on the configured WordPress database.

WordPress receives `db_password`, `wp_admin_password`, and `wp_user_password`, with no database-root secret. Because Compose file secrets retain host ownership/permissions, the root WordPress entrypoint stages only the database password as a mode-0400 `www-data`-owned file under the RAM-backed `/run/wordpress` directory. PHP workers can read it there. The persistent `wp-config.php` contains its path, not a password literal. Initial website passwords are supplied to WP-CLI through standard input via `--prompt`; they are not command arguments or environment variables. The website volume also contains private random authentication salts generated at first startup and retained thereafter.

Replacing a secret file does not change a password already stored in MariaDB or WordPress. Rotation requires coordinated application/account changes; a complete rotation procedure has not been implemented. Restarting WordPress stages the current DB secret again but preserves installed users/passwords. Never delete persisted data to rotate a password or recover from an unexplained startup failure.

`make tls` reads the literal `DOMAIN_NAME` in the VM-local `.env` and generates a one-year self-signed RSA certificate with that DNS subject alternative name. It preserves an existing valid matching pair and rejects expired, mismatched, or incomplete credentials. The unencrypted private key is mode 0600 for automatic server startup; the public certificate is mode 0644, within the mode-0700 secrets directory. Only NGINX receives the two TLS files through Compose secrets. They never enter build contexts or image layers. `make https-check` trusts the public certificate explicitly and verifies the hostname; it does not disable certificate checks. Certificate renewal must back up the existing pair outside Git, deliberately replace the TLS files, and recreate NGINX so it mounts the replacement files. SQL and website data are unrelated to that operation.

Before submission, run `make audit-secrets` inside the VM. This reads the four current password files and TLS private key as fixed-string patterns and scans every commit reachable through local Git refs. Output contains matching filenames only, never secret values. Exit 0 means no matches, 1 means matches were found, and 2 means the audit could not complete. It requires all five nonempty readable files; missing files cannot produce a passing result. It does not inspect uncommitted changes or identify unknown old credentials. Audit the final staged tree and final submission history separately.

For a separate submission checkout without local secrets, run `sh srcs/tools/audit-git.sh /home/jleal/Inception/secrets` from that checkout. The helper uses its own project repository and reads credentials from the supplied directory without copying them into the submission.
