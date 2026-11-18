*This project has been created as part of the 42 curriculum by jleal.*

# Inception

## Description

Inception is a system administration project that runs a WordPress website using three custom Docker images inside a virtual machine: NGINX for HTTPS, WordPress with PHP-FPM for the application, and MariaDB for its database. Docker Compose defines the services, network, secrets, and persistent storage.

**Status:** All three services are healthy in the learner's VM. Custom image builds, Compose startup, only NGINX port 443 published, verified HTTPS, browser homepage/admin access, NGINX/PHP-FPM configuration, and TLS restrictions passed. On 2026-11-18, stop/start and forced container recreation recovered all three services; account IDs/roles and salt/upload fingerprints matched, and the learner confirmed that the test post and image still loaded. Both named-volume locations and MariaDB automatic crash recovery were verified earlier. Runtime network/process/restart-policy/mount/secret inspection also passed. WordPress automatic crash recovery also passed with health, FastCGI/database, and HTTPS restored. NGINX automatic crash recovery also passed, completing crash-recovery checks for all three services. Post/login/image routing and private-file protection also passed. Quiet Compose validation and Make/documentation review also passed. Remaining work includes documentation transfer, local/remote Git setup and the secrets/history audit, Ubuntu/42 access, and peer review; see the [handoff](docs/PLAN.md#next-session). The VM uses Debian 12, Docker Engine 29.9.3, and Compose v5.7.0. The supplied [subject, version 5.4](inception.md), is the source of truth.

## Instructions

Start with the [implementation plan](docs/PLAN.md) and [requirements checklist](docs/REQUIREMENTS.md). Docker Engine, Compose, the Docker data root, and source transfer to `/home/jleal/Inception` are confirmed by learner-provided checks. The selected container base is `debian:12-slim`, with official release evidence checked on 2026-11-10. Pull it inside the VM before service builds; inspect actual named volumes once they exist. The required website domain is `jleal.42.fr` and the VM data path is `/home/jleal/data`.

Transfer updated source into the VM, prepare local configuration as described in [DEV_DOC.md](DEV_DOC.md), then run from `/home/jleal/Inception`:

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

`make secrets` and `make tls` require OpenSSL and preserve existing valid credentials. `sudo make` validates Compose, builds all three custom images, and waits for health. First startup creates `site_owner` (administrator) and `site_reader` (subscriber) using the example settings; their roles are confirmed by learner output. NGINX publishes only HTTPS port 443; VM startup and the HTTPS homepage check passed on 2026-11-13. Configure browser resolution and VM forwarding using [USER_DOC.md](USER_DOC.md); expected access is `https://jleal.42.fr/` with a locally generated self-signed certificate. The learner confirmed homepage access and administrator login in the Windows browser on 2026-11-13.

## Project description

Docker isolates each service while Compose describes how the services connect. Source files live in `srcs/requirements/{nginx,wordpress,mariadb}/`, each with its own Dockerfile, `conf/`, and `tools/`. NGINX is the only mandatory service reachable from outside the stack, through port 443. Website and database data persist in separate named volumes under `/home/jleal/data` on the VM.

| Comparison | Explanation and intended choice |
| --- | --- |
| Virtual machines vs Docker | A VM runs its own guest kernel; containers isolate processes while sharing their host kernel. This assignment requires Docker containers inside a VM. |
| Secrets vs environment variables | Environment variables carry configuration and may be visible through process or container inspection. Compose secrets grant services access to files containing confidential values. Use `.env` for nonconfidential configuration and local secret files for passwords. |
| Docker network vs host network | A Docker network provides service connectivity and isolation with explicitly published ports. Host networking shares the host's network namespace and is forbidden here. |
| Docker volumes vs bind mounts | Named volumes are Docker-managed storage objects; bind mounts attach host paths directly. Docker's data root is configured under `/home/jleal/data/docker` on the dedicated VM, allowing ordinary named volumes beneath the required host directory. Both volume paths and persistence through forced recreation have [supplied runtime evidence](docs/EVALUATION.md). |

Base-image selection, initialization, storage, and local certificate handling are recorded in the [decision log](docs/DECISIONS.md). The [evaluation log](docs/EVALUATION.md) distinguishes supplied VM results from source checks and pending validation.

## Repository guide

| Path | Purpose |
| --- | --- |
| `inception.md`, `inception_assets/` | Original requirements and diagrams; retain unchanged. |
| `AGENTS.md` | Instructions and constraints for coding assistants. |
| `USER_DOC.md`, `DEV_DOC.md` | Operator and developer procedures, with validation limits stated explicitly. |
| `docs/PLAN.md` | Ordered milestones and current next steps. |
| `docs/REQUIREMENTS.md` | Mandatory and bonus requirement coverage. |
| `docs/ARCHITECTURE.md` | Service connections and storage layout; dated runtime evidence is in `docs/EVALUATION.md`. |
| `docs/DECISIONS.md` | Decisions, unresolved questions, and rationale. |
| `docs/REFERENCES.md` | Official documentation and reading questions. |
| `docs/EVALUATION.md` | Planned verification and recorded results. |
| `docs/NOTES.md` | Learning notes and troubleshooting record. |
| `srcs/` | Application configuration and service build contexts. |
| `secrets/README.md` | Instructions for ignored local credentials. |

## Resources

Start with the official [Docker Compose documentation](https://docs.docker.com/compose/), [Docker build practices](https://docs.docker.com/build/building/best-practices/), [NGINX TLS module](https://nginx.org/en/docs/http/ngx_http_ssl_module.html), and [PHP-FPM manual](https://www.php.net/manual/en/install.fpm.php). The [reference index](docs/REFERENCES.md) adds MariaDB, WordPress, storage, secrets, and release sources with questions to guide reading.

### AI use

AI assisted with the subject, documentation, references, and VM/Docker setup. AI generated all three Dockerfiles, service configuration, startup/health code, password and TLS helpers, Compose source, and Makefile. Local shell/YAML/Make, template-rendering, and isolated credential-generator checks passed. The learner supplied all three image builds and healthy service states, certificate generation/validation, and HTTPS homepage success, alongside earlier account, storage, SQL/FastCGI, and database crash-recovery evidence. The learner also confirmed browser homepage access and administrator login. The learner supplied successful NGINX/PHP-FPM configuration checks and allowed/forbidden TLS protocol results. Full-stack persistence through forced recreation passed with retained accounts, salts, uploads, and browser post/image access; WordPress automatic crash recovery also passed; NGINX automatic crash recovery also passed, so all three services have recovery evidence. Private-file and routing checks also passed; documentation transfer and the submission Git/secrets audit remain pending. Review and understand generated material and seek peer review before evaluation.
