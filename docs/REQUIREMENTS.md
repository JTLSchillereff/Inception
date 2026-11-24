# Requirements checklist

Source: [Inception v5.4](../inception.md). Checkboxes describe completion, not merely awareness. The original subject takes precedence over this summary.

## Environment and build

- [x] The project runs and is demonstrated inside a VM (learner-provided healthy stack and HTTPS output).
- [x] Application configuration lives under `srcs/` (source inspection and successful VM build).
- [x] A root Makefile builds and launches the complete application through `srcs/docker-compose.yml` (supplied `sudo make` output on 2026-11-13).
- [x] Docker Compose builds custom Dockerfiles, one per service; each image is named for its service (all three builds supplied).
- [x] Every service has its own container (three healthy containers in supplied status output).
- [x] Bases use the penultimate stable Alpine or Debian release, with an explicit tag and recorded release check (`debian:12-slim`; release evidence checked 2026-11-10 and VM builds supplied).
- [x] No `latest` tags or prebuilt application images are used (custom source and supplied build output).

## Services and access

- [x] NGINX serves HTTPS and permits only TLS 1.2 and/or TLS 1.3 (supplied VM OpenSSL tests on 2026-11-13 negotiated 1.2/1.3 with verification OK and received server protocol-version alerts for 1.0/1.1).
- [x] WordPress runs with installed/configured PHP-FPM and no NGINX in its container (custom source plus supplied FastCGI/SQL VM check).
- [x] MariaDB runs separately with no NGINX in its container (custom source plus supplied SQL/health VM checks).
- [x] NGINX port 443 is the only published mandatory entrypoint (supplied VM status on 2026-11-13, IPv4 and IPv6).
- [x] `<login>.42.fr` resolves to the appropriate local/VM IP in the current Windows setup (system resolver output and browser homepage/admin access confirmed; Ubuntu/42 access still needs validation).
- [x] There are two WordPress users, one an administrator whose username contains no `admin` or `administrator`, regardless of case (`site_owner`/administrator and `site_reader`/subscriber in supplied VM output).

## Storage and network

- [x] A Docker named volume persists the database (named-volume inspection and retained crash probe supplied).
- [x] A second Docker named volume persists website files (named-volume inspection and matching upload/salt fingerprints across recreation supplied).
- [x] Both volumes store data beneath `/home/<login>/data` on the VM host; ordinary service bind mounts are not substituted (both inspected under `/home/jleal/data/docker/volumes`, driver `local`, options `null`).
- [x] An explicit Docker network connects services and appears in Compose (2026-11-18: `inception`, bridge driver, three attached containers).
- [x] Host networking, `--link`, and `links:` are absent (Compose source and all three supplied inspections: network `inception`, links `null`).
- [x] Data survives stopping, restarting, and recreating the containers (2026-11-18: healthy stop/start and forced recreation, matching account IDs/roles and salt/upload fingerprints, and learner-confirmed post/image access).

## Lifecycle and configuration

- [x] Containers restart after crashes (learner-provided MariaDB, WordPress, and NGINX automatic-recovery results; WordPress/NGINX restart counts increased from 0 to 1 with health and HTTPS restored on 2026-11-18).
- [x] Real services run in the foreground with appropriate PID 1/signal behavior (2026-11-18: `mariadbd`, `php-fpm8.2`, and `nginx` as PID 1; prompt full-stack stop timings).
- [x] Entrypoints do not use infinite loops or keepalive workarounds (`tail -f`, `sleep infinity`, shell as the main process); source uses bounded readiness checks and `exec`, and supplied PID 1 checks show the real daemons.
- [x] Environment variables and a local `.env` are used as required (VM copy and successful Compose launches supplied).
- [x] Passwords are absent from the reviewed Dockerfiles/tracked source; real environment/secret paths are excluded. Initial root-commit inspection passed on 2026-11-18; VM `make audit-secrets` now also reports PASS against current password/private-key file patterns across six reachable commits (2026-11-24). Audit later changes and the final submission separately.
- [x] Secret handling is documented in `secrets/README.md` and `DEV_DOC.md`; supplied inspection confirms scoped, read-only Compose secret-file mounts. The initial root-commit audit passed; the reusable VM current-credential scan also passed across six reachable commits on 2026-11-24. Later changes and the final remote submission remain separate checks.

## Required documentation

- [x] README starts with the exact required italic sentence and the correct learner login (`jleal`, explicitly confirmed; first line inspected on 2026-11-10).
- [x] README is in English and includes Description, Instructions, Resources, and accurate AI-use disclosure (source/documentation review, 2026-11-18).
- [x] Project description explains Docker, included sources, actual design choices, and all four required comparisons (source/documentation review, 2026-11-18).
- [x] Root `USER_DOC.md` explains services, start/stop, website/admin access, credential management, and health checks; supplied VM procedures and source-reviewed-only target limits are stated explicitly (2026-11-18).
- [x] Root `DEV_DOC.md` explains setup, configuration/secrets, Make/Compose commands, management, data paths, and persistence, with dated validation evidence and remaining limits (reviewed 2026-11-18).
- [ ] All commands and paths in submission documentation match the tested implementation.

Documentation content has been reviewed against source and supplied evidence. VM/editor synchronization is learner-reported on 2026-11-24. Standalone `start`, `restart`, `down`, and `logs` targets retain their documented source-review/dry-run limits. Final guide verification applies to the actual submission copy, including links if supplementary documents are removed; fresh VM checks passed on 2026-11-24; Ubuntu/42 access and peer review remain pending; home browser access is learner-confirmed again on 2026-11-24.

## Optional bonuses

Only assess after the mandatory part works perfectly. Each added service needs its own Dockerfile/container and, where needed, a dedicated volume. The subject permits additional ports for bonuses.

- [ ] Redis cache integrated with WordPress.
- [ ] FTP service pointing to website storage.
- [ ] Static website using a language other than PHP.
- [ ] Adminer.
- [ ] Another useful service with a defensible purpose.

## Submission and defense

- [ ] Required files are included in the actual evaluation submission Git repository (local root commit `e9ce0ba` contained the 53 expected files; supplied GitHub/VM hashes matched `682140d7bf1b31dfa6541bd60eebbcfee7ef1811` on 2026-11-18. VM/editor synchronization is learner-reported on 2026-11-24; the separate 42 evaluation-repository copy still needs verification).
- [ ] No secrets or runtime data appear in final submitted files/history (initial local root-commit file-path/current-secret-value audit passed; editor reachable-history path/pattern review is recorded on 2026-11-24; VM current-credential scan passed across six reachable commits on 2026-11-24; final submission checks remain pending).
- [ ] A peer has reviewed behavior and the learner can explain the implementation.
- [ ] The learner can perform a small live modification and explain its effect.
