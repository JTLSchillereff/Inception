# Decision log

Record the date, chosen behavior, reason, evidence, and practical consequences. A proposal is not an accepted or verified implementation.

## Established by the subject

- Source: supplied Inception subject v5.4.
- Required environment: a VM running a Compose-managed stack.
- Mandatory services: NGINX, WordPress + PHP-FPM, MariaDB, each built locally and isolated in its own container.
- Entry point: HTTPS on NGINX port 443 only, with TLS 1.2 and/or 1.3.
- Persistent storage: two named volumes, with data under `/home/<login>/data`.

## Workspace preparation — 2026-11-09

**Chosen:** keep the original subject and assets in place, implementation under `srcs/`, required guides at the root, and supporting notes under `docs/`. Keep actual secrets and runtime artifacts ignored. Complete the mandatory stack before bonuses.

**Reason:** preserve traceability to the supplied subject and keep the submission structure recognizable while accumulating useful learning material.

**Observed limitation:** Docker is not available on PATH in this editor environment. `git status` reports that this directory is not a Git repository; `.git` is a mounted read-only directory without usable metadata. No attempt was made to replace it. These observations apply to initialization and should be rechecked when the environment changes.

## Learner identity and VM setup — 2026-11-10

**Accepted:** the learner explicitly confirmed the 42 login `jleal`. Use `jleal.42.fr` for the website and `/home/jleal/data` for persistent data on the VM. README attribution and the nonconfidential environment example now use this identity.

**Environment:** VirtualBox on Windows for home development; VirtualBox on Ubuntu at 42. The learner reports successful SSH access to the `inception` VM and supplied output identifying Debian 12 Bookworm, user `jleal`, and SSH state `active`. These are learner-reported results, not checks executed by the assistant. See [evaluation evidence](EVALUATION.md).

**Docker setup evidence:** the learner subsequently supplied Docker Client and Server version `29.9.3` (`linux/amd64`), containerd `v2.4.2`, Compose `v5.7.0`, and Docker service state `active`. Engine installation and daemon connectivity are verified from that supplied output; no application has been built or run.

**Pending:** confirmation of the actual NAT/SSH forwarding rule, website networking, and transfer validation on a 42 machine. Container base selection is separate from the guest OS selection.

## Source transfer and container base — 2026-11-10

**Source transfer verified from learner-provided output:** Windows PowerShell `scp -P 2222` copied the 360 KB source archive successfully. The learner reconnected to the VM, extracted it into `/home/jleal/Inception`, and listed the expected root documents and source/reference directories. The initial archive omits Git metadata; it is a source copy, and a proper submission checkout is still pending. See [evaluation evidence](EVALUATION.md).

**Chosen base:** use `debian:12-slim` for all three custom service Dockerfiles. Official sources checked on 2026-11-10: [Debian releases](https://www.debian.org/releases/) identifies Debian 13 Trixie as stable and Debian 12 Bookworm as oldstable; the [official Debian image listing](https://hub.docker.com/_/debian) includes `12-slim` among the Bookworm slim tags. Thus Debian 12 is the penultimate stable major release at this check.

**Reason and consequences:** one distribution reduces packaging and configuration differences among services. The numeric release tag stays on Debian 12 instead of following the stable alias; security rebuilds can update the image behind the tag. The learner successfully pulled `debian:12-slim` with digest `sha256:734a72b3d6142a71993b4bc580ca01d8ca687f77a2c422d96a961d3376b179bc`. The base is a minimal container filesystem, separate from the Debian guest installer. Package installation and all custom image builds still require validation inside the VM. Recheck the release requirement if implementation is delayed across a Debian stable release.

## MariaDB source and incremental orchestration — 2026-11-10

**Status: MariaDB build, startup, SQL, volume location, automatic crash recovery, and crash-probe retention verified from learner-provided VM output.** This service was first implemented alone in `srcs/docker-compose.yml`, driven by the root Makefile; source now also includes WordPress/PHP-FPM. Separate stop/start and recreation probe outputs have not been supplied. NGINX is pending, and no host ports are published yet.

**Build and execution:** custom `mariadb:inception` image from `debian:12-slim`, installing Debian's `mariadb-server` and `mariadb-client` packages. `pull_policy: build` ensures the application image is locally built. The entrypoint hands over using `exec mariadbd`; the daemon runs in the foreground as the `mysql` OS user. Compose defines the `inception` bridge network and `unless-stopped` restart policy. The ordinary local volume `inception_mariadb_data` mounts at `/var/lib/mysql`.

**Initialization:** only an empty data directory is initialized with `mariadb-install-db --skip-test-db`. A network-disabled temporary server is probed at most 30 times, each probe limited to two seconds. SQL creates the WordPress database and its dedicated SQL user, grants database-scoped permissions, and sets the local root password while preserving Unix-socket root authentication. After orderly temporary-server shutdown, an initialization marker is written. Future starts preserve the existing data. An existing nonempty directory without the marker fails for investigation rather than being reset. An interrupted first initialization can require manual recovery; no automatic deletion is implemented.

**Secrets and checks:** ignored host password files contain 64 hex characters generated by `make secrets`; only filenames are logged. Compose grants file access to MariaDB. The entrypoint reads files itself and never exports passwords. Hex validation and constrained database/user names keep SQL interpolation explicit. The health check performs `SELECT 1` over TCP as the application SQL user, using a temporary mode-0600 client file under `/run/mysqld` rather than password arguments/environment variables. That authenticated check and recovery after a crash passed; dedicated stop/start/recreation outputs remain unreported.

**Sources checked:** [Debian Bookworm MariaDB package](https://packages.debian.org/bookworm/mariadb-server), [MariaDB initialization](https://mariadb.com/docs/server/clients-and-utilities/deployment-tools/mariadb-install-db), [MariaDB authentication](https://mariadb.com/docs/server/security/user-account-management/authentication-from-mariadb-10-4), and [Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/). WordPress website accounts are separate from these SQL accounts and are still pending.

## WordPress/PHP-FPM stage — 2026-11-10

**Status: source implemented; PHP lint, image build, and runtime checks pending in the VM.** Add custom image `wordpress:inception` from `debian:12-slim`, installing Debian's PHP 8.2 FPM/CLI and required extensions. Pin WordPress source to 7.1.4 and WP-CLI to 2.12.0. Official sources checked on this date: [WordPress releases](https://wordpress.org/download/releases/), [WP-CLI release](https://github.com/wp-cli/wp-cli/releases/tag/v2.12.0), [Debian PHP-FPM](https://packages.debian.org/bookworm/php8.2-fpm), and [WordPress/PHP compatibility](https://make.wordpress.org/hosting/handbook/server-environment/). The build performs PHP lint and FPM configuration validation; none has run in this editor because PHP and Docker are absent.

**Runtime:** PHP-FPM runs in the foreground on internal port 9000 with `www-data` workers; no web server is installed in its container. Compose waits for MariaDB health and mounts ordinary named volume `inception_wordpress_data` at `/var/www/html`. There are still no published ports; NGINX/TLS is the next stage. `clear_env=no` preserves explicitly supplied public service settings for PHP; no password values are environment variables.

**Initialization:** seed an empty website volume from the source downloaded into the image, create a password-free configuration file and persistent random authentication salts, then wait at most 30 bounded probes for database access. WP-CLI installs the HTTPS-configured site and creates the two example website accounts, `site_owner` as administrator and `site_reader` as subscriber. Reject administrator names containing `admin` in any case. Website passwords arrive via WP-CLI stdin prompts, per the [official installation example](https://developer.wordpress.org/cli/commands/core/install/). A completion marker prevents repeated user creation or password resets; existing content/configuration/salts are retained. Core source updates in a new image do not automatically replace persisted website files. Automatic core updates are disabled for explicit version control in this learning stack; updates require a deliberate maintenance operation.

**Worker secret access:** host files stay mode 0600. The root entrypoint reads and validates the Compose secrets and copies only the DB secret to `/run/wordpress/db_password`, mode 0400 owned by `www-data`, on a tmpfs mount. PHP reads that file at runtime. WordPress never receives the database-root secret. Website administrator and subscriber secrets remain root-readable bootstrap inputs.

**Readiness:** a FastCGI request executes an out-of-webroot health script through the real PHP-FPM worker, loads WordPress, verifies installation and an actual database query, and returns a fixed marker. `make wp-check` runs it directly; `make wp-users` lists usernames/roles only. CLI helpers run as `www-data`. Browser access, actual accounts/roles, repeated startup, uploads, and website-volume persistence remain unverified.

## NGINX and local TLS — 2026-11-10

**Status: source prepared; VM build, NGINX configuration test, startup, HTTPS, protocol, and browser checks pending.** Build custom `nginx:inception` from `debian:12-slim` using Debian's NGINX package. Run its entrypoint with `exec nginx -g 'daemon off;'`. The entrypoint substitutes only `DOMAIN_NAME` into the server template, preserving NGINX variables, and executes `nginx -t` after TLS secrets are mounted. Compose publishes only `443:443`; NGINX shares website storage read-only and receives only TLS files. Password secrets stay with their intended services.

**HTTPS and application routing:** a single server listens on 443 and permits only TLS 1.2 and TLS 1.3. Static files are served from `/var/www/html`; PHP files are forwarded to `wordpress:9000` through FastCGI with the HTTPS context. Requests for hidden/configuration/salt files and uploaded PHP-like files are denied. Docker's embedded DNS resolver and a variable FastCGI destination allow re-resolution after the WordPress container changes IP. No HTTP port 80 or extra application port is published.

**Certificate choice:** `make tls` generates a one-year self-signed RSA certificate and unencrypted mode-0600 private key in ignored host files. The DNS SAN matches `DOMAIN_NAME`, which the helpers read as a literal hostname from `.env` without executing it as shell. Existing valid pairs are retained; expiry, hostname/trust, and matching public keys are checked before reuse. The certificate is local, so browsers initially report an untrusted issuer. No public CA or DNS ownership is required for this local setup. The NGINX and host HTTPS checks trust this certificate explicitly and verify the name instead of using an insecure client flag.

**Home access:** Windows VirtualBox NAT will forward Windows loopback 443 to VM 443, and Windows hosts mapping will associate `jleal.42.fr` with `127.0.0.1`. Existing SSH forwarding remains separate VM management. These HTTPS steps have not been verified yet. At 42, use a reachable guest address (for example via a host-only adapter alongside NAT) and map the domain to it. That Linux access method needs verification: forwarding host port 443 from an unprivileged VirtualBox process on Linux is restricted. Do not assume the Windows forwarding rule transfers unchanged.

**Sources checked on 2026-11-10:** [Debian NGINX package](https://packages.debian.org/bookworm/nginx), [NGINX TLS](https://nginx.org/en/docs/http/ngx_http_ssl_module.html), [NGINX FastCGI](https://nginx.org/en/docs/http/ngx_http_fastcgi_module.html), [Docker DNS](https://docs.docker.com/engine/network/#dns-services), [OpenSSL certificate requests](https://docs.openssl.org/3.0/man1/openssl-req/), and [VirtualBox networking](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/networkingdetails.html).

## Named-volume storage approach — 2026-11-10

**Status: daemon data root and first named-volume location verified from learner-provided output.** Docker uses `/home/jleal/data/docker`; the MariaDB volume uses local-driver mountpoint `/home/jleal/data/docker/volumes/inception_mariadb_data/_data` with options `null`. Website storage and persistence tests remain pending. The example is [srcs/docker-daemon.json.example](../srcs/docker-daemon.json.example); setup steps are in [DEV_DOC.md](../DEV_DOC.md#named-volume-storage-setup-on-the-fresh-vm).

**Reason:** this places named-volume backing directories beneath the subject's required `/home/jleal/data` path without selecting bind-backed local volumes. This is our interpretation of the supplied subject's wording; actual paths and volume options must be demonstrated during validation.

**Consequences:** this is a daemon-wide setting for the dedicated VM, applied before project images, containers, or volumes are created. Changing it does not migrate existing Docker objects; an already-used VM requires a separate migration plan. With the containerd image store used by fresh Docker 29+ installations, images and container snapshots can remain in `/var/lib/containerd`; the named-volume storage follows Docker's `data-root`. There is no need to relocate containerd for the subject's two volume paths. See [Docker daemon storage documentation](https://docs.docker.com/engine/daemon/), checked on 2026-11-10.

**Verification:** restart, active state, and `DockerRootDir` checks succeeded in learner-provided output. Separate `dockerd --validate` output has not been supplied. Inspect both Compose-created volumes later for actual mountpoints under that root and absence of bind options. Application persistence remains a separate runtime check.

## NGINX validation update — 2026-11-13

**Verified from learner-provided VM output:** TLS generation and helper validation, quiet Compose validation, all three custom image builds, three healthy containers, only NGINX port 443 published, and certificate-verified HTTPS homepage status 200. This supersedes the pending NGINX build/startup and basic HTTPS status recorded in the 2026-11-10 entries. Existing MariaDB and WordPress containers were retained; this is not a recreation/persistence check. Windows forwarding/resolution, browser login, explicit TLS protocol tests, and full-stack persistence/recovery remain pending. See [evaluation evidence](EVALUATION.md).

## Windows access validation update — 2026-11-13

Windows system resolution to `127.0.0.1`, HTTPS forwarding with a 200 response, and browser homepage/admin dashboard access are now learner-confirmed. This supersedes the pending Windows access status above. The Windows curl diagnostic used `-k`; the exact browser certificate exception/trust action was not supplied. Explicit TLS version enforcement, content uploads, full-stack lifecycle checks, and Ubuntu/42 access remain pending.

## TLS enforcement validation update — 2026-11-13

Supplied VM output confirms both NGINX and PHP-FPM configuration tests succeeded. OpenSSL 3.0.22 negotiated TLS 1.2 and TLS 1.3 with certificate/hostname verification OK; TLS 1.0 and TLS 1.1 received server protocol-version alerts (70). The legacy probes lowered only their client security level to permit attempting those protocols. This supersedes the pending explicit TLS enforcement status above. Content creation/uploads and full-stack lifecycle checks remain pending.

## Persistence validation update — 2026-11-18

**Verified from learner-provided VM output and browser report:** stop/start and forced recreation of all three containers recovered health, authenticated SQL/FastCGI, and certificate-verified HTTPS. Account IDs/roles, authentication-salt fingerprint, and original upload/thumbnail fingerprints matched before and after recreation; the test post and image loaded afterward. Both named volumes were retained. This supersedes the earlier pending persistence/recreation status. No new storage design was introduced. NGINX/WordPress automatic crash recovery, runtime inspection, and submission checks remain pending; see [evaluation evidence](EVALUATION.md).

## Local VM Git repository established — 2026-11-18

**Verified from learner-provided output:** the VM source copy is now a local Git repository, with root commit `e9ce0ba` on `master` containing 53 project files. The learner configured author identity locally after the first commit attempt failed; global Git configuration was not required. The commit list includes only `srcs/.env.example` and `secrets/README.md` for the environment/secret paths. This supersedes the earlier missing-VM-Git status, while the editor workspace's unusable mounted `.git` remains untouched. Committed-content secret verification, remote setup, and later-documentation synchronization remain pending. See [evaluation evidence](EVALUATION.md).

## GitHub destination and SSH access — 2026-11-18

**Accepted:** the learner created GitHub repository `JTLSchillereff/Inception` and explicitly authorized pushing the existing VM repository there, using branch `main`. Their follow-up requests SSH authentication from the VM; use remote URL `git@github.com:JTLSchillereff/Inception.git`. GitHub registration uses the VM user's public SSH key, while the private key remains under the VM user's `~/.ssh/`, outside project source and application secrets. Key registration, authentication, remote configuration, branch rename, and the push are planned, not verified. This GitHub copy does not establish submission to a separate 42 evaluation repository. See [evaluation evidence](EVALUATION.md).

## GitHub push verified — 2026-11-18

**Verified from learner-provided output:** `git rev-parse HEAD` and `git ls-remote --heads origin main` both identify `682140d7bf1b31dfa6541bd60eebbcfee7ef1811`. This establishes that the VM committed tip is on the chosen GitHub remote's `main` branch and supersedes the earlier pending/failed-push status. The root commit remains recorded as `e9ce0ba`; no later commit message is inferred. The matching-hash output does not expose the actual authentication protocol/key, and no private key or token has been recorded. GitHub backup completion is distinct from final submission to any separate 42 evaluation repository. Later-note synchronization, Ubuntu/42 access, peer review, and final evaluation-repository checks remain pending.

## Editor checkout and shared Git workflow — 2026-11-24

**Accepted and verified in the editor environment:** use the existing `/home/jordanleal/42/Projects/Inception` directory as the local checkout of `git@github.com:JTLSchillereff/Inception.git`. No `.git` entry existed at setup time. Git metadata was initialized, remote history fetched, and local `main` attached to `origin/main` without checking out over existing files. This supersedes the initial missing/unusable editor Git limitation; no second editor copy was created.

**Evidence:** the SSH remote read identified `main` at `682140d7bf1b31dfa6541bd60eebbcfee7ef1811`. Initial status showed seven modified documentation files and matching application source. A subsequent local inspection found commit `ee1a489` (`first push from WSL`) and a clean working tree, with local `main` aligned to the local `origin/main` reference. That later commit was observed, not created by the assistant; no fresh VM check or remote read of that later tip was performed.

**Workflow:** edit/review, commit, and push here; check the VM working tree and run `git pull --ff-only` in `/home/jleal/Inception`. Keep secrets/configuration/runtime data local and ignored. Validate implementation changes inside the VM. The [developer guide](../DEV_DOC.md#synchronizing-the-editor-checkout-and-vm) contains the procedure. A subsequent VM pull and final evaluation-repository checks remain pending.

## Current decisions and remaining checks

Earlier dated entries preserve what was known at each stage; later validation supersedes their pending service status.

| Decision | Current state / remaining check |
| --- | --- |
| VM and access | Windows homepage/admin access passed; Ubuntu/42 networking and browser access remain pending. |
| Base images | All services use `debian:12-slim`; release evidence, VM pull/digest, and custom builds are recorded. Recheck the release requirement if implementation crosses another Debian stable release. |
| Named-volume backing | Accepted and verified: daemon data root `/home/jleal/data/docker`, two ordinary local named volumes with options `null`, and retained data across recreation. |
| Secrets | Local ignored files, service-scoped Compose grants, and custom secret-file readers are implemented and inspected. The VM current-credential scan passed across six reachable commits on 2026-11-24; the separate submission-history check remains pending. |
| TLS | Local self-signed certificate with matching DNS SAN; generation, hostname/key validation, and TLS restrictions passed. Confirm browser access at 42. |
| Readiness and recovery | Bounded bootstrap checks, foreground daemons/PID 1, `unless-stopped`, and automatic crash recovery passed for all services. |
| Make targets | Source and dry-run review passed. Routine build/config/stop/health targets have VM evidence; standalone start/restart/down/logs retain their stated validation limits. |

### Storage interpretation — resolved for this implementation

The subject requires named volumes, forbids service bind mounts for these stores, and requires data below `/home/jleal/data`. This implementation uses Docker's daemon data root beneath that directory and ordinary named volumes; it does not use local-driver `o: bind` options. Both backing paths/options and persistence were inspected in the VM. Preserve that daemon setting when moving the VM.

## Submission preparation — 2026-11-24

**Learner-reported:** the VM repository is up to date with the editor version. Current access is Windows at home. The learner intends to copy the reviewed source into a separate assigned submission repository and remove supplementary files there.

**Accepted workflow:** preserve the subject/assets and useful evidence in this learning checkout. Inspect required files, links, ignore rules, secrets, and history again in the exact submission copy. Record fresh VM/browser results and peer review only after they occur. New preparation commits require another ordinary push/pull checkpoint.

## Repeatable credential-history audit — 2026-11-24

**Accepted:** replace copy/pasted multiline audit commands with `srcs/tools/audit-git.sh`, invoked by `make audit-secrets`. Two question-card attempts were difficult to copy reliably. The helper reads local files as patterns, prints matching filenames only, distinguishes clean/match/error exits, and fails if required files or Git history are unavailable. It can read a separate secret directory when inspecting the final submission checkout. This changes tooling only; no running service or persisted data is modified.

## Entry template

```text
Date:
Decision:
Status: proposed / accepted / verified / superseded
Reason:
Alternatives and consequences:
Source or relevant subject section:
Validation evidence:
```
