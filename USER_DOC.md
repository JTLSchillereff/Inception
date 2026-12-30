# User documentation

**Status:** The mandatory stack has passing learner-provided VM evidence for custom builds, configuration, HTTPS/TLS, browser/admin access, users, named-volume locations, network/process/secret inspection, persistence through recreation, automatic crash recovery, and tested routing/private-file protection. On 2026-11-24, the learner reported that the VM checkout is up to date with the editor version. Fresh VM configuration, health, users, HTTPS, and Windows browser checks passed on 2026-11-24. The VM credential-value scan passed across six reachable commits on 2026-11-24. Remaining preparation: Ubuntu/42 access, peer review and defense rehearsal, and an audit of the separate evaluation repository.

## Services

- NGINX receives HTTPS requests on port 443 and serves website files or forwards PHP requests to PHP-FPM.
- WordPress and PHP-FPM run the website and its administration panel.
- MariaDB stores WordPress content, settings, and account information.

Supplied VM service status confirms only NGINX port 443 is published.

## Start and stop

After transferring the updated source to `/home/jleal/Inception` inside the Debian VM, run `make secrets` as `jleal` to create missing password files. On the existing VM this preserves both database passwords and adds the two website passwords. OpenSSL and Make must be installed. Only filenames are printed.

Run `make tls` as `jleal` before first NGINX startup. This creates a self-signed certificate for the literal `DOMAIN_NAME` in `.env` and a private key in ignored files; an existing valid matching pair is preserved. OpenSSL is required.

The implemented targets are:

| Command | Implemented behavior |
| --- | --- |
| `sudo make` | Validate Compose, build all three images, start services in the background, and wait for health. |
| `sudo make stop` | Stop services while retaining containers and data. |
| `sudo make start` | Start previously created containers. |
| `sudo make down` | Remove the stage's containers and network while retaining persistent data. |
| `sudo make logs` | Show the last 60 service log lines. |
| `sudo make status` | Show service state. |
| `sudo make db-check` | Run an authenticated SQL query as the application database user. |
| `sudo make wp-check` | Test WordPress and its database through PHP-FPM over FastCGI. |
| `sudo make wp-users` | List website usernames and roles without showing passwords. |
| `make tls` | Create or validate the local certificate and key without overwriting an existing pair. |
| `make https-check` | Request the homepage from the VM over HTTPS with certificate/name verification. |

Validation scope: routine build/start, stop, status, config, TLS, health, and account operations have supplied VM evidence. The root `start`, `restart`, `down`, and `logs` targets were checked against source and Make dry runs; they have not each been run separately in the supplied VM transcript. The tested health-waiting start command is:

```sh
sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml \
    start --wait --wait-timeout 120
```

`sudo make start` starts existing containers without this health wait; inspect status afterward.

Use `sudo` for Docker operations because Docker group membership has not been configured. Normal shutdown retains the database volume. No data-reset target exists; do not use Docker volume removal or broad cleanup to troubleshoot.

## Access the website

After NGINX starts and `make https-check` succeeds inside the VM, open `https://jleal.42.fr/`; the administration panel is `https://jleal.42.fr/wp-admin/`.

For the current Windows/VirtualBox NAT setup, add this second port-forwarding rule in the VM's Network settings, retaining the existing SSH rule:

| Name | Protocol | Host IP | Host port | Guest IP | Guest port |
| --- | --- | --- | --- | --- | --- |
| https | TCP | 127.0.0.1 | 443 | Leave blank | 443 |

On Windows, edit `C:\Windows\System32\drivers\etc\hosts` with administrator privileges and add `127.0.0.1 jleal.42.fr`. This directs the browser to the Windows loopback forwarding rule, which reaches NGINX in the VM. The VM's SSH port is separate management access. Windows system resolution to `127.0.0.1` and a Windows HTTPS request returning 200 are confirmed by learner-provided output on 2026-11-13. The request used `curl.exe -k` for connectivity diagnosis; the learner subsequently confirmed homepage access and administrator login in the browser. The exact certificate exception or trust procedure was not reported. If Windows refuses a connection while the VM HTTPS check succeeds, inspect the HTTPS forwarding rule on the same VM NAT adapter as the working SSH rule.

The certificate is self-signed, so the browser initially reports an untrusted issuer. For this locally generated project certificate, inspect the domain and proceed using the browser's local exception if available. Alternatively, deliberately trust the generated public certificate on the browser machine. The private key must stay private; certificate trust does not require importing it. There is no HSTS policy in the project source.

At 42 on Ubuntu, map the domain to a directly reachable guest address, for example from a host-only adapter alongside NAT. Confirm networking after import. Linux restricts unprivileged VirtualBox forwarding from host port 443, so the Windows rule is not a verified school procedure.

## Credentials

Nonconfidential configuration lives in ignored `srcs/.env`. For a fresh checkout, create it from the tracked [environment example](srcs/.env.example) with `cp -n srcs/.env.example srcs/.env` from the repository root inside the VM, then review its values before startup. Existing local settings are preserved. `make secrets` generates database password files and `secrets/wp_admin_password.txt` plus `secrets/wp_user_password.txt`, each containing 64 random hexadecimal characters with mode 0600. Existing files are preserved. Compose grants each service its required files; see [secret setup](secrets/README.md). Never put their contents in this guide, screenshots, or issue reports.

WordPress first-start setup creates an administrator and another user. The example settings select `site_owner` as administrator and `site_reader` as subscriber. Administrator names containing `admin` in any case are rejected. Database accounts are separate from these website accounts. Initial emails are local example values; outgoing email is not configured. Existing website accounts, password changes, content, and authentication salts are preserved on later starts.

Before submission, run `make audit-secrets` in the VM to check committed history against the current local credentials without displaying their contents. A passing check prints `PASS`; missing files or Git errors fail the check. See [audit scope](secrets/README.md).

Use the WordPress administration panel to manage website users after installation. Database password changes must update both MariaDB and the application's configuration; changing a local secret file alone must not be described as a completed password rotation. The exact implemented procedure remains to be documented.

## Check service health

Run `sudo make status` and expect all three services to be healthy, then run `sudo make db-check` and expect `MariaDB authenticated query succeeded.` The MariaDB checks matched learner-provided VM output on 2026-11-10, including after automatic crash recovery with the probe row retained. Supplied full-stack stop/start output on 2026-11-13 confirms recovery to three healthy services, retained website users/roles, and HTTPS status 200. On 2026-11-18, forced recreation also recovered all three services; account IDs/roles and salt/upload fingerprints matched, and the learner confirmed browser post/image access. If startup or health fails, inspect `sudo make logs` and retain the data.

Run `sudo make wp-check` and expect `WordPress FastCGI and database query succeeded.` Run `sudo make wp-users` and check `site_owner`/administrator and `site_reader`/subscriber. Both matched learner-provided VM output.

For NGINX, run `make https-check` inside the VM and expect `HTTPS homepage status: 200`. It checks the certificate and hostname using the public certificate as its trust anchor. The check bypasses DNS only for this request; it does not configure browser resolution. This HTTPS check and all three healthy service states matched learner-provided VM output on 2026-11-13. Check all three services with `sudo make status` and inspect logs if any is unhealthy.

The learner confirmed that both the homepage and administrator dashboard loaded in the Windows browser on 2026-11-13. The learner also confirmed post/image access after forced recreation on 2026-11-18, with matching account IDs/roles and salt/upload fingerprints.

If the site is unreachable, check domain resolution and VM networking first, then NGINX, PHP-FPM, and database logs. Do not delete volumes to fix an unexplained startup failure.
