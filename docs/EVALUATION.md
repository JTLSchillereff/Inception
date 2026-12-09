# Validation and defense

**Service runtime status:** all mandatory service checks have passing learner-provided VM evidence: custom builds and Compose/configuration, TLS/HTTPS/browser access, users, named-volume locations and persistence through recreation, network/process/secret inspection, automatic crash recovery for all three services, and tested private-file/routing protection. On 2026-11-24 the learner reported that the VM checkout is synchronized with the editor version. Fresh VM configuration/health/users/HTTPS checks passed on 2026-11-24. Home browser access is also learner-confirmed again on 2026-11-24. The VM current-credential scan also passed across six reachable commits. Ubuntu/42 access, peer review/defense rehearsal, and the separate evaluation repository remain pending. Docker is unavailable in the editor environment. Historical entries below describe their dated scope; later results supersede earlier pending service status.

## Before runtime

- [x] Confirm the subject version, learner login, VM identity, and selected base release (recorded subject v5.4, confirmed login/VM, and dated base-release evidence; reviewed 2026-11-24).
- [x] Validate Compose syntax without dumping secrets into the terminal (supplied `sudo make config` and `Compose configuration OK`, 2026-11-18).
- [x] Inspect custom Dockerfiles, explicit base tags, service/image names, and build contexts (source review and supplied custom builds; source rechecked 2026-11-24).
- [x] Check only NGINX 443 is published; inspect network definitions and absence of forbidden networking options (source and supplied VM inspection, 2026-11-18).
- [x] Inspect local secret handling, ignore rules, tracked paths, and reachable Git history (editor path/pattern review plus supplied VM current-credential scan across six commits, 2026-11-24). Final submission tree/history remains a separate pending check.
- [x] Verify that no keepalive workarounds or infinite entrypoint loops exist (source entrypoints use bounded readiness checks and `exec`; supplied VM PID 1 checks show the real daemons, 2026-11-18).

## Inside the VM

| Check | Expected evidence |
| --- | --- |
| Clean build/start | Root Makefile builds all custom images and starts three dedicated services. |
| Service configuration | NGINX and PHP-FPM configuration checks succeed; MariaDB initializes and accepts intended application access. |
| HTTPS | The login domain resolves correctly, certificate identity matches it, and the homepage loads over port 443. |
| TLS restriction | A supported allowed TLS version negotiates; deprecated TLS 1.0/1.1 cannot negotiate with the server. Record client capabilities so client-side refusal is not mistaken for server-side enforcement. |
| Isolation | Host port inspection and Compose configuration show only port 443 published in the mandatory stack. |
| Application | Homepage, administration login, and creation of a test post/upload work. |
| Users | WordPress has the required two users and roles, with a compliant administrator name. Distinguish website users from SQL accounts. |
| Storage | Docker inspection shows two named volumes; their backing data is verified under `/home/<login>/data`. Record type, options, and actual host location. |
| Persistence | A test post/upload survives stop/start and container removal/recreation without deleting volumes. |
| Repeated bootstrap | Restarting or recreating containers neither overwrites data nor duplicates initial users. |
| Crash recovery | A controlled service crash triggers its configured restart and application recovery. Perform this with understood test data. |
| Shutdown | Services receive termination signals and stop within the configured grace period; no shell/keepalive process masks failure. |
| Documentation | A peer can follow the root guides from setup through access and health checks. |

Do not use data deletion as the default test reset. Design the initial setup, restart, and persistence checks together so existing data can be retained.

## Evidence log

Add an entry only after executing the check. Keep output concise and redact confidential values.

### 2026-12-09 — Evaluation cheat sheet source review

**Assistant-executed editor checks:** reviewed [CHEATSHEET.md](CHEATSHEET.md) against the Makefile, Compose definition, service Dockerfiles, entrypoints/configuration, and existing VM evidence. Local document links, navigation anchors, code-fence balance, and the required README first line pass. Dry-run expansion of the documented Make targets and `git diff --check` pass. The sheet includes expected results, bootstrap/persistence explanations, short theory answers, and troubleshooting; README links it and discloses AI drafting.

**Scope:** documentation only. Docker is still absent from the editor PATH; no new image build, Compose runtime validation, or VM/browser check was performed. Existing validation statuses and pending peer review, defense rehearsal, Ubuntu/42 access, and final submission checks are unchanged. Documentation needs Git synchronization to the VM, with no service rebuild required.

### 2026-11-10 — VM identity and SSH (learner-reported)

The learner reported successful SSH access to their VirtualBox VM and supplied:

| Command | Reported result |
| --- | --- |
| `cat /etc/os-release` | `PRETTY_NAME="Debian GNU/Linux 12 (bookworm)"`, `VERSION_ID="12"` |
| `whoami` | `jleal` |
| `systemctl is-active ssh` | `active` |

The learner then explicitly confirmed that `jleal` is also their 42 login. These results establish initial VM setup and SSH access based on user evidence. The assistant has not accessed the VM directly. Actual forwarding configuration, storage, domain resolution, and the application stack remain unverified. Docker/Compose evidence follows.

### 2026-11-10 — Docker installation (learner-reported)

| Command | Reported result |
| --- | --- |
| `sudo docker version` | Client and Server: Docker Engine Community `29.9.3`, API `1.56`, `linux/amd64`; containerd `v2.4.2`; runc `1.5.2` |
| `docker compose version` | Docker Compose `v5.7.0` |
| `systemctl is-active docker` | `active` |

**Result:** installation and daemon connectivity pass based on the learner's supplied output. The initial package command failed because `containerd.io` was typed as `containerd.oi`; the missing Engine/CLI packages were then installed and the checks above succeeded. No image build or container execution has been supplied yet. Docker root evidence follows.

### 2026-11-10 — Docker data root (learner-reported)

| Command | Reported result |
| --- | --- |
| `sudo systemctl restart docker` | Returned to the prompt without an error |
| `sudo docker info --format '{{.DockerRootDir}}'` | `/home/jleal/data/docker` |
| `systemctl is-active docker` | `active` |

**Result:** active daemon data-root configuration passes based on supplied output. Separate `dockerd --validate` output has not been supplied. This does not establish actual volume mountpoints or persistence: the two Compose volumes do not exist yet. The assistant has not executed checks inside the VM.

### 2026-11-10 — Initial source transfer (learner-reported)

**Procedure:** from Windows PowerShell, copy the WSL archive to `jleal@127.0.0.1:/home/jleal/inception-source.tar` using `scp -P 2222`, connect with SSH, and extract into `/home/jleal/Inception`.

**Actual result:** SCP reported 100% completion for the 360 KB archive. The learner's VM prompt was `jleal@inception:~/Inception`; `ls -la` showed `AGENTS.md`, `DEV_DOC.md`, `USER_DOC.md`, `README.md`, `.gitignore`, `inception.md`, and `docs/`, `inception_assets/`, `secrets/`, and `srcs/` directories, owned by `jleal`. No `.git` entry was present, as intended for the source-only archive.

**Result:** initial transfer and extraction pass based on the supplied output. File checksums and a usable Git checkout remain unverified. Environment-copy and base-pull evidence follows; this transfer alone does not establish a working application stack.

### 2026-11-10 — Environment copy and Debian base pull (learner-reported)

The learner ran `cp -n srcs/.env.example srcs/.env` from `/home/jleal/Inception` without a reported error, then successfully ran `sudo docker pull debian:12-slim`. Docker reported `Downloaded newer image for debian:12-slim` with digest `sha256:734a72b3d6142a71993b4bc580ca01d8ca687f77a2c422d96a961d3376b179bc`. This verifies base retrieval; it does not verify custom service images. No environment file contents or confidential values were supplied.

### 2026-11-10 — MariaDB source checks (assistant editor environment)

**Passed:** individual `sh -n` checks for four scripts; PyYAML parsing of the incremental Compose file; `make -n` expansion of orchestration commands; isolated execution of the secret generator in a temporary fixture checking 64-character hex values, mode 0600, no logged secret values, preservation on rerun, rejection of empty existing files, and temporary-file cleanup. Fixture credentials were not printed or added to the repository.

**Limit:** YAML parsing and Make dry runs are not Docker Compose validation or image builds. Docker is absent from the editor's PATH. `sudo make` inside the VM must perform real `docker compose config --quiet`, image building (including `mariadbd --verbose --help` configuration parsing), initialization, and authenticated health checks. No runtime requirement is marked complete from these source checks.

### 2026-11-10 — MariaDB build, health, SQL, and volume (learner-reported)

The learner supplied successful `sudo make` output: image `mariadb:inception` built in 295.7 seconds, network `inception` created, volume `inception_mariadb_data` created, and container `inception-mariadb-1` healthy after 13 seconds. The Make target includes `docker compose config --quiet`, so successful completion also establishes configuration validation for this stage.

| Check | Supplied result |
| --- | --- |
| `sudo make status` | MariaDB container running and healthy after four minutes; no published ports listed |
| `sudo make db-check` | `MariaDB authenticated query succeeded.` |
| `sudo docker volume inspect inception_mariadb_data --format '{{.Driver}} {{.Mountpoint}} {{json .Options}}'` | `local /home/jleal/data/docker/volumes/inception_mariadb_data/_data null` |

**Result:** custom database build, initial startup, authenticated application-user SQL health check, and ordinary named-volume backing under the required path pass based on supplied evidence. `null` means no custom driver options were configured. Repeated startup, persisted probe data across container recreation, and crash recovery have not been tested yet. No passwords were supplied or logged in this evidence.

### MariaDB reproduction checks

After transferring updates, run `make secrets` as `jleal`, then `sudo make`, `sudo make status`, and `sudo make db-check`. Expect a healthy MariaDB container and `MariaDB authenticated query succeeded.` Inspect the volume with:

```sh
sudo docker volume inspect inception_mariadb_data --format '{{.Driver}} {{.Mountpoint}} {{json .Options}}'
```

The expected healthy state, authenticated query, and local-driver mountpoint above matched the learner's output. On failure, inspect `sudo make logs` and preserve the volume. Next, use a small nonconfidential SQL probe to verify stop/start, container recreation, and crash recovery without deleting volumes. Those checks remain required before declaring the database milestone fully complete.

### MariaDB persistence and recovery procedure

**Crash-recovery results supplied; dedicated stop/start and recreation probe outputs not supplied.** The procedure is retained below for reproduction. Run all blocks in the same SSH session inside the Debian VM from `/home/jleal/Inception`. The SQL assumes the current default `DB_NAME=wordpress`. It creates one dedicated nonconfidential probe row and does not remove volumes or existing application tables.

Define shortcuts and seed the probe:

```sh
cd ~/Inception
dc() { sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml "$@"; }
probe() {
    dc exec -T mariadb mariadb --protocol=socket --user=root \
        --database=wordpress --batch --skip-column-names \
        --execute='SELECT note FROM inception_probe WHERE id=1;'
}
dc exec -T mariadb mariadb --protocol=socket --user=root --database=wordpress <<'SQL'
CREATE TABLE IF NOT EXISTS inception_probe (id INT PRIMARY KEY, note VARCHAR(32) NOT NULL);
INSERT INTO inception_probe VALUES (1, 'persisted-ok') ON DUPLICATE KEY UPDATE note='persisted-ok';
SQL
```

Verify stop/start, then container recreation, without rebuilding the image:

```sh
dc stop mariadb
dc start --wait --wait-timeout 60 mariadb
probe
dc up --no-build --pull never --force-recreate --wait --wait-timeout 60 mariadb
probe
```

Each query must print `persisted-ok`. The named volume remains attached across these operations. No volume removal is part of the test.

For crash recovery, inspect the main process's PID as seen by the VM host. Guard against PID 0/1 and verify its command name before terminating that specific process. This simulates process failure without telling Docker to perform a manual stop:

```sh
mariadb_pid=$(sudo docker inspect --format '{{.State.Pid}}' inception-mariadb-1)
if [ "$mariadb_pid" -gt 1 ] && [ "$(sudo cat /proc/"$mariadb_pid"/comm)" = mariadbd ]; then
    sudo kill -KILL "$mariadb_pid"
else
    printf '%s\n' 'MariaDB PID check failed; no signal sent.' >&2
fi
sleep 15
sudo docker inspect --format 'restarts={{.RestartCount}} health={{.State.Health.Status}}' inception-mariadb-1
probe
sudo make db-check
```

After the fresh container recreation, expect a restart count of at least 1, health `healthy`, preserved `persisted-ok`, and a successful authenticated query. The 15-second delay is an observation interval, not a guaranteed recovery deadline; if health is still starting, gather status/logs and follow up rather than claiming a pass or manually starting it. Recovery must be automatic to count. See [Docker restart policies](https://docs.docker.com/engine/containers/start-containers-automatically/) and [Linux PID namespace signal behavior](https://man7.org/linux/man-pages/man7/pid_namespaces.7.html).

### 2026-11-10 — MariaDB automatic recovery (learner-reported)

The learner supplied `restarts=1 health=healthy`, followed by `persisted-ok` from the saved-row query and `MariaDB authenticated query succeeded.` from `sudo make db-check`, after receiving the controlled host-PID termination procedure above.

**Result:** automatic restart, healthy database recovery, and retention of the existing probe row pass based on supplied output. The separate stop/start and forced-recreation query outputs were not included; do not claim those individual checks passed. No data or volumes were removed by the supplied procedure. Remaining full-stack persistence checks will include website files and accounts.

### 2026-11-10 — WordPress source checks (assistant editor environment)

**Passed:** individual POSIX shell syntax checks for seven scripts, parsing of the two-service Compose YAML, and dry-run expansion of `wp-check` and `wp-users`. An isolated secret-generator upgrade fixture verified that two existing database passwords are preserved, two valid mode-0600 WordPress passwords are created, values are not logged, temporary files are cleaned up, and all four passwords survive a repeat run unchanged. A forbidden mixed-case administrator name (`AdMiNiStrator`) was rejected before startup side effects.

**Not run:** PHP syntax checks, FPM configuration validation, image build, WP-CLI installation, website users, FastCGI readiness, and website persistence. PHP and Docker are absent from the editor environment. The Dockerfile includes `php -l` checks for the PHP source and `php-fpm8.2 --test`; the learner's VM build must execute them. Shell/YAML checks are not substitutes for that runtime validation.

### WordPress reproduction checks

Transfer source updates with the documented archive exclusions, preserving the VM's existing `.env` and real secrets. Run `make secrets` as `jleal`, then `sudo make`, `sudo make status`, `sudo make db-check`, `sudo make wp-check`, and `sudo make wp-users`. Expect both services healthy, successful database and FastCGI checks, and example users `site_owner`/administrator and `site_reader`/subscriber. The administrator name must contain no `admin` in any case.

Inspect website storage:

```sh
sudo docker volume inspect inception_wordpress_data --format '{{.Driver}} {{.Mountpoint}} {{json .Options}}'
```

Expect `local /home/jleal/data/docker/volumes/inception_wordpress_data/_data null`. Check repeated startup and container recreation using retained SQL data, website files, salts, and account IDs without regenerating or printing credentials. Browser login, uploads, and TLS checks require the later NGINX stage. On failure, inspect `sudo make logs` and preserve both volumes.

### 2026-11-10 — WordPress health, users, and website volume (learner-reported)

| Command | Supplied result |
| --- | --- |
| `sudo make status` | MariaDB and `wordpress:inception` containers running healthy |
| `sudo make db-check` | `MariaDB authenticated query succeeded.` |
| `sudo make wp-check` | `WordPress FastCGI and database query succeeded.` |
| `sudo make wp-users` | `site_owner`/administrator and `site_reader`/subscriber |
| Website volume inspection | `local /home/jleal/data/docker/volumes/inception_wordpress_data/_data null` |

**Result:** WordPress executes through PHP-FPM, connects to MariaDB, has the two required website accounts, and uses ordinary named website storage beneath the required host path. The administrator name contains no forbidden substring. The learner supplied runtime output rather than the build transcript; individual PHP-lint lines were not included. Website browser access, uploads, repeat startup, and recreation/persistence remain unverified.

### 2026-11-10 — NGINX/TLS source checks (assistant editor environment)

**Passed:** shell syntax for all 12 scripts, three-service YAML parsing, and Make dry runs. An isolated TLS fixture checked a DNS SAN for `jleal.42.fr`, server-purpose/hostname verification with the self-signed certificate explicitly trusted, mode-0600 private key, mode-0644 public certificate, mode-0700 directory, no private-key contents in command output, repeat preservation, rejection of the wrong domain and incomplete pairs, and temporary-file cleanup. Real `envsubst` rendering replaced only `DOMAIN_NAME` while preserving NGINX variables.

**Limit:** these checks do not validate NGINX syntax or a running TLS server. `nginx -t` runs in the entrypoint after certificate mounts exist. Docker/NGINX are absent in the editor; VM execution is required. No production TLS pair was created by the assistant.

### 2026-11-13 — VM status and NGINX source presence (learner-reported)

The learner connects from WSL using `ssh.exe -p 2222 jleal@127.0.0.1`. From `/home/jleal/Inception`, supplied `sudo make status` output shows MariaDB and WordPress running healthy, both up six hours, with no published ports shown. NGINX is absent from the running-service listing. File-existence checks confirm `srcs/requirements/nginx/Dockerfile` and `srcs/tools/setup-tls.sh` are present in the VM; their contents have not been compared with this workspace. NGINX build/startup and HTTPS remain unverified.

The assistant attempted a noninteractive Windows SSH invocation from its tool environment. WSL interop failed with `UtilBindVsockAnyPort:307: socket failed 1` before SSH could connect; authentication and VM access were not tested. Continue VM checks through the learner's working interactive session.

### 2026-11-13 — TLS setup interrupted (learner-reported)

The learner ran `make tls && sudo make && sudo make status && make https-check` inside the VM. Execution remained at `sh srcs/tools/setup-tls.sh` until the learner pressed Ctrl-C; Make reported error 143. The workspace helper's signal handler explicitly exits 143. This output does not identify the stalled operation or establish a certificate-generation failure. The chained Docker build/startup and HTTPS checks did not run.

An assistant-side isolated fixture with the current TLS helper, a temporary public domain setting, and a 20-second timeout completed creation in 0.30 seconds and preservation in 0.07 seconds. The fixture was removed without exposing private-key contents. This confirms only local helper behavior; it does not reproduce or resolve the VM delay. Next diagnostic: run the VM helper with shell tracing under `timeout --kill-after=3s 20s` to identify the stalled command.

### 2026-11-13 — TLS generation and validation passed (learner-reported)

The learner supplied the complete trace from `timeout --kill-after=3s 20s sh -x srcs/tools/setup-tls.sh`, followed by diagnostic exit code 0. The helper created the self-signed certificate for `jleal.42.fr`, checked expiry and server-purpose/hostname verification, confirmed matching public keys, applied key mode 0600 and certificate mode 0644, and removed its temporary directory. No private-key contents were printed. Generation and helper validation passed within the timeout. The earlier delay was not reproduced and its cause remains unknown. NGINX build/startup and live HTTPS checks remain pending.

### 2026-11-13 — Complete stack build/startup and HTTPS passed (learner-reported)

Supplied `sudo make` output shows quiet Compose validation succeeded and the build completed all 40 steps in 58.5 seconds, producing `mariadb:inception`, `wordpress:inception`, and `nginx:inception` from custom Dockerfiles using `debian:12-slim`. MariaDB and WordPress reused cached build steps. NGINX installed its packages and copied its configuration and helpers. Compose reported all three containers healthy.

Supplied `sudo make status` output confirms three separate healthy containers. Only NGINX publishes ports: `0.0.0.0:443->443/tcp` and `[::]:443->443/tcp`. Existing MariaDB and WordPress containers remained up six hours; this run is not evidence of their recreation. Supplied `make https-check` output is `HTTPS homepage status: 200`; the helper verifies the certificate and hostname and requests the homepage through VM loopback. This bypasses DNS for that request and does not test Windows access. NGINX startup is consistent with its entrypoint's required `nginx -t`; separate configuration-test output was not supplied.

### 2026-11-13 — Browser connection failure (learner-reported)

After the successful VM HTTPS check, the learner reported Zen's "Unable to connect" page for `jleal.42.fr`. Windows domain resolution, the actual VirtualBox HTTPS forwarding rule, and the browser's host environment have not been confirmed. The error does not identify a root cause or demonstrate a TLS certificate problem. Next diagnostics, not yet executed: resolve the domain using the Windows system resolver and make a bounded Windows `curl.exe` request to loopback 443 using `--resolve` and `--noproxy`. Use `-k` only for this connectivity diagnostic; the earlier VM HTTPS check used certificate verification. Do not change the application or disable firewalls based solely on this browser error.

### 2026-11-13 — Windows resolution passed; loopback HTTPS refused (learner-reported)

Supplied Windows PowerShell `[System.Net.Dns]::GetHostAddresses("jleal.42.fr")` output resolves the domain to IPv4 `127.0.0.1`. Supplied `curl.exe -vkI --noproxy "*" --connect-timeout 5 --max-time 10 --resolve "jleal.42.fr:443:127.0.0.1" https://jleal.42.fr/` output reports connection refused after 13 ms and curl error 7. This fails at TCP connection establishment, before a TLS handshake. Windows system resolution is verified; successful Windows-to-VM HTTPS forwarding is not. Inspect the HTTPS rule on the running VM's NAT adapter that carries the working SSH rule, correcting/adding host `127.0.0.1:443` to guest port 443 as needed. The actual forwarding-rule values have not been supplied, so its absence or misconfiguration remains a hypothesis.

### 2026-11-13 — Windows HTTPS connection passed (learner-reported)

The learner repeated the same Windows `curl.exe` diagnostic after the forwarding guidance. Supplied output shows a successful connection to `127.0.0.1:443`, TLS establishment, and `HTTP/1.1 200 OK` with `Server: nginx` for `HEAD /`. Windows-to-VM HTTPS connectivity now passes. The exact forwarding change was not supplied. This request explicitly bypassed proxies and DNS and used `-k`, so it does not establish Windows certificate trust or browser success. Windows system resolution was verified separately; browser homepage access and administrator login remain pending. The earlier VM GET check verified the certificate and hostname.

### 2026-11-13 — Browser homepage and administrator login passed (learner-reported)

After the successful Windows HTTPS diagnostic, the learner confirmed that both the homepage and administrator dashboard loaded following the browser/login instructions. Browser access and administrator login pass based on this report. The exact certificate exception/trust procedure was not supplied, so Windows certificate trust is not independently established. Content creation/uploads, TLS version restrictions, and full-stack persistence/recovery remain unverified.

### 2026-11-13 — Service configuration and TLS restrictions passed (learner-reported)

Supplied `sudo docker exec inception-nginx-1 nginx -t` output reports syntax OK and configuration test successful. Supplied `sudo docker exec inception-wordpress-1 php-fpm8.2 -t` output reports its configuration test successful. The VM client reports OpenSSL 3.0.22 dated 25 Aug 2026. Using the bounded per-version probes below, TLS 1.2 negotiated `ECDHE-RSA-AES256-GCM-SHA384`, and TLS 1.3 negotiated `TLS_AES_256_GCM_SHA384`; both report certificate verification OK and verified peername `jleal.42.fr`. TLS 1.0 and TLS 1.1 each received `tlsv1 alert protocol version`, SSL alert number 70. These are server rejection alerts, not client-only protocol/cipher failures. The permitted/prohibited TLS version checks pass.

### Reproducible service configuration and TLS checks — passed above

Windows resolution, the loopback HTTPS path, browser homepage access, administrator login, service configuration, and TLS protocol restrictions now pass. Content creation/uploads and full-stack persistence/recovery remain pending.

The TLS results above establish allowed-version negotiation and server-side rejection of TLS 1.0/1.1. Remaining checks include static/PHP routing, denied private files, uploads, and full-stack stop/start/recreation and crash recovery with retained post/upload/account evidence. Test the Ubuntu/42 networking method and proper Git checkout before submission. The browser certificate exception/trust method was not reported; Ubuntu/42 resolution/access and these lifecycle checks remain pending.

Run the following inside the VM from `/home/jleal/Inception`. This diagnostic checks NGINX and PHP-FPM configuration and makes four bounded TLS handshake attempts. The cipher security level is lowered only in the diagnostic client so it can attempt the deprecated protocols; the server configuration is unchanged. Record OpenSSL's version and complete handshake results. TLS 1.2/1.3 should negotiate with certificate verification OK; TLS 1.0/1.1 should receive a server protocol-version alert. A local cipher/protocol error, timeout, or unexpected EOF alone does not prove server-side rejection.

```sh
sudo docker exec inception-nginx-1 nginx -t
sudo docker exec inception-wordpress-1 php-fpm8.2 -t
openssl version
for protocol in tls1_2 tls1_3 tls1 tls1_1; do
    printf '\nTesting %s\n' "$protocol"
    timeout --kill-after=2s 10s openssl s_client \
        -connect 127.0.0.1:443 -servername jleal.42.fr \
        "-$protocol" -cipher 'DEFAULT:@SECLEVEL=0' \
        -CAfile secrets/tls_certificate.crt \
        -verify_hostname jleal.42.fr -verify_return_error \
        -brief < /dev/null
done
```

### 2026-11-13 — Complete stack stop/start and account retention passed (learner-reported)

Supplied `sudo make stop` output shows all three containers stopped successfully (NGINX 1.3 s, WordPress 0.9 s, MariaDB 1.3 s). The subsequent Compose `start --wait --wait-timeout 120` returned with all three healthy. Status confirms retained container creation ages and only NGINX port 443 published. `sudo make wp-users` still lists exactly `site_owner`/administrator and `site_reader`/subscriber; `make https-check` again reports status 200 with certificate verification. Service stop/start, recovery to health, and retained website usernames/roles pass. Container recreation was not performed. The learner has not yet confirmed test-post creation, upload success, or their retention after stop/start, so content persistence remains unverified. The repeated TLS/configuration transcript matches the already-recorded passing results.

### 2026-11-13 — Session closeout at learner request

The learner explicitly confirmed: "I didn't test the upload or persistance" and requested stopping for today. Uploads and content-persistence tests were not performed; no post/upload baseline or container recreation result is available. Do not treat the passing service stop/start and retained usernames/roles as proof of content persistence. The pending procedure below must start by creating and verifying test content before repeating lifecycle operations.

Last supplied runtime state: all three containers healthy after stop/start, only NGINX port 443 published, both website users/roles retained, and certificate-verified HTTPS status 200. Browser homepage/admin login, service configuration, and TLS restrictions passed earlier in the session. No further runtime changes, shutdown, cleanup, or volume removal were performed by the assistant. The cause of the initial TLS-helper delay remains unknown; its bounded retry succeeded. Windows HTTPS initially refused connections and later returned 200; the exact forwarding edit was not reported.

Progress is saved in this WSL workspace. These documentation updates have not been transferred to the VM, whose working copy remains `/home/jleal/Inception`. No service implementation files changed during this session. The assistant cannot connect through Windows SSH from its tool environment; VM checks used learner-supplied output. See [the resume handoff](PLAN.md#next-session) for access details, known state, and remaining work.

### 2026-11-18 — Session resume: health and HTTPS passed (learner-reported)

From `/home/jleal/Inception`, the learner supplied `sudo make status` output showing MariaDB, WordPress, and NGINX all running healthy, each up nine minutes. Only NGINX has published ports: `0.0.0.0:443->443/tcp` and `[::]:443->443/tcp`. Supplied `make https-check` output reports `HTTPS homepage status: 200`; the helper verifies the certificate and hostname.

**Result:** current service health, published-port status, and VM HTTPS access pass. This output does not establish a new browser check, account check, upload, content-persistence result, or container recreation. Create and verify the test post/image before proceeding with the lifecycle procedure below. These notes are updated in the editor workspace; no transfer to the VM has been performed by the assistant.

### 2026-11-18 — Test-post URL supplied (learner-reported)

The learner supplied `https://jleal.42.fr/?p=6` as the test-post URL. This is the candidate baseline for the persistence checks. The assistant has not accessed this VM-local site; successful display of the post text and uploaded image has not yet been explicitly confirmed. Before stopping the stack, confirm both load at this URL. Then run the stop/start procedure below and verify the same content in a private browser window. No new lifecycle or content-retention result has been supplied yet.

### 2026-11-18 — Stop/start, accounts, HTTPS, and post access passed (learner-reported)

The learner supplied successful `sudo make stop` output for all three containers (NGINX 0.8 s, WordPress 0.6 s, MariaDB 1.0 s). Compose `start --wait --wait-timeout 120` returned all three healthy. Subsequent status retained the existing container creation ages and showed only NGINX port 443 published. `sudo make wp-users` listed `site_owner`/administrator and `site_reader`/subscriber; `make https-check` returned status 200. The learner also reported that the test page at `https://jleal.42.fr/?p=6` loaded successfully afterward.

**Result:** service stop/start, account-role retention, verified HTTPS, and browser post access after stop/start pass based on supplied output/report. The learner did not separately describe the uploaded image or confirm use of a private browser window, so image retention remains to be confirmed explicitly. Container recreation has not yet been performed. Next capture account IDs, upload-file hashes, and the persistent salt-file hash before recreation, without printing credentials or salt contents.

### 2026-11-18 — Pre-recreation account and file baseline captured (learner-reported)

The learner supplied successful output from the WordPress container listing account IDs and SHA-256 file fingerprints, saved on the VM at `/tmp/inception-before-recreate.txt`:

```text
ID,user_login,roles
1,site_owner,administrator
2,site_reader,subscriber
a92bb0f4350857a045430b6a2bd51a8168aa01696c7a1cecc11434b9d9b27e8b  /var/www/html/wp-salts.php
06576be2cb441dcbfc4ee47362990bdb5497d7b6cb6505d34a2f8dd67e3082de  /var/www/html/wp-content/uploads/2026/11/MR_ALBERCA-300x200.jpg
7d3a1140a204f8318ca9c619b8a4db4e8178366cb122b96cbb7a07ab0b8e1e0b  /var/www/html/wp-content/uploads/2026/11/MR_ALBERCA.jpg
345984dd551dfd595484b9055d234d572f8eb7936d0966fbedb859aed2b1e10f  /var/www/html/wp-content/uploads/2026/11/MR_ALBERCA-150x150.jpg
```

These are the learner-supplied fingerprints, not independently recomputed hashes. No passwords or salt contents were printed. The original upload and two generated thumbnails are present after stop/start. Explicit browser-image confirmation remains pending. Next recreate containers with existing local images and retained named volumes, capture the same output, compare sorted baseline/result files, and verify the post and image in a private browser window. No recreation result has been supplied yet.

### 2026-11-18 — Forced recreation and persistence passed (learner-reported)

The learner supplied successful output from:

```sh
sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml \
    up --force-recreate --no-build --pull never \
    --wait --wait-timeout 120 &&
sudo make status &&
sudo make db-check &&
sudo make wp-check &&
make https-check
```

All three containers were recreated and became healthy. Status showed new creation ages (MariaDB 52 seconds, WordPress 31 seconds, NGINX 29 seconds), with images `mariadb:inception`, `wordpress:inception`, and `nginx:inception`; only NGINX published port 443. Authenticated MariaDB, WordPress FastCGI/database, and certificate-verified HTTPS checks passed, with homepage status 200. The command reused local images and preserved both named volumes.

The learner captured the same account list and file fingerprints after recreation, sorted them into `/tmp/inception-after-recreate.txt`, and compared against the sorted baseline at `/tmp/inception-before-recreate.txt`. `diff -u` reported no differences and the success message was `Account IDs, salts, and uploads match.` Thus account IDs 1/2 and their administrator/subscriber roles, the persistent salt-file fingerprint, and the original JPG plus both thumbnails match the pre-recreation baseline. No passwords or salt contents were exposed.

The learner explicitly confirmed that the test page `https://jleal.42.fr/?p=6` loaded with its image afterward. Private-window use was requested but not independently confirmed. Together with the earlier stop/start and post check, these results verify retention of website accounts, post access, uploads, and authentication salts through the tested lifecycle operations. This completes the planned persistence check; it does not establish NGINX/WordPress automatic crash recovery or the remaining runtime/submission checks.

Reproduce the fingerprint capture before and after recreation (sort the outputs before comparing so filesystem iteration order does not matter):

```sh
sudo docker exec inception-wordpress-1 sh -ec '
    /usr/local/bin/wpctl user list --fields=ID,user_login,roles --format=csv
    sha256sum /var/www/html/wp-salts.php
    find /var/www/html/wp-content/uploads -type f -exec sha256sum {} +
'
```

### 2026-11-18 — Network, processes, restart policies, and mounts passed (learner-reported)

The learner supplied inspection output for all three running containers:

| Service | PID 1 | Restart policy | Network | Links |
| --- | --- | --- | --- | --- |
| MariaDB | `mariadbd` | `unless-stopped` | `inception` | `null` |
| WordPress | `php-fpm8.2` | `unless-stopped` | `inception` | `null` |
| NGINX | `nginx` | `unless-stopped` | `inception` | `null` |

Network inspection reports `driver=bridge containers=3`. Combined with the explicit Compose network declaration, this verifies service connectivity configuration and absence of host networking or legacy links. PID 1 is the real daemon in each container; earlier stop timings of 0.6–1.0 seconds are within the configured grace period. Source entrypoints hand over with `exec` and readiness loops are bounded, with no keepalive main process.

Persistent mounts are ordinary named volumes: `inception_mariadb_data` at `/var/lib/mysql` read/write in MariaDB; `inception_wordpress_data` at `/var/www/html` read/write in WordPress and read-only in NGINX. Supplied file-secret mounts are read-only (`RW=false`): MariaDB receives `db_password` and `db_root_password`; WordPress receives `db_password`, `wp_admin_password`, and `wp_user_password`; NGINX receives `tls_certificate` and `tls_private_key`. These secret files appear as `bind` mounts in local Compose inspection; they are separate from the two persistent data volumes. No secret contents were printed. These results match the documented service access boundaries.

**Result:** runtime network, absence of links/host networking, PID 1, configured restart policies, data mounts, and scoped secret mounts pass. A configured restart policy is not proof of automatic crash recovery; WordPress and NGINX recovery tests remain pending.

### WordPress crash-recovery procedure — passed; retained for reproduction

Inside the VM, record the current restart count, resolve the WordPress container's host PID, and send SIGKILL only to that process after checking it is greater than 1. Observe recovery without invoking `start`, `restart`, or `up`:

```sh
sudo docker inspect inception-wordpress-1 \
    --format 'before: restarts={{.RestartCount}} health={{.State.Health.Status}}'
wp_host_pid=$(sudo docker inspect inception-wordpress-1 --format '{{.State.Pid}}') &&
    [ "$wp_host_pid" -gt 1 ] &&
    sudo kill -KILL "$wp_host_pid" &&
    sleep 20 &&
    sudo docker inspect inception-wordpress-1 \
        --format 'after: restarts={{.RestartCount}} health={{.State.Health.Status}}' &&
    sudo make wp-check &&
    make https-check
```

Expected: an increased restart count, eventual healthy state, successful FastCGI/database check, and HTTPS status 200. The 20 seconds are an observation interval, not a guaranteed recovery deadline. If health is still starting or a check fails, preserve the state and inspect status/logs before any manual recovery. Recheck the test post/image in the browser afterward. The learner subsequently supplied the passing result recorded below; a new browser post/image check after this crash has not been reported. Docker documents that a manual stop suppresses its restart policy; this host-process crash procedure avoids using a Docker manual-stop operation. See [Docker restart-policy details](https://docs.docker.com/engine/containers/start-containers-automatically/), rechecked on 2026-11-18.

### 2026-11-18 — WordPress automatic crash recovery passed (learner-reported)

Using the host-PID termination procedure above, the learner supplied:

```text
before: restarts=0 health=healthy
after: restarts=1 health=healthy
WordPress FastCGI and database query succeeded.
HTTPS homepage status: 200
```

**Result:** the WordPress container restarted automatically after PHP-FPM process termination, recovered health within the 20-second observation interval, and served the authenticated FastCGI/database check and certificate-verified HTTPS homepage successfully. No manual `start`, `restart`, or `up` was invoked in the supplied procedure. Browser post/image access was verified after the earlier recreation, but has not been separately reported after this crash. No volumes were removed. NGINX automatic crash recovery is the next pending runtime check; MariaDB and WordPress recovery now have passing evidence.

### 2026-11-18 — NGINX automatic crash recovery passed (learner-reported)

The learner supplied the guarded host-PID SIGKILL procedure for `inception-nginx-1`, followed by a 20-second observation interval, without invoking a manual start/restart:

```text
before: restarts=0 health=healthy
after: restarts=1 health=healthy
HTTPS homepage status: 200
```

Supplied `sudo make status` output shows MariaDB, WordPress, and NGINX all healthy; only NGINX publishes port 443. NGINX was up 19 seconds, consistent with automatic recovery after the forced crash. No volumes were removed. A new browser post/image check after the crash tests has not been reported; browser post/image retention after recreation was confirmed earlier.

**Result:** NGINX automatic crash recovery and HTTPS recovery pass. Together with the earlier MariaDB and WordPress checks, automatic crash recovery now has passing evidence for all mandatory services. Next verify private-file denials and certificate-verified delivery of the post, login page, and original uploaded JPG. Remaining Makefile/documentation/submission checks are still pending.

### 2026-11-18 — HTTPS routing and private-file protection passed (learner-reported)

After the WordPress and NGINX crash tests, the learner supplied these results from bounded curl requests inside the VM. Each request explicitly trusted `secrets/tls_certificate.crt`, resolved `jleal.42.fr:443` to VM loopback, bypassed proxies, and discarded the response body:

| Request path | Supplied HTTP status | Result |
| --- | --- | --- |
| `/?p=6` | 200 | WordPress test post reachable |
| `/wp-login.php` | 200 | PHP login page reachable |
| `/wp-content/uploads/2026/11/MR_ALBERCA.jpg` | 200 | Original uploaded JPG reachable |
| `/wp-config.php` | 403 | Database configuration path denied |
| `/wp-salts.php` | 403 | Authentication-salt path denied |
| `/.inception-files-ready` | 403 | Hidden bootstrap marker denied |
| `/wp-content/uploads/inception-check.php` | 403 | PHP path beneath uploads denied |
| `/inception-missing-check.php` | 404 | Missing PHP script rejected |

**Result:** all eight statuses match the expected behavior. The upload PHP probe is a denial/routing check on a nonexistent test path; no PHP payload was uploaded or executed. No confidential response bodies were displayed. These requests establish post/image HTTP access after both crash tests; a new browser report after the crashes was not supplied. Earlier browser post/image access after recreation was learner-confirmed. Service routing/private-file validation is complete for these checks; final Makefile/documentation and submission verification remain pending.

Reproduce from `/home/jleal/Inception` inside the VM:

```sh
for request_path in \
    '/?p=6' \
    '/wp-login.php' \
    '/wp-content/uploads/2026/11/MR_ALBERCA.jpg' \
    '/wp-config.php' \
    '/wp-salts.php' \
    '/.inception-files-ready' \
    '/wp-content/uploads/inception-check.php' \
    '/inception-missing-check.php'
do
    curl --silent --show-error --noproxy '*' \
        --connect-timeout 3 --max-time 10 \
        --cacert secrets/tls_certificate.crt \
        --resolve jleal.42.fr:443:127.0.0.1 \
        --output /dev/null \
        --write-out "%{http_code}  $request_path\n" \
        "https://jleal.42.fr$request_path" || break
done
```

### 2026-11-18 — Compose validation passed; no VM Git repository yet

The learner supplied successful `sudo make config` output (`docker compose --env-file srcs/.env -f srcs/docker-compose.yml config --quiet`) followed by `Compose configuration OK`. Git reports version 2.39.5. `git rev-parse --show-toplevel` fails with `fatal: not a git repository (or any of the parent directories): .git`; consequently the conditional tracked-file checks did not run. The learner confirmed that no remote project repository has been created yet. The VM working directory is a source copy, and a local repository must be established before staging/history can be audited. No repository initialization, commit, or push has been reported.

**Assistant source review:** `make -n all secrets tls config build stop start restart down logs status db-check wp-check wp-users https-check` succeeded in the editor workspace. All target expansions match the documented implementation and use the intended Compose/env paths. This is a Make dry run, not runtime execution of each target. In particular, standalone `start`, `restart`, `down`, and `logs` remain source-reviewed/dry-run commands; the health-waiting Compose `start` and forced-recreation paths have separate supplied VM evidence. No unnecessary stop/removal cycle was performed for this review. Docker remains absent from the editor PATH, and editor Git metadata is still unusable; it was not modified.

README and operator/developer documentation have been reviewed for English, required sections/comparisons, actual service behavior, commands, and accurate AI disclosure. Previously pending persistence/recovery/routing statements are superseded by the dated evidence. Documentation transfer and the submission Git/secrets audit remain pending. The prepared transfer archive `/tmp/inception-docs-2026-11-18.tar` was verified against its 12-entry path/type whitelist and current file contents. It contains only `README.md`, `USER_DOC.md`, `DEV_DOC.md`, `docs/`, and `.gitignore`; it excludes application configuration, real secrets, runtime data, and Git metadata. Packaging does not establish transfer to the VM.

### 2026-11-18 — Documentation transfer / Git setup reported complete; verification pending

After receiving WSL `scp.exe`, VM archive extraction, Git initialization, and follow-up ignore/staging instructions, the learner replied `Done`. This is a learner-reported completion, not supplied command evidence. No transfer transcript, Git status, staged-file list, or ignore-check output was supplied. Confirm the actual VM repository/staging state and secret exclusions before recording initialization/staging as verified or making a first commit. No commit or remote repository has been reported. This new evidence entry is saved in the editor workspace after the reported transfer and is not automatically synchronized to the VM.

### 2026-11-18 — Staging and secret-scan instructions reported done

The learner replied `done` after instructions to inspect `git status --short`, tracked environment/secret paths, ignore rules, and scan the Git index for the actual local password/private-key file contents using `git grep --cached -l -F -f ...`. No output or explicit clean-scan result was supplied. Record this as learner-reported completion only; the assistant has not independently confirmed staged filenames, matching secret paths, or the scan exit/result. The scan was designed to print filenames only, never confidential values. The next instructed step is a local initial commit conditional on no secret matches and only `secrets/README.md` among the tracked environment/secret paths. No commit hash, history audit, or remote has been reported yet. These later evidence updates remain in the editor workspace until another explicit synchronization.

### 2026-11-18 — Initial commit needs Git author identity

The learner supplied `git commit -m "Implement mandatory Inception stack and validation docs"` output reporting `Author identity unknown` and failure to auto-detect an email address. This attempt created no commit. Configure `user.name` and `user.email` locally in the VM project repository, using the learner's chosen author identity, then retry the commit and inspect its hash. Do not infer an author email from the VM username/hostname or require global Git settings. Staged-secret checks were previously reported done without output; this author error is not evidence that those checks passed.

### 2026-11-18 — Initial VM Git commit created (learner-provided output)

The learner configured repository-local author identity and supplied successful root-commit output:

```text
[master (root-commit) e9ce0ba] Implement mandatory Inception stack and validation docs
53 files changed, 2462 insertions(+)
e9ce0ba (HEAD -> master) Implement mandatory Inception stack and validation docs
```

The supplied create-mode list contains the root Makefile and required English guides, `.gitignore`, `AGENTS.md`, supporting documentation, the preserved subject/assets, `srcs/.env.example`, Compose/daemon examples, and all custom service Dockerfiles/configuration/helpers. Under `secrets/`, only `secrets/README.md` appears; no real `srcs/.env`, password files, TLS private key, or runtime-data path appears in that list. This verifies creation of a usable local VM repository and inclusion of the expected project paths, rather than merely reporting a command as done. File paths alone do not prove absence of confidential values inside committed files; scan the actual commit against the current local password/private-key files before any push. Earlier staged-scan instructions were reported done without their output.

The earlier author-identity failure is resolved. The commit was created by the learner in the VM, not by assistant tools in the editor workspace; the editor's mounted `.git` metadata remains untouched. No remote URL/push has been supplied. The documentation archive transfer was previously reported done, and the commit includes the documentation files, but later editor evidence updates are not automatically part of `e9ce0ba`; synchronize them deliberately. A clean working tree and full commit-history secret scan have not yet been supplied.

### 2026-11-18 — Committed secret paths confirmed; content-scan retry required

The learner supplied `git status --short` showing one untracked file, `gettyimages-170462856-612x612.jpg`. It is outside the committed file list and need not be deleted for this audit. `git ls-tree -r --name-only HEAD -- srcs/.env secrets` prints only `secrets/README.md`, confirming that the real environment and secret files are absent from these tracked paths in the current commit.

The pasted `git grep` command lost its shell continuation backslashes. Git ran without any patterns and failed with `fatal: no pattern given`; Bash then attempted each `-f` line as a separate command. The subsequent captured status was 127 from the last failed `-f` command, not a valid Git content-scan result. No clean committed-content scan can be claimed from this output. Retry the full `git grep -l -F -f ... HEAD -- .` command on one physical line and immediately print its exit status. For this Git grep check, 1 means no match, 0 means matching filenames were found, and other values indicate an error. Do not print actual secret-file contents.

### 2026-11-18 — Committed-content scan passed (learner-reported exit status)

After receiving the corrected single-line Git command, the learner confirmed scan exit code `1`. The command checked the committed tree at `HEAD` against all four current local password files and the TLS private key, using fixed-string patterns read from files and listing matching filenames only:

```sh
git grep -l -F -f secrets/db_password.txt -f secrets/db_root_password.txt -f secrets/wp_admin_password.txt -f secrets/wp_user_password.txt -f secrets/tls_private.key HEAD -- .
printf 'Scan exit code: %s\n' "$?"
```

**Result:** no matches for those current confidential values in the committed tree, based on the learner-reported exit status. The supplied commit was the local root commit `e9ce0ba` on `master`; no additional history was reported. Combined with its 53-file list, tree inspection showing only `secrets/README.md` under the confidential paths, and source review of secret-file handling, the planned initial local secrets audit passes within that scope. This exact-value check is not a general detector for arbitrary unknown credentials; repeat the relevant audit after later source/secret changes before submission. The root working copy contains an untracked JPG, which was not included in this commit. No secret values were pasted into the conversation/evidence.

Remaining work: synchronize the accumulated documentation/evidence to the VM and commit those documentation-only updates, select/configure the intended remote/submission repository, validate Ubuntu/42 access, and complete peer review/defense preparation. The last reported runtime state is healthy; no new shutdown or service changes were performed during the Git work.

### 2026-11-18 — GitHub destination selected; SSH setup pending

The learner reports creating `https://github.com/JTLSchillereff/Inception.git` and explicitly requests pushing the existing VM repository there, renaming the branch to `main`. They then ask which SSH key to add for pushing from the VM. The intended SSH remote is `git@github.com:JTLSchillereff/Inception.git`. This establishes the destination and authorization to push, but no remote configuration, branch rename, authentication test, documentation-checkpoint commit, or successful push output has been supplied yet.

The Git client runs in the VM, so the relevant credential is the VM user's SSH key pair under `~/.ssh/`; add only its public `.pub` file to GitHub as an authentication key. Reuse an existing suitable key, or generate Ed25519 if none exists; keep its private file in the VM and outside the project. After registration, test with `ssh -T git@github.com`, verifying the first-connection host fingerprint against GitHub's published fingerprints. Configure `origin` with the SSH URL and perform the authorized ordinary push, without force-pushing. GitHub's official generation/addition/testing instructions were checked on 2026-11-18:

- [Generate a key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent)
- [Add the public key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account)
- [Test SSH authentication](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection)

Assistant tools cannot operate the VM's usable Git checkout from this editor session; the learner must run these Git/SSH commands in the existing VM session. The editor's unusable mounted `.git` remains untouched.

### 2026-11-18 — GitHub HTTPS push rejected; SSH remote switch pending

The learner supplied `git remote add origin https://github.com/JTLSchillereff/Inception.git`, `git branch -M main`, and two failed `git push -u origin main` attempts. Both pushes used HTTPS and were rejected with `Invalid username or token` and `Password authentication is not supported for Git operations`. No successful push has occurred in supplied evidence. The existing `origin` is configured for HTTPS; adding an SSH public key alone would not change this URL or these credential prompts.

The learner previously inspected `/etc/ssh`, whose listed `ssh_host_*` files are the VM's server host keys. GitHub client authentication should instead use the `jleal` user's public key under `/home/jleal/.ssh/`, with its private key retained there. No user-key generation/registration or successful `ssh -T git@github.com` result has been supplied. Next change the existing remote with `git remote set-url origin git@github.com:JTLSchillereff/Inception.git`, test SSH authentication, and only retry the authorized push once the test identifies the expected GitHub account. The GitHub SSH test normally exits 1 even on successful authentication, so do not gate the push on that command's zero exit status alone. Use the authentication message to assess the result. Do not record or paste passwords/tokens/private keys. This Git work has not changed running services or volumes.

### 2026-11-18 — SSH/push completion reported; remote hash verification pending

The learner replied `done` after instructions to switch existing `origin` to the GitHub SSH URL, test authentication, and push `main`. No SSH success message, push transcript, or remote commit hash was supplied, so record completion as learner-reported. Assistant web attempts to fetch the GitHub repository and raw `main/README.md` both failed with `Cache miss`; these failures do not establish repository visibility, absence, or push success/failure. No assistant Git push was performed, and the editor metadata remains untouched.

Verify from the VM with `git rev-parse HEAD` and `git ls-remote --heads origin main`. Matching full commit hashes establish that the intended remote branch contains the local committed tip. If they differ or authentication fails, inspect that specific result before making further changes. Later editor-only documentation entries are not automatically in the VM commit/remote; their synchronization remains a separate checkpoint. Ubuntu/42 access and peer review/defense preparation also remain pending.

### 2026-11-18 — GitHub main matches the VM HEAD (learner-provided output)

The learner supplied:

```text
$ git rev-parse HEAD
682140d7bf1b31dfa6541bd60eebbcfee7ef1811
$ git ls-remote --heads origin main
682140d7bf1b31dfa6541bd60eebbcfee7ef1811        refs/heads/main
```

**Result:** the current local committed tip and remote `main` match exactly. This verifies the authorized push to the selected GitHub repository, `JTLSchillereff/Inception`, without relying on the earlier ambiguous `done` or failed web fetches. Initial commit `e9ce0ba` is the previously recorded root; the latest verified local/remote tip is now `682140d7bf1b31dfa6541bd60eebbcfee7ef1811`. The tip's commit message and full changed-file list were not supplied; do not invent them. Authentication succeeded for the remote read, but these two outputs alone do not reveal the remote protocol or exact SSH key used.

No new service changes, shutdown, volume removal, or assistant-created Git commits occurred. The actual Git operations ran in the learner's VM; the editor workspace's unusable mounted `.git` is unchanged. This evidence entry and subsequent editor-note updates are newer than the reported documentation checkpoint and need deliberate synchronization when the next documentation checkpoint is made. Do not create an endless commit cycle merely to put a commit's own hash into its own documentation.

Current handoff: mandatory service runtime checks pass, local Git is usable, initial root-commit secret-path/current-value checks pass within their recorded scope, and the GitHub backup matches the VM committed tip. Remaining pre-evaluation work is Ubuntu/42 VM/domain/browser access, peer review/defense rehearsal, and final documentation/secret/history/required-file checks in the actual evaluation submission repository after any later changes. No bonuses have been implemented. Last supplied stack state was all three containers healthy; Git operations did not stop them.

### Content and stop/start persistence procedure — retained for reproduction

In the browser, publish a test post titled `Inception persistence check`, upload a small PNG/JPEG through WordPress, and insert it into the post. Confirm the published post and image load and retain the post URL. This provides both SQL content and website-volume data to check after lifecycle operations.

Then, inside the VM from `/home/jleal/Inception`, stop the stack and start its existing containers with a bounded health wait. Docker's [Compose start reference](https://docs.docker.com/reference/cli/docker/compose/start/) documents `--wait` and `--wait-timeout`. This stage preserves containers and volumes; container recreation is a separate follow-up.

```sh
sudo make stop &&
sudo docker compose --env-file srcs/.env -f srcs/docker-compose.yml \
    start --wait --wait-timeout 120 &&
sudo make status &&
sudo make wp-users &&
make https-check
```

After health passes, open the published post in a private browser window and check its text and uploaded image. Record the supplied command output and observed content retention before marking stop/start persistence passed. Do not remove volumes. After this succeeds, compare content, upload hashes, account IDs, and authentication salts across container recreation.

```text
Date and check:
VM distribution / Docker / Compose / image versions:
Command or reproducible procedure:
Expected result:
Actual result:
Pass / fail / blocked, with reason:
Follow-up:
```

## Explain during the defense

- Trace an HTTPS request through NGINX, FastCGI, PHP-FPM, WordPress, and MariaDB.
- Explain why a VM and containers are both used here.
- Explain Dockerfile layers, image vs container, and why application images are built locally.
- Explain PID 1, foreground execution, `exec`, termination signals, and restart policies.
- Explain service-name resolution, internal ports, and published ports.
- Explain the exact named-volume configuration, backing location, and persistence after recreation.
- Explain environment configuration, service-scoped secrets, and first-run initialization.
- Explain each required README comparison and perform a small configuration change with validation.

### 2026-11-24 — Existing editor directory connected to GitHub history

**Assistant-executed Git checks:** no `.git` entry existed before setup. An SSH `git ls-remote --symref` returned default branch `main` at `682140d7bf1b31dfa6541bd60eebbcfee7ef1811`. Initialized Git metadata in place, added `origin` as `git@github.com:JTLSchillereff/Inception.git`, fetched history, attached local `main` to the remote tip, populated only the index, and configured upstream `origin/main`. No working files were overwritten and no second editor checkout was created.

Initial `git status --short --branch` showed seven modified documentation files: `DEV_DOC.md`, `README.md`, `USER_DOC.md`, `docs/DECISIONS.md`, `docs/EVALUATION.md`, `docs/PLAN.md`, and `docs/REQUIREMENTS.md`. No untracked or staged changes were reported. Application files matched the fetched commit.

During the subsequent documentation task, local inspection found HEAD `ee1a489ac2672f3c92f64697edd7198c1cf1b862` (`first push from WSL`), upstream `origin/main`, and a clean working tree before these new documentation edits. Local branch/tracking references were aligned; the assistant did not create that commit or independently re-read its live remote tip. `git diff --quiet -- srcs Makefile` also succeeded.

**Result and limits:** editor Git status/history/diff inspection now works, superseding earlier editor metadata limitations. Use reviewed commits/pushes here and `git pull --ff-only` in the existing VM checkout. No VM pull, build, service restart, runtime test, or full-history secret audit was performed by this setup. These documentation edits still need committing/pushing and pulling into the VM.

### 2026-11-24 — Submission preparation and editor history audit

**Learner context:** VM/editor synchronization is reported complete; the learner is on Windows at home. The assigned submission repository is separate from the personal GitHub repository; the learner plans to copy source and remove supplementary material there. New preparation changes still require an ordinary Git synchronization checkpoint.

**Assistant-executed read-only checks at editor HEAD `91afc5f`:** clean working tree on `main` tracking `origin/main`; required root guides/Makefile, Compose, and all three custom Dockerfiles are tracked. All four commits reachable through local refs were inspected for confidential/runtime paths: no real dotenv files, secret files beyond `secrets/README.md`, private-key files, SQL exports, VM images, or tracked data/backup/artifact directories were found. Content-pattern checks for private-key headers, common token formats, and 64-character hex strings found only recorded base-image digests and persistence file fingerprints in the decision/evaluation documents. Those matches were reviewed with hex values redacted. The original subject and assets are unchanged from the root commit.

**Limits:** this pattern/path review is not a general credential detector or an exact scan against VM passwords. None of the five current confidential files is present in the editor checkout. Run the exact-value scan inside the VM and audit the final submission copy/history separately. An unrelated root JPG is tracked in the personal repository; it is supplementary material, not runtime validation evidence. Docker remains unavailable on the editor PATH, and no VM runtime result was produced by this audit.

**Pending checkpoints:** fresh VM configuration/health/users/HTTPS; home browser confirmation; VM credential-value scan; Ubuntu/42 networking/browser access; peer review and live-change rehearsal; and required-file/link/secret/history verification of the exact assigned submission repository.

### 2026-11-24 — Fresh VM configuration, health, users, and HTTPS passed

**Learner-provided VM output:** from `/home/jleal/Inception`, Git status is clean on `main` tracking `origin/main`, with HEAD `91afc5f`, matching the editor tip before preparation edits. `sudo make config` completes quiet Compose validation. `sudo make status` shows MariaDB, WordPress, and NGINX healthy, running for two hours, with only NGINX publishing host port 443 (IPv4/IPv6). No image rebuild or container recreation was performed.

`sudo make db-check` reports authenticated query success; `sudo make wp-check` reports successful WordPress FastCGI/database access. `sudo make wp-users` lists `site_owner` as administrator and `site_reader` as subscriber. `make https-check` reports HTTPS homepage status 200 with the helper's certificate/hostname verification.

**Result:** the fresh VM configuration/health/users/HTTPS checkpoint passes and the initial VM/editor synchronization now has matching supplied HEAD evidence. Browser confirmation and the current-secret scan are separate pending checks. Preparation documentation/comment changes made afterward need another ordinary Git push/pull checkpoint.

**Editor preparation checks:** local Markdown file-link targets and code-fence balance pass; the README's required italic first line is retained. `git diff --check` and dry-run expansion of all documented Make targets pass. The sole Compose change is its status comment; Makefile, service implementation, original subject, and assets are unchanged. A live GitHub branch read before the preparation commit returned `91afc5f49e92f86b4b402fb06a7cc7f04d83c689` for `origin/main`. No new Docker runtime check was run in the editor.

### 2026-11-24 — Home browser confirmed; credential scan retry pending

The learner replied `it works` to the combined check of the Windows homepage, administrator login as `site_owner`, and existing test post `https://jleal.42.fr/?p=6` with its uploaded image. These home browser checks pass as learner-confirmed. The certificate exception/trust method was not specified.

The first supplied full-history credential scan paste was split across filenames and command lines. Bash reported syntax/permission errors and the uncontained `exit 2` closed SSH; this is not a credential-scan result. A replacement was provided with short lines and an isolated Bash here-document so an error does not close the SSH session. Keep this checkpoint pending until valid output is supplied. No secret values were displayed.

### 2026-11-24 — Reusable credential-history audit helper validated

After the learner flagged the question-card script formatting as difficult to copy, added `srcs/tools/audit-git.sh` and the root target `make audit-secrets`. The helper reads all five current confidential files as fixed-string pattern files, scans every commit reachable through local refs, prints matching filenames only, and exits 0 for no match, 1 for matches, or 2 for an incomplete/error condition. Missing/unreadable/empty files and empty history cannot produce a pass. An optional secret-directory argument supports inspecting a separate submission checkout without copying credentials into it.

**Assistant-executed validation:** POSIX shell syntax passes. Temporary Git repositories with synthetic credentials confirmed clean-history success, safe invocation from outside the project directory, an external credential-directory path containing spaces, rejection of missing/empty files and empty history, detection of a committed credential, and detection of that credential after removal at HEAD. Captured output was checked for absence of every synthetic secret value. The fixtures were temporary and did not touch real project credentials, containers, or persisted data.

**Scope:** this is repository inspection tooling, not a service/container change. Existing image build definitions and runtime service settings are unchanged. VM execution against real local credential files remains pending. The helper scans committed history; uncommitted/staged material, unknown older credentials, and the exact final submission still need their relevant reviews. Use the short pull/Make commands instead of copying the earlier question-card scripts.

### 2026-11-24 — VM current-credential history audit passed

The learner supplied successful output from `make audit-secrets` inside `/home/jleal/Inception`:

```text
sh srcs/tools/audit-git.sh
PASS: current secret-file patterns absent from 6 commits.
Scope: committed files reachable through local Git refs.
```

**Result:** no fixed-string patterns from the four current VM password files or TLS private-key file matched the six reachable commits inspected. Required credential-file checks and Git enumeration completed successfully; this supersedes the pending/failed pasted-command audit status above. No secret values were displayed.

**Scope:** this is learner-provided VM evidence for the repository history inspected at that checkpoint, not an assistant-run VM command, a general detector for unknown historical credentials, or a scan of uncommitted material. It does not validate the separate assigned submission repository. Record later source/credential changes and audit that exact final tree/history before submission. Documentation-only recording of this result needs no service rebuild or repeat of the passing stack tests.

**Next:** rehearse the defense and a small live change, obtain peer review, verify Ubuntu/42 VM/domain/browser access when available there, and audit the final submission copy after supplementary-file removal. Keep those checklist items open until they are actually completed.
