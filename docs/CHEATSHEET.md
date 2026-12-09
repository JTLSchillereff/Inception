# Inception evaluation cheat sheet

[Overview](#1-project-at-a-glance) · [Commands](#2-commands) · [Theory](#3-essential-theory) · [Defense](#4-explain-this-implementation) · [Troubleshooting](#5-troubleshooting)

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

`https-check` forces the domain to VM loopback for that request: it does **not** prove browser DNS/forwarding works. The credential audit does not scan uncommitted changes or detect every unknown historical secret.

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

Before submission: practice explaining the request path and one live change, obtain peer review, verify Ubuntu/42 browser access, and audit the exact submission tree/history. These remain separate from the recorded VM checks. More detail: [USER_DOC.md](../USER_DOC.md), [DEV_DOC.md](../DEV_DOC.md), [requirements](REQUIREMENTS.md), [official references](REFERENCES.md).
