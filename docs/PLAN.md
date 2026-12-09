# Implementation plan

## Current state

The mandatory stack has passing learner-provided VM evidence for custom builds, quiet Compose validation, NGINX/PHP-FPM configuration, TLS restrictions, HTTPS/browser/admin access, both WordPress users, named-volume locations, network/process/secret mounts, persistence through stop/start and forced recreation, automatic crash recovery for all three services, and tested routing/private-file protection. Post `https://jleal.42.fr/?p=6`, its original JPG, both account IDs/roles, and salt/upload fingerprints survived the tested lifecycle operations. Last supplied runtime state is all three services healthy.

Git is usable in both the VM and the editor checkout, with the shared GitHub history on `main`. On 2026-11-24, the learner reported that the VM repository is up to date with this version. Treat this as learner-reported synchronization; new preparation commits still need the usual push/pull checkpoint. Initial credential-value auditing passed for the root commit. A source/history audit of the editor checkout is recorded in [EVALUATION.md](EVALUATION.md). The learner supplied a passing VM current-credential scan across six reachable commits on 2026-11-24. The final evaluation copy requires its own checks.

The learner is currently on Windows at home and will copy reviewed source into a separate assigned submission repository, removing supplementary material there. Keep the learning/reference material in this workspace. Fresh VM configuration/health/users/HTTPS checks passed on 2026-11-24. The VM current-credential history audit also passed across six reachable commits. Remaining work is Ubuntu/42 access, peer review and defense rehearsal, and the required-file/link/secret/history audit of that final copy. The supplied subject is version 5.4.

## Milestones

- [x] Preserve the subject and its assets; add assistant instructions and a reference index.
- [x] Map requirements, proposed architecture, open decisions, and evaluation checks.
- [x] Prepare service directories, ignore rules, an environment example, and required documentation drafts.
- [x] Confirm learner login (`jleal`) and initial VM/SSH setup (learner-reported Debian 12 checks).
- [x] Verify Docker/Compose installation and daemon connectivity (learner-provided output: Engine 29.9.3, Compose v5.7.0, Docker active).
- [x] Configure the dedicated VM's Docker data root under `/home/jleal/data/docker` (learner-provided Docker root and active-service checks).
- [x] Transfer the source into `/home/jleal/Inception` and inspect the extracted files (learner-provided SCP completion and directory listing).
- [x] Establish a usable local Git repository in the VM (learner-provided root commit `e9ce0ba`, branch `master`, 53 files, 2026-11-18).
- [x] Audit initial local commit paths and scan for current password/private-key values (tree inspection plus learner-confirmed corrected scan exit 1).
- [x] Push the VM repository to GitHub `JTLSchillereff/Inception`; verify remote `main` and local HEAD both equal `682140d7bf1b31dfa6541bd60eebbcfee7ef1811` (learner-provided output, 2026-11-18). Later-note synchronization remains a separate checkpoint; the editor Git limitation was subsequently resolved on 2026-11-24.
- [x] Connect the existing editor directory to the same GitHub history in place; verify `main` tracks `origin/main` and preserve all local files (assistant checks, 2026-11-24).
- [x] Record learner-reported VM/editor synchronization (2026-11-24); preparation changes made afterward require a new push/pull checkpoint.
- [x] Run the reusable credential-history audit inside the VM: supplied `make audit-secrets` output reports PASS across six reachable commits (2026-11-24).
- [ ] Validate Ubuntu/42 VM networking after export/import; the current mandatory stack and Windows browser path work.
- [x] Select `debian:12-slim` and record official release/tag evidence checked on 2026-11-10. All three custom image builds passed in supplied VM output.
- [x] Pull the Debian base inside the VM and record the learner-provided digest.
- [x] Prepare MariaDB source, database-only Compose/Make orchestration, and secret generation; run local source and isolated secret-generator checks.
- [x] Build and start MariaDB in the VM; verify health, authenticated SQL, and the ordinary named-volume location (learner-provided output).
- [x] Verify automatic MariaDB crash recovery and retention of the probe row (learner-provided restart count 1, healthy state, probe result, and authenticated SQL).
- [x] Prepare WordPress/PHP-FPM source, website secret generation, named volume, dependency order, and FastCGI health check; pass local shell/YAML/Make and secret-generator upgrade checks.
- [x] Verify WordPress/PHP-FPM health, database access, initial users/roles, and ordinary website named-volume location from learner-provided VM output.
- [x] Prepare NGINX/HTTPS source, restricted domain rendering, scoped TLS files, port 443 publishing, read-only website sharing, and local certificate helpers; pass local shell/YAML/template/TLS-fixture checks.
- [x] Generate and validate the local TLS certificate/key pair in the VM (learner-provided successful bounded trace on 2026-11-13).
- [x] Build/start the complete stack and verify certificate-checked HTTPS homepage status 200 and only NGINX port 443 published (learner-provided output on 2026-11-13).
- [x] Verify Windows system resolution to `127.0.0.1` and HTTPS connectivity returning 200 through VM forwarding (learner-provided output on 2026-11-13; Windows curl used `-k`; browser access was confirmed separately).
- [x] Verify browser homepage access and administrator dashboard login (learner confirmation on 2026-11-13).
- [x] Verify NGINX/PHP-FPM configuration and TLS restrictions (supplied OpenSSL 3.0.22 output on 2026-11-13; TLS 1.2/1.3 verified, 1.0/1.1 rejected with server alert 70).
- [x] Stop/start all three existing containers and recover health, HTTPS, and website users/roles (supplied VM output on 2026-11-13 and 2026-11-18).
- [x] Recreate all three containers while preserving named volumes; retain account IDs/roles, salt/upload fingerprints, and browser post/image access (learner-provided comparison and browser confirmation on 2026-11-18).
- [x] Resolve named-volume storage under `/home/<login>/data` and record how compliance will be demonstrated (both ordinary named-volume paths/options verified in supplied VM output).
- [x] Finish MariaDB foreground/PID 1/signal inspection (supplied `mariadbd` PID 1 and prompt stop timings, 2026-11-18). SQL health, automatic crash recovery, and retained website SQL data also pass.
- [x] Finish WordPress automatic crash recovery (2026-11-18: restart count 0 to 1, healthy, FastCGI/database and HTTPS checks pass). PID 1 inspection and persistence across recreation also pass; a new browser post/image check after the crash has not been reported.
- [x] Verify NGINX automatic crash recovery (2026-11-18: restart count 0 to 1, all three services healthy, HTTPS 200).
- [x] Finish NGINX denied-private-file/routing checks (2026-11-18: post/login/JPG 200, private files/uploaded-PHP path 403, missing PHP 404). Configuration, TLS, recreation, and crash recovery also pass.
- [x] Complete runtime inspection of Compose networking, mounts, service-scoped secrets, restart policies, and foreground processes (learner-supplied inspection, 2026-11-18). Automatic crash recovery now has passing evidence for all three services.
- [x] Review remaining root Makefile targets against documented behavior with successful `make -n` expansion (2026-11-18). Routine build/start, stop, config, health, and account commands have VM evidence; standalone start/restart/down/logs remain source-reviewed/dry-run only.
- [x] Complete mandatory service runtime checks inside the VM, including TLS, users, network/mounts/PID 1, persistence, automatic crash recovery, and tested routing/private-file protection. Make/documentation source review has passed; the final submission copy and final checks remain separate and pending.
- [x] Review README/operator/developer instructions against source, supplied VM evidence, and the confirmed login; distinguish executed procedures from source-reviewed/dry-run targets (2026-11-18). VM synchronization is now learner-reported; inclusion in the final submission copy remains pending.
- [ ] Review requirements with a peer and rehearse the defense.
- [x] Draft a compact [evaluation cheat sheet](CHEATSHEET.md) from source and recorded evidence (2026-12-09); rehearsal and peer review remain pending.
- [ ] Consider bonuses only after the mandatory stack passes all checks.

## Working method

Complete small, explainable increments. Update the [decision log](DECISIONS.md) when choosing an approach, and record completed verification in [evaluation evidence](EVALUATION.md). Do not mark runtime requirements complete based only on reading source files.

Useful study order: images and containers → PID 1 and foreground processes → Compose networking and readiness → MariaDB initialization → PHP-FPM and FastCGI → WordPress bootstrap → TLS → volumes and persistence → recovery and defense.

## Next session

Submission preparation is in progress. The mandatory runtime checks already have passing evidence; do not repeat crash/recreation tests unless a change or failure justifies them. The learner reports the VM checkout is synchronized and is currently using Windows at home.

| Checkpoint | State / next action |
| --- | --- |
| Fresh VM health | Passed 2026-11-24 from supplied VM output at `91afc5f`: clean Git status, quiet Compose validation, all services healthy, only NGINX 443 published, authenticated SQL/FastCGI, both required roles, and certificate-verified HTTPS 200. |
| Home browser | Learner-confirmed again on 2026-11-24: homepage, administrator login, and existing test post/image work. Certificate exception/trust method was not specified. |
| Editor audit | Required source files, reachable history, and subject/assets preservation inspected on 2026-11-24; see [evidence](EVALUATION.md). VM `make audit-secrets` also passed across six reachable commits; the separate final submission still needs its own audit. |
| Ubuntu/42 access | Pending until the VM is available there: verify reachable guest IP, domain resolution, HTTPS, and browser/admin access. |
| Peer review and defense | Pending: explain the request path, images/containers, PID 1, networking, secrets/bootstrap, named-volume backing, and a small live change. |
| Submission repository | Separate from GitHub. The learner plans to copy source and remove supplementary files; audit the exact final tree/history and repair any links to removed documents. |
| Preparation changes | Review/commit/push editor changes, check the VM working tree, then `git pull --ff-only`. Documentation/comment-only changes need no rebuild. |

Keep VM-local `srcs/.env`, ignored `secrets/` files, and both existing volumes. Do not copy credentials/runtime data into the submission repository. Required files include the root `README.md`, `USER_DOC.md`, `DEV_DOC.md`, `Makefile`, and all application source under `srcs/`; retain sanitized examples, ignore rules, and `secrets/README.md`. The original subject and `inception_assets/` remain preserved in this learning repository.

The existing VM access command from WSL is `ssh.exe -p 2222 jleal@127.0.0.1`; previous assistant tools could not use Windows SSH because of a WSL interop error. Use the learner's working VM terminal for current checks. Expected browser URL is `https://jleal.42.fr/`; website accounts are `site_owner` (administrator) and `site_reader` (subscriber).

Persistence baseline/result files were `/tmp/inception-before-recreate.txt` and `/tmp/inception-after-recreate.txt`; their sorted comparison passed. They may disappear after reboot; durable evidence is in [EVALUATION.md](EVALUATION.md). No bonuses are implemented.
