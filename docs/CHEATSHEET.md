# Inception evaluation cheat sheet

[Overview](#1-project-at-a-glance) · [Commands](#2-commands) · [curl checks](#curl-checks-inside-the-vm) · [WP-CLI pages](#create-and-edit-pages-with-wp-cli) · [Theory](#3-essential-theory) · [Defense](#4-explain-this-implementation) · [Troubleshooting](#5-troubleshooting)

Study the short answers, then practice explaining them while pointing at the source. Commands below run **inside the VM**, from `/home/jleal/Inception`. Expected results are a reference, not a new validation record; dated results live in [EVALUATION.md](EVALUATION.md).

## 1. Project at a glance

```text
Browser: https://jleal.42.fr/ → NGINX :443 (TLS termination)
                                ├─ Static files → website volume (read-only)
                                └─ PHP → FastCGI → PHP-FPM :9000
                                                       └─ WordPress → SQL → MariaDB :3306
```

All three containers run inside the VM on bridge network `inception`. Only NGINX publishes a host port: **443**. Administration: `https://jleal.42.fr/wp-admin/`.

| Source | Responsibility |
| --- | --- |
| [Makefile](../Makefile) | Runs Compose with the correct file and environment; default target builds and launches. |
| [srcs/docker-compose.yml](../srcs/docker-compose.yml) | Services, custom builds, network, volumes, secrets, health dependencies, restart policy. |
| `srcs/requirements/{nginx,wordpress,mariadb}/Dockerfile` | Installs each service and copies its configuration/tools into a custom image. |
| Each service's `conf/` and `tools/` | Service settings; entrypoint initialization and health checks. |
| `srcs/.env` / `secrets/` | Ignored local configuration / credentials. Tracked examples contain no passwords. |

| Named volume | Container mount | VM backing directory |
| --- | --- | --- |
| `inception_mariadb_data` | MariaDB: `/var/lib/mysql` | `/home/jleal/data/docker/volumes/inception_mariadb_data/_data` |
| `inception_wordpress_data` | WordPress: `/var/www/html`; NGINX: same, read-only | `/home/jleal/data/docker/volumes/inception_wordpress_data/_data` |

## 2. Commands

### Routine demonstration

| Task | Command | Expected result |
| --- | --- | --- |
| Validate Compose | `sudo make config` | Exit 0; quiet validation. |
| Build and launch | `sudo make` | Builds custom images; waits for health, up to 120 seconds. |
| Show status | `sudo make status` | Three healthy services; only NGINX publishes 443. |
| Query database | `sudo make db-check` | Authenticated application-user SQL query succeeds. |
| Check PHP/application | `sudo make wp-check` | FastCGI executes WordPress and a database query. |
| List website users | `sudo make wp-users` | `site_owner`: administrator; `site_reader`: subscriber. |
| Check HTTPS | `make https-check` | Certificate/name verification and homepage status 200. |
| Read logs | `sudo make logs` | Last 60 lines per service. |
| Audit credentials | `make audit-secrets` | PASS against current local secret-file patterns in reachable committed history. |

### curl checks inside the VM

Run these commands **inside the VM**, from `/home/jleal/Inception`, without sudo. They test the local stack independently of the host's Chrome launcher, DNS, and host-only adapter. Passing them does not establish that the hosting machine can reach the VM.

The [public evaluation-sheet mirror](https://wormav.github.io/42_eval/Cursus/Inception/index.html) checks HTTPS, inaccessible HTTP port 80, TLS support, WordPress interaction, and persistence after reboot. It is a public copy; the assigned Intra sheet and current subject take precedence. The commands below are tailored to this implementation, not commands prescribed verbatim by that sheet. Expected results are references, not newly executed tests.

#### Define a temporary curl shortcut

Enter this function once per terminal session. It preserves the domain for HTTP and TLS while connecting to VM loopback, explicitly trusts the project's public certificate, bypasses proxies, and limits connection/request time. It prints only the HTTP status and errors unless extra output is requested.

```sh
cd /home/jleal/Inception

webcurl() {
    curl --silent --show-error --noproxy '*' \
        --connect-timeout 3 --max-time 10 \
        --cacert /home/jleal/Inception/secrets/tls_certificate.crt \
        --resolve jleal.42.fr:443:127.0.0.1 \
        --resolve jleal.42.fr:80:127.0.0.1 \
        --output /dev/null \
        --write-out 'HTTP %{http_code}\n' \
        "$@"
}
```

`--resolve` supplies an address for this request; it does not change system DNS. `--cacert` verifies the certificate and hostname instead of skipping verification with `-k`.

You can keep this function in the **VM's** `~/.bashrc` and reload it with `source ~/.bashrc`. The absolute certificate path lets it work from any directory.

#### Homepage, HTTP rejection, and WordPress routes

| Check | Command | Expected result |
| --- | --- | --- |
| HTTPS homepage | `webcurl https://jleal.42.fr/` | **200** with certificate/name verification. |
| HTTP port 80 | `webcurl http://jleal.42.fr/` | Connection fails, normally curl error **7** and `HTTP 000`. A redirect means port 80 is accepting connections. |
| WordPress login | `webcurl https://jleal.42.fr/wp-login.php` | **200**. |
| Admin without login; show headers | `webcurl -D - https://jleal.42.fr/wp-admin/` | Normally **302**, with `Location:` pointing to `wp-login.php`. |
| Follow admin login redirect | `webcurl -L https://jleal.42.fr/wp-admin/` | Final **200** for the login page; this does not prove successful authentication. |
| Static WordPress asset | `webcurl https://jleal.42.fr/wp-includes/css/dashicons.min.css` | **200**. |

Check that the homepage contains the installed website, not the installation wizard:

```sh
webcurl -o /tmp/inception-home.html https://jleal.42.fr/
grep -Eo '<title>[^<]+' /tmp/inception-home.html
```

Expect **200** and the configured website title, normally containing `Inception` with the example settings. Use `less /tmp/inception-home.html` to inspect the full HTML; press `q` to exit. HTTP 200 alone does not establish that the correct page was served.

The existing `make https-check` is the quickest equivalent homepage check and prints `HTTPS homepage status: 200` on success.

#### TLS and certificate checks

Show the certificate-verification and negotiated-protocol details:

```sh
webcurl -v https://jleal.42.fr/
```

Look for `SSL connection using TLSv1.2` or `TLSv1.3`, certificate verification success, and **200**. Verbose output includes more than the usual short status.

Test each permitted version exactly:

```sh
webcurl --tlsv1.2 --tls-max 1.2 https://jleal.42.fr/
webcurl --tlsv1.3 --tls-max 1.3 https://jleal.42.fr/
```

Both should return **200** with this NGINX configuration. The maximum is necessary: `--tlsv1.2` alone permits newer versions, too; see the [curl manual](https://curl.se/docs/manpage.html#--tlsv1.2).

Attempt the prohibited older versions:

```sh
webcurl --tlsv1.0 --tls-max 1.0 \
    --ciphers 'DEFAULT:@SECLEVEL=0' \
    https://jleal.42.fr/

webcurl --tlsv1.1 --tls-max 1.1 \
    --ciphers 'DEFAULT:@SECLEVEL=0' \
    https://jleal.42.fr/
```

Expect failure with a server TLS protocol-version alert, usually curl error **35** and `HTTP 000`. The cipher setting lowers only the diagnostic client's OpenSSL security level for these attempts; it does not change NGINX. A client-side unsupported-protocol/cipher error, timeout, or unexpected EOF alone does not prove server rejection. The [OpenSSL probes in EVALUATION.md](EVALUATION.md#reproducible-service-configuration-and-tls-checks--passed-above) provide another way to inspect the handshake.

#### Additional routing and private-file checks

These checks match the project's NGINX template; they are additional implementation checks rather than explicit items in the mirrored evaluation sheet. Response bodies are discarded by `webcurl`.

| Command | Expected result |
| --- | --- |
| `webcurl https://jleal.42.fr/wp-config.php` | **403**. |
| `webcurl https://jleal.42.fr/wp-salts.php` | **403**. |
| `webcurl https://jleal.42.fr/.inception-files-ready` | **403**. |
| `webcurl https://jleal.42.fr/wp-content/uploads/inception-check.php` | **403**, even when the file does not exist; no upload is needed. |
| `webcurl https://jleal.42.fr/inception-missing-check.php` | **404**, provided that file does not exist. |

#### Edited content and persistence

Create or edit a public WordPress page containing the unique text `inception-persistence-check`. Replace the placeholder below with that page's actual public URL; do not reuse historical post IDs from another VM.

```sh
webcurl -L -o /tmp/inception-page.html 'PASTE_PUBLIC_PAGE_URL_HERE'
grep -Fo 'inception-persistence-check' /tmp/inception-page.html
```

Expect **200** and the phrase. Repeat after the planned VM reboot and project startup; the phrase should remain. For an uploaded image, request its actual media URL with `webcurl` and expect **200**; download/compare the file when content integrity must be checked.

The evaluation sheet also asks for adding a comment, administrator login, and editing a page through WordPress. Read-only curl retrieval does not demonstrate those interactions or a working host browser. PHP-FPM and MariaDB are not HTTP services: use `sudo make wp-check`, `sudo make db-check`, and `sudo make wp-users` alongside these requests.

#### Interpret failures

| Result | Meaning / next check |
| --- | --- |
| curl **7** | Connection could not be established; check service state and the requested port. Expected for the port-80 test. |
| curl **28** | Operation timed out; inspect connectivity and service logs. |
| curl **35** | TLS handshake failed; inspect the alert. Expected for old-version probes only when it demonstrates server rejection. |
| curl **60** | Certificate verification failed; check hostname, validity, and the trusted certificate file. |
| curl **77** | curl cannot load the certificate file; check that the absolute `--cacert` path exists and is readable and contains a valid PEM certificate. |
| `HTTP 000` | No HTTP response was received; use the accompanying curl error to identify why. |
| HTTP **500** | Application error; inspect WordPress/PHP and database checks/logs. |
| HTTP **502** / **504** | Upstream failure/timeout; inspect NGINX and PHP-FPM health, logs, and connectivity. |

curl errors are distinct from HTTP statuses. This shortcut does not use `--fail`, so HTTP 403/404 remain visible as normal responses for the deliberate denial/missing-file tests. See [curl exit codes](https://curl.se/docs/manpage.html#EXIT-CODES).

### Create and edit pages with WP-CLI

Run these commands **inside the VM** while the stack is running. Define this shortcut once per terminal session, or keep it in the VM's `~/.bashrc`. Its absolute paths let it work from any directory. The project's `wpctl` wrapper runs WP-CLI as `www-data`; `--user=site_owner` selects the WordPress administrator account.

```sh
wpvm() {
    sudo docker compose \
        --env-file /home/jleal/Inception/srcs/.env \
        -f /home/jleal/Inception/srcs/docker-compose.yml \
        exec -T wordpress /usr/local/bin/wpctl \
        --user=site_owner "$@"
}
```

Create a **published** test page and save its numeric ID in the current shell:

```sh
PAGE_ID=$(wpvm post create \
    --post_type=page \
    --post_title='CLI test page' \
    --post_content='inception-persistence-check' \
    --post_status=publish \
    --porcelain)

echo "$PAGE_ID"
```

Expect a numeric page ID. Each successful `post create` invocation adds another page; use `post update` to change the existing one.

Retrieve the page using the `webcurl` function above:

```sh
webcurl -L -o /tmp/inception-page.html \
    "https://jleal.42.fr/?page_id=$PAGE_ID"
grep -Fo 'inception-persistence-check' /tmp/inception-page.html
```

Expect **HTTP 200** and the phrase. To replace that page's content:

```sh
wpvm post update "$PAGE_ID" \
    --post_content='inception-persistence-check: updated from the VM CLI.'
```

Expect `Success: Updated post <ID>.` Fetch the page again and check for the new text:

```sh
webcurl -L -o /tmp/inception-page.html \
    "https://jleal.42.fr/?page_id=$PAGE_ID"
grep -Fo 'inception-persistence-check: updated from the VM CLI.' \
    /tmp/inception-page.html
```

To find an existing page, or recover its ID after opening a new shell or rebooting:

```sh
wpvm post list --post_type=page \
    --fields=ID,post_title,post_status
```

Use the chosen numeric ID in `wpvm post update`, or set `PAGE_ID` to that number before reusing the curl checks. Shell variables do not survive a reboot; published pages persist in MariaDB. These CLI commands are useful for content and persistence checks; the evaluation sheet's dashboard interaction remains a separate demonstration.

Official references: [create](https://developer.wordpress.org/cli/commands/post/create/), [update](https://developer.wordpress.org/cli/commands/post/update/), [list](https://developer.wordpress.org/cli/commands/post/list/).

### Inspect the implementation

Define this session-only shortcut; `dc` below means the full project Compose command:

```sh
dc() { sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml "$@"; }
dc logs --tail=40 nginx wordpress mariadb
dc images
dc exec -T nginx nginx -t
dc exec -T wordpress php-fpm8.2 --test
dc exec -T nginx cat /proc/1/comm
dc exec -T wordpress cat /proc/1/comm
dc exec -T mariadb cat /proc/1/comm
sudo docker network inspect inception --format '{{.Driver}} {{json .Containers}}'
sudo docker volume inspect inception_mariadb_data inception_wordpress_data \
    --format '{{.Name}} {{.Driver}} {{.Mountpoint}} {{json .Options}}'
sudo docker info --format '{{.DockerRootDir}}'
```

Expect configuration checks to succeed; PID 1 names `nginx`, `php-fpm8.2`, `mariadbd`; network driver `bridge` with three containers; volumes `local`, options `null`, paths above; Docker root `/home/jleal/data/docker`.

### Lifecycle: choose the operation deliberately

| Command | Effect |
| --- | --- |
| `sudo make stop` / `sudo make start` | Stop/start existing containers; retain data. `start` does not wait for health. |
| `sudo make restart` | Restart existing containers; does not apply changed Compose environment or rebuild images. |
| `sudo make build` | Build images; does not replace running containers. |
| `sudo make` | Build, then create/recreate services as needed and wait for health. |
| `sudo make down` | Remove project containers/network; retain the named volumes. |
| `dc up --no-build --pull never --force-recreate --wait --wait-timeout 120` | Recreate containers from existing images, keeping volumes. |

For a persistence demonstration, compare an existing post/upload and user roles before/after recreation. Use the full [validation procedure](EVALUATION.md) for controlled crash tests and TLS protocol probes. Do not remove volumes or use broad Docker cleanup as a reset.

`make secrets` and `make tls` create missing local inputs or validate existing ones; they preserve valid existing files. Setup details: [DEV_DOC.md](../DEV_DOC.md). Standalone Make `start`, `restart`, `down`, and `logs` have source/dry-run review, but no separate supplied VM execution record.

## 3. Essential theory

| Concept / likely question | Short answer tied to this stack |
| --- | --- |
| VM vs container | A VM runs a guest kernel. Containers isolate processes while sharing their Docker host's kernel: here, the VM's Linux kernel. |
| Image vs container | An image is a layered template. A container runs its processes with a writable layer; persistent application data belongs in volumes. |
| Dockerfile vs Compose vs Make | Dockerfile builds one image; Compose describes the connected application; Make provides project commands that invoke Compose. |
| `RUN`, `COPY`, `ENTRYPOINT`, `CMD` | `RUN` executes build steps; `COPY` adds build-context files. `ENTRYPOINT` selects the startup program; `CMD` supplies its default arguments, here the foreground service command. |
| NGINX vs PHP-FPM vs WordPress | NGINX handles HTTPS/static files. PHP-FPM manages PHP workers receiving FastCGI requests. WordPress is the PHP application; MariaDB stores its structured data. FastCGI is not HTTP. |
| Internal vs published ports | Services reach `wordpress:9000` and `mariadb:3306` using Docker DNS on the shared network. Only `443:443` publishes a VM host port. Host networking would share the host network namespace and is forbidden. |
| Named volume vs bind mount | Docker manages a named storage object; a bind mount attaches a chosen host path directly. Both project data stores are ordinary named volumes. |
| PID 1, foreground, `exec` | Docker manages the container's main process. `exec` replaces the entrypoint shell with the foreground daemon so it receives signals directly; a keepalive would mask the service lifecycle. |
| Order vs readiness | A running process may not be usable yet. `service_healthy` dependencies and bounded bootstrap probes wait for usable upstream services. |
| Restart vs health | `unless-stopped` restarts an exited container unless manually stopped. An unhealthy status alone does not trigger a restart with this Compose setup. |
| Environment vs secrets | `.env` supplies Compose interpolation; `environment:` passes selected public settings. Compose grants secret files under `/run/secrets`; custom code must read them. Local Compose secrets are not automatically an encrypted vault. |
| TLS vs certificate trust | TLS protects traffic; certificate verification checks identity and trust. This self-signed certificate needs explicit local trust and a matching DNS SAN. NGINX allows TLS 1.2/1.3 only. |
| Website vs database users | `site_owner`/`site_reader` log into WordPress. The SQL account accesses its database; MariaDB root manages the database server. They are separate accounts. |

## 4. Explain this implementation

- **Why these images?** Each service has a custom Dockerfile using `debian:12-slim`, the recorded penultimate-stable choice checked on 2026-11-10. No prebuilt application images or `latest`. Recheck the release requirement before submission if Debian stable changes; see [DECISIONS.md](DECISIONS.md).
- **First startup?** MariaDB initializes empty storage, creates the database/SQL accounts, then records completion. WordPress seeds empty website storage, creates persistent salts, waits for SQL, installs the site and two users. NGINX renders its domain template, validates configuration, and starts. All entrypoints finish with `exec`.
- **Later startup?** Initialization markers preserve existing data, salts and accounts. Unexpected nonempty storage without the relevant marker fails for investigation. Changing bootstrap password files does not rotate existing accounts.
- **Why share website storage?** NGINX needs static files and PHP paths matching PHP-FPM. Its mount is read-only because it only serves them; WordPress needs write access for uploads.
- **How does storage meet the host-path rule?** The VM daemon's `data-root` is `/home/jleal/data/docker`. Ordinary named volumes therefore live beneath `/home/jleal/data`. `DATA_PATH` in `.env` is descriptive; editing it does not relocate Docker storage.
- **Who receives secrets?** MariaDB: root and application DB passwords. WordPress: application DB and two website passwords, never DB root. NGINX: TLS certificate/key only. WordPress stages only the DB password in tmpfs at `/run/wordpress/db_password`, readable by its PHP worker.
- **What survives rebuilding?** Posts/users/settings are in MariaDB; uploads/core/config/salts are in the website volume. A rebuilt image does not overwrite that existing website volume; updating WordPress core needs a deliberate maintenance operation.

### Where to make a small live change

| Requested change | Source to inspect | Apply / explain |
| --- | --- | --- |
| TLS/routing/NGINX request-body limit | [NGINX template](../srcs/requirements/nginx/conf/inception.conf.template) | `sudo make`; then `dc exec -T nginx nginx -t` and relevant HTTPS check. |
| PHP worker pool | [php-fpm.conf](../srcs/requirements/wordpress/conf/php-fpm.conf) | `sudo make`; then FPM configuration and `sudo make wp-check`. |
| Container connectivity/restart policy | [Compose](../srcs/docker-compose.yml) | `sudo make config`, `sudo make`, then inspect resulting behavior. |
| Existing website title/users/content | WordPress dashboard or `dc exec -T wordpress /usr/local/bin/wpctl` | Modify persisted application state; bootstrap variables do not reconfigure an installed site. |

## 5. Troubleshooting

| Symptom | First check / next direction |
| --- | --- |
| Browser cannot connect | Run `make https-check` in VM. If it passes, check browser-machine domain resolution and VM networking/forwarding; Windows and Ubuntu access differ. |
| Certificate warning | Check hostname, validity, and local trust. A self-signed issuer warning is expected until trusted; bypassing verification does not prove identity. |
| 502 Bad Gateway | `dc logs --tail=40 nginx wordpress`; check PHP-FPM health, port 9000 and shared network. |
| WordPress DB error | `sudo make db-check`; inspect MariaDB health, `DB_HOST`, and account/secret consistency. |
| Startup/unhealthy container | `sudo make status`, then logs for the affected service; check initialization errors, secret availability and configuration. |
| Missing post/upload after recreation | Inspect both named-volume names/mountpoints and current database settings; preserve storage while investigating. |
| Changed source has no effect | Was the image rebuilt and container recreated? Is the file instead preserved in the website volume? |

if the script isn't running on the host machine you can run:

nmcli device status

sudo nmcli device connect enp0s8

when lisiting active docker images we can run:
sudo docker image ls

To inspect the docker nework
sudo docker network inspect inception

In order to inspect the shared volumes you can run:
sudo docker volume inspect inception_wordpress_data inception_mariadb_data

Inspecting the db:
sudo docker exec -it inception-mariadb-1 mariadb -u root

once in mariadb:
SHOW TABLES FROM wordpress;
EXIT;

command to clean everything up before eval:
docker stop $(docker ps -qa); docker rm $(docker ps -qa); docker rmi -f $(docker images -qa); docker volume rm $(docker volume ls -q); docker network rm $(docker network ls -q) 2>/dev/null

in order to see if the main process "PID 1" is the same of the respective service for each container, run:
sudo docker exec inception-[service]-1 cat /proc/1/comm

Before submission: practice explaining the request path and one live change, obtain peer review, verify Ubuntu/42 browser access, and audit the exact submission tree/history. These remain separate from the recorded VM checks. More detail: [USER_DOC.md](../USER_DOC.md), [DEV_DOC.md](../DEV_DOC.md), [requirements](REQUIREMENTS.md), [official references](REFERENCES.md).

