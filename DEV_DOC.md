# Developer documentation

**Status:** The mandatory stack has passing learner-provided VM evidence for custom builds, configuration, HTTPS/TLS, browser/admin access, users, named-volume locations, network/process/secret inspection, persistence through recreation, automatic crash recovery, and tested routing/private-file protection. On 2026-11-24, the learner reported that the VM checkout is up to date with the editor version. Fresh VM configuration, health, users, HTTPS, and Windows browser checks passed on 2026-11-24. The VM credential-value scan passed across six reachable commits on 2026-11-24. Remaining preparation: Ubuntu/42 access, peer review and defense rehearsal, and an audit of the separate evaluation repository. See [the plan](docs/PLAN.md#next-session) and [validation evidence](docs/EVALUATION.md).

## Environment from scratch

1. Provision a Linux VM and record its distribution, networking mode, reachable IP, and Docker/Compose versions in [decisions](docs/DECISIONS.md). Install Docker Engine, the Compose plugin, Make, and the tools needed for TLS checks using documentation for that VM distribution.
2. Use the confirmed 42 login `jleal` (confirmed explicitly by the learner on 2026-11-10). The target VM reports Debian 12 Bookworm, user `jleal`, and active SSH and Docker services. The learner supplied Docker Engine 29.9.3 and Compose v5.7.0 output; see [evaluation evidence](docs/EVALUATION.md).
3. Use the selected `debian:12-slim` base. Official release/tag information and the learner's successful VM pull digest are recorded in [decisions](docs/DECISIONS.md). All three custom image builds completed in supplied VM output; recheck the release requirement if implementation crosses a new stable Debian release.
4. Copy the sanitized example locally if absent: `cp -n srcs/.env.example srcs/.env`. Existing VM settings already include the new service's required public variables; no replacement of `.env` is needed. Compose passes database settings to MariaDB and database/domain/website-user settings to WordPress. `DATA_PATH` documents the VM layout; the daemon configuration determines actual volume backing.
5. Run `make secrets` as `jleal`, as described in [secrets/README.md](secrets/README.md). The generator creates four files and preserves existing values. On the current VM it adds website passwords while retaining database credentials. Keep real files out of Git and build contexts.
   Run `make tls` as `jleal` to generate the ignored TLS pair before NGINX startup. Use a literal hostname for `DOMAIN_NAME` (optional quotes/comments are accepted); the TLS helper does not execute dotenv content or expand shell expressions.
6. Reproduce the Docker `data-root` configuration beneath `/home/jleal/data` on the VM using the storage setup below. The learner has confirmed the active root as `/home/jleal/data/docker`; see the [storage decision](docs/DECISIONS.md). Both named-volume paths and their retention through recreation have supplied passing runtime evidence; see [evaluation evidence](docs/EVALUATION.md).
7. Configure `jleal.42.fr` to resolve to the VM from the browser machine. Document the chosen TLS certificate procedure.

Do not provision host directories, modify host resolution, or install system packages by running this document as a script. These steps depend on the target VM.

## Docker installation on the fresh Debian 12 VM

**Status: installed and checked by the learner on 2026-11-10.** Supplied output shows Docker Engine 29.9.3, Compose v5.7.0, and Docker state `active`; see [evaluation evidence](docs/EVALUATION.md). The following procedure is retained for reproducing the setup. Run these commands interactively inside the Debian VM through SSH. This follows the [official Docker Debian installation procedure](https://docs.docker.com/engine/install/debian/), checked on 2026-11-10. It assumes the fresh VM described above, with no conflicting Docker/containerd packages installed. Stop and inspect any error before proceeding.

Install the package-signing key:

```sh
sudo apt update
sudo apt install ca-certificates curl
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

Add the Bookworm package source, then install Engine, the CLI, containerd, Buildx, and Compose:

```sh
sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: bookworm
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable --now docker
```

Check and record the resulting versions and daemon state:

```sh
sudo docker version
docker compose version
systemctl is-active docker
```

Expect both Client and Server information from `docker version`, a Compose version, and Docker state `active`. This verifies daemon connectivity, not image builds or application behavior. Configure and inspect the chosen named-volume storage location before building the project. Docker group membership has not been configured; daemon commands currently use `sudo`.

## Named-volume storage setup on the fresh VM

**Status: active data root verified from learner-provided output on 2026-11-10.** Docker reports `/home/jleal/data/docker` and service state `active` after restart. Separate validation-command output has not been supplied. The following procedure is retained for reproduction: set Docker's daemon-wide `data-root` before creating project data. It assumes the fresh dedicated VM above and does not migrate existing Docker objects; plan a migration separately for an already-used daemon.

Inside the Debian VM, create the parent directory and edit the daemon configuration:

```sh
mkdir -p /home/jleal/data
sudo install -d -m 0755 /etc/docker
sudo nano /etc/docker/daemon.json
```

For an empty file, enter the contents of [srcs/docker-daemon.json.example](srcs/docker-daemon.json.example):

```json
{
  "data-root": "/home/jleal/data/docker"
}
```

If the file already has settings, preserve them and add/update the `data-root` property within the same JSON object. Save with Ctrl+O, Enter, then exit with Ctrl+X. Validate before restarting:

```sh
sudo dockerd --validate --config-file=/etc/docker/daemon.json
```

Only after validation succeeds, run:

```sh
sudo systemctl restart docker
sudo docker info --format '{{.DockerRootDir}}'
systemctl is-active docker
```

Expected results: root `/home/jleal/data/docker` and service state `active`. Record actual results before marking this setup verified. Later, inspect both Compose-created named volumes: their mountpoints must be beneath this root and their options must contain no bind setup. Both named-volume paths and persistence through forced recreation were subsequently verified from learner-provided output on 2026-11-18.

Fresh Docker 29+ installations use a containerd image store by default, so image layers and container snapshots can remain under `/var/lib/containerd`. Docker's `data-root` controls the named-volume location needed here. See [Docker daemon storage](https://docs.docker.com/engine/daemon/) and [daemon configuration validation](https://docs.docker.com/reference/cli/dockerd/#daemon-configuration-file).

## Synchronizing the editor checkout and VM

**Established on 2026-11-24:** the existing editor directory `/home/jordanleal/42/Projects/Inception` is now a Git checkout of `git@github.com:JTLSchillereff/Inception.git`, with `main` tracking `origin/main`. It uses the VM repository's history, and all existing files were preserved. No additional editor copy is needed. The initial archive procedure below is historical; use Git for ongoing updates.

Before editing, check `git status --short --branch` and use `git pull --ff-only` when the working tree is clean. After editing, review `git diff`, stage only the intended files, inspect `git diff --cached`, commit with a descriptive message, and run `git push origin main`. Keep `srcs/.env`, secrets, private keys, and runtime data ignored and local to each environment.

Then, in the VM's existing checkout:

```sh
cd /home/jleal/Inception
git status --short --branch
git pull --ff-only
```

Review and resolve any local VM changes before pulling; do not discard them to force synchronization. A failed fast-forward requires inspecting the branch difference. Documentation-only pulls need no service rebuild. For implementation updates, run the relevant build/configuration/runtime checks inside the VM and record their results in `docs/EVALUATION.md`. Pulling source does not itself rebuild or restart the stack.

## Initial source transfer from WSL to the VM (historical)

**Historical procedure:** this archive bootstrapped the VM before Git was configured. Both environments now have usable checkouts; use the Git workflow above for subsequent updates. The VM working directory is `/home/jleal/Inception`; see [evaluation evidence](docs/EVALUATION.md). The command below selects known source/reference paths and omits real environment configuration, key files, and the rest of `secrets/`. Use an archive and a separate PowerShell file transfer so SSH authentication has an interactive terminal. Extracting source updates preserves excluded local configuration and credentials.

Run from the repository root in a WSL terminal:

```sh
tar --exclude='srcs/.env' --exclude='*.key' --exclude='*.pem' \
  -cf /tmp/inception-source.tar \
  Makefile README.md USER_DOC.md DEV_DOC.md AGENTS.md inception.md \
  inception_assets docs srcs .gitignore secrets/README.md
wslpath -w /tmp/inception-source.tar
```

With the VM running, open Windows PowerShell and replace `PASTE_WINDOWS_PATH_HERE` below with the path printed by `wslpath`. Keep the quotation marks:

```powershell
scp -P 2222 "PASTE_WINDOWS_PATH_HERE" jleal@127.0.0.1:/home/jleal/inception-source.tar
```

Then extract from the existing SSH session inside Debian:

```sh
mkdir -p ~/Inception
tar -xf ~/inception-source.tar -C ~/Inception
cd ~/Inception
ls -la
```

Windows can access WSL files using their Windows network paths; see [Microsoft's Windows/WSL filesystem documentation](https://learn.microsoft.com/en-us/windows/wsl/filesystems). The file transfer uses [OpenSSH scp](https://man.openbsd.org/scp), where uppercase `-P` selects the port. This initial transfer produced a source copy without Git metadata. The VM repository was subsequently established and pushed to GitHub; the editor checkout now shares that history. Use the synchronization workflow above for ongoing updates.

## Initial environment and base pull inside the VM

**Status: learner reported both commands returning successfully on 2026-11-10.** The base pull digest is recorded in [evaluation evidence](docs/EVALUATION.md). Reproduction commands from `/home/jleal/Inception` in the Debian SSH session:

```sh
cp -n srcs/.env.example srcs/.env
sudo docker pull debian:12-slim
```

The copy creates the local nonconfidential configuration if absent and preserves an existing file. The selected Debian base is allowed by the subject; each application image must still be built from its own custom Dockerfile. All three custom image builds completed in learner-provided VM output on 2026-11-13. Keep actual passwords in local secret files rather than this environment file.

## Source layout

Each service has a custom build context under `srcs/requirements/`, with `conf/` and `tools/`. MariaDB has initialization and SQL health scripts. WordPress includes PHP-FPM configuration, runtime-secret-reading `wp-config.php`, source/bootstrap code, persistent salts, database readiness, FastCGI health, and a `www-data` WP-CLI helper. NGINX now has global configuration, a domain template, entrypoint validation, and an HTTPS health check. The Makefile wraps Compose and host helpers under `srcs/tools/`. All images use the selected Debian base.

## Build and launch

The [user guide](USER_DOC.md) lists implemented targets. Run these inside the VM after transferring updated source; Make, OpenSSL, and curl are prerequisites:

```sh
make secrets
make tls
sudo make
sudo make status
sudo make db-check
sudo make wp-check
sudo make wp-users
make https-check
```

`sudo make` performs quiet Compose validation, builds all images, and uses `up --build --wait --wait-timeout 120`; the wait applies after builds. Failures retain named volumes; inspect `sudo make logs`. WordPress waits for healthy MariaDB and preserves the installed site after bootstrap. NGINX waits for healthy WordPress, renders only the domain variable, checks configuration with mounted TLS files, and runs in the foreground. Supplied VM output confirms successful builds, healthy startup, and HTTPS homepage status 200. Docker commands use `sudo` because group membership is not configured.

The equivalent direct workflow after generating secrets is:

```sh
sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml config --quiet
sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml up --build --wait --wait-timeout 120
sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml ps
sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml logs --tail=60
```

Use `config --quiet` when validating syntax without printing expanded configuration. Keep passwords in secret files rather than Compose environment values.

## Manage containers and storage

For the current stage, use the same `sudo docker compose`, `--env-file`, and `-f` options with:

| Compose command | Purpose |
| --- | --- |
| `stop` | Stop services without removing containers. |
| `start` | Start existing containers. |
| `restart <service>` | Restart a selected service. |
| `exec <service> <command>` | Run a diagnostic command in a running container. |
| `down` | Remove project containers and networks while retaining named volumes. |

Use `sudo docker volume ls` and `sudo docker volume inspect inception_mariadb_data` to inspect database storage. The learner's output confirmed mountpoint `/home/jleal/data/docker/volumes/inception_mariadb_data/_data`, driver `local`, and options `null`. Automatic crash recovery and probe retention passed earlier. Full-stack stop/start and forced recreation on 2026-11-18 retained website accounts and browser post access, with authenticated SQL checks passing. Avoid `down -v`, volume removal, and global prune commands during normal operation.

## How configuration and secrets reach MariaDB

`srcs/.env.example` is the public template. `cp -n` creates the VM-local `srcs/.env` if absent. Git ignores that local file and password files; normal source pulls preserve the VM's local configuration. Updating the example does not update an existing `.env` automatically.

The Makefile passes `--env-file srcs/.env` to Compose. Compose substitutes the public settings used in each service's explicit `environment` block; defining a variable in `.env` alone does not inject it into containers. In particular, `DATA_PATH` does not configure Docker's daemon: `/etc/docker/daemon.json` controls actual named-volume backing.

`make secrets` separately generates the ignored host password files. Compose maps each file to `/run/secrets/<name>` only for services granted access. MariaDB's custom entrypoint reads those files on startup and uses their values for first-run SQL account creation. Passwords are not environment variables or image layers. These local Compose secrets are protected plaintext files, not encrypted storage. See [secrets/README.md](secrets/README.md) for format, permissions, and rotation limits.

## Persistence

The database volume mounts at `/var/lib/mysql`; the new website volume mounts at `/var/www/html`. NGINX shares website storage read-only. Database initialization writes `.inception-initialized` only after creating accounts and stopping the temporary server cleanly. WordPress uses `.inception-files-ready` after seeding code/configuration/salts and `.inception-install-complete` after initial site/user setup. Later starts retain existing data and accounts. Incomplete/unrecognized state fails for investigation rather than resetting files. Do not add markers manually or delete persisted data as a routine fix. A new WordPress image does not overwrite the existing site's files; explicit core updates are a separate maintenance operation.

The learner confirmed `inception_wordpress_data` at `/home/jleal/data/docker/volumes/inception_wordpress_data/_data`, with driver `local` and options `null`. On 2026-11-18, stop/start and forced recreation recovered health and retained account IDs/roles and salt/upload fingerprints. The learner confirmed post/image access afterward. See [the supplied evidence and reproduction commands](docs/EVALUATION.md). NGINX mounts the same website volume read-only; neither its image nor the startup script writes into that volume.

## NGINX and HTTPS setup

`make tls` writes `secrets/tls_private.key` and `secrets/tls_certificate.crt` on the VM, preserving an existing valid matching pair. They are granted only to NGINX as Compose secrets. Runtime `nginx -t` needs these files, so it runs in the entrypoint after templating, rather than during the image build. Only `DOMAIN_NAME` is substituted; NGINX's own variables remain intact. The source allows TLS 1.2 and 1.3, serves the shared website files, and forwards PHP to the internal WordPress service. Docker DNS is resolved dynamically to tolerate backend recreation.

`make https-check` uses curl with `--cacert` and a per-request localhost resolution override, verifying the generated certificate and domain without changing DNS. Expected output is `HTTPS homepage status: 200`. The NGINX health check also makes a certificate-verified HTTPS request to the homepage. The learner confirmed browser administrator login on 2026-11-13. Supplied OpenSSL 3.0.22 tests negotiated TLS 1.2/1.3 with hostname/certificate verification OK and received server protocol-version alerts for TLS 1.0/1.1. NGINX and PHP-FPM configuration checks also succeeded.

Windows browser setup is in [USER_DOC.md](USER_DOC.md): NAT loopback port 443 to guest 443, and Windows hosts mapping `127.0.0.1 jleal.42.fr`. Preserve the separate SSH rule. At 42, verify a direct guest address (for example via host-only networking) instead of relying on an unprivileged Linux host bind to port 443. Export/import and school-side networking remain untested.

For certificate renewal, back up the existing TLS pair outside Git, deliberately move the old pair out of the expected paths, rerun `make tls`, and recreate only NGINX so new file mounts are used. This must not remove database/website volumes. Changing `DOMAIN_NAME` also requires a matching certificate and corresponding browser resolution; the helper rejects silently reusing a certificate for a different hostname.

Both stores must be Docker named volumes with data under `/home/jleal/data` on the VM. Container recreation must preserve them. Initialization must recognize existing data and avoid overwriting databases, accounts, or website content on restart. Backup and restore procedures remain to be implemented and verified before documenting them as working.

## Validation

Follow [the evaluation checklist](docs/EVALUATION.md). Record commands, environment versions, expected results, and actual outcomes without secret values. No runtime checks have run in the initial editor environment because Docker is unavailable on PATH. The editor Git limitation was resolved on 2026-11-24; status, history, and diffs can now be inspected here. VM pulls and runtime validation remain separate checks.

For the current-credential history check, run `make audit-secrets` inside the VM. It scans all commits reachable through local refs using secret-file patterns and displays matching filenames only. See [secret audit scope and exit codes](secrets/README.md). When checking a separate submission checkout, its copy of the helper can read the existing VM secret directory as an optional argument; do not copy credentials into submission source.
