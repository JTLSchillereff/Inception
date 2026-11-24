# Implementation plan

## Current state

The mandatory stack has passing learner-provided VM evidence for custom builds, quiet Compose validation, NGINX/PHP-FPM configuration, TLS restrictions, HTTPS/browser/admin access, both WordPress users, named-volume locations, network/process/secret mounts, persistence through stop/start and forced recreation, automatic crash recovery for all three services, and tested routing/private-file protection. Post `https://jleal.42.fr/?p=6`, its original JPG, both account IDs/roles, and salt/upload fingerprints survived the tested lifecycle operations. Last supplied runtime state is all three services healthy.

Git is now usable in both the VM and the existing editor directory. On 2026-11-24, the editor checkout was attached in place to `git@github.com:JTLSchillereff/Inception.git`, with `main` tracking `origin/main`; existing files were preserved. Use the [Git synchronization workflow](../DEV_DOC.md#synchronizing-the-editor-checkout-and-vm) for subsequent changes. A VM pull of later editor commits remains unverified. Initial root commit `e9ce0ba` contained 53 project files; tree inspection and the corrected scan against current passwords/private key passed for that initial commit. The learner created GitHub repository `JTLSchillereff/Inception`; supplied local/remote hashes verified on 2026-11-18 that remote `main` matched the VM committed tip `682140d7bf1b31dfa6541bd60eebbcfee7ef1811`. Make target expansions and required guides were source-reviewed, with unexecuted standalone targets identified explicitly. Remaining work: synchronize later editor notes at the next documentation checkpoint, validate Ubuntu/42 access, complete peer review/defense rehearsal, and perform the final required-file/secret/history audit in the actual evaluation repository after later changes. The supplied subject is version 5.4.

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
- [x] Complete mandatory service runtime checks inside the VM, including TLS, users, network/mounts/PID 1, persistence, automatic crash recovery, and tested routing/private-file protection. Make/documentation source review has passed; documentation transfer and final submission checks remain separate and pending.
- [x] Review README/operator/developer instructions against source, supplied VM evidence, and the confirmed login; distinguish executed procedures from source-reviewed/dry-run targets (2026-11-18). Transfer to the VM and final submission copy remain pending.
- [ ] Review requirements with a peer and rehearse the defense.
- [ ] Consider bonuses only after the mandatory stack passes all checks.

## Working method

Complete small, explainable increments. Update the [decision log](DECISIONS.md) when choosing an approach, and record completed verification in [evaluation evidence](EVALUATION.md). Do not mark runtime requirements complete based only on reading source files.

Useful study order: images and containers → PID 1 and foreground processes → Compose networking and readiness → MariaDB initialization → PHP-FPM and FastCGI → WordPress bootstrap → TLS → volumes and persistence → recovery and defense.

## Next session

Mandatory runtime validation and the initial local Git audit passed. The last supplied VM/GitHub match on 2026-11-18 was `682140d7bf1b31dfa6541bd60eebbcfee7ef1811`. Continue with Ubuntu/42 access and peer review/defense preparation. Incorporate subsequent editor-only notes at the next deliberate documentation checkpoint, then check the final evaluation repository after later changes.

| Item | Last confirmed state |
| --- | --- |
| VM access from WSL | `ssh.exe -p 2222 jleal@127.0.0.1`; authentication method not established for assistant tools. |
| Guest and project | Debian 12; `/home/jleal/Inception`; learner login `jleal`. |
| Runtime | Docker Engine 29.9.3, Compose v5.7.0; all three containers healthy at the final supplied check. |
| Browser | `https://jleal.42.fr/` and `/wp-admin/` load on Windows; administrator `site_owner`, subscriber `site_reader`. |
| Windows route | System resolver returns `127.0.0.1`; Windows HTTPS through VM forwarding returns 200. Exact rule edits and browser certificate exception/trust action were not supplied. |
| Storage | Docker data root `/home/jleal/data/docker`; both ordinary named-volume mountpoints verified beneath it. No volumes were removed. |
| Credentials | Existing VM-local files under `secrets/` and `srcs/.env`; retain them and do not copy confidential contents into evidence. |
| Source synchronization | Editor directory is now the GitHub checkout, with `main` tracking `origin/main` (2026-11-24). Review, commit, and push here; pull with `git pull --ff-only` in the existing VM checkout. Later VM synchronization has not been verified. |
| Assistant access limit | Windows `ssh.exe` fails in the assistant tool environment with a WSL interop socket error; use the learner's working interactive VM session. |
| Submission | GitHub `JTLSchillereff/Inception` remote `main` and VM HEAD both verified at `682140d7bf1b31dfa6541bd60eebbcfee7ef1811`. Initial root-commit secret-path/current-value scan passed; one local JPG was untracked. Actual 42 evaluation-repository checks, peer review, and Ubuntu/42 access remain pending. |

1. If starting a new session, run `cd /home/jleal/Inception`, `sudo make status`, and `make https-check` to establish current health.
2. Runtime inspection passed: all three services use the `inception` bridge network, no links, real daemon PID 1 processes, `unless-stopped` restart policies, named data volumes, and scoped read-only secret-file mounts. Do not repeat unless configuration changes or a concern arises.
3. All three services have supplied passing automatic crash-recovery evidence. Certificate-verified curl post/image requests after the crash checks return 200; browser post/image access was last confirmed after recreation.
4. Private-file/routing checks, quiet VM Compose validation, Make dry runs, and documentation review passed. The documentation archive transfer was reported done; root commit `e9ce0ba` includes documentation. Synchronize later documentation through reviewed editor commits/pushes and a VM `git pull --ff-only`, preserving ignored `.env`, secrets, and runtime data.
5. The earlier VM push and the new editor checkout setup are verified; a subsequent VM pull remains pending. Next validate Ubuntu/42 VM/domain/browser access and rehearse the defense with a peer. Before final evaluation, synchronize any later documentation checkpoint and check required files/secret/history coverage in the actual evaluation repository after changes. The editor now has usable Git metadata; preserve this checkout and use the shared GitHub history. Finish the mandatory part before bonuses.

The VM baseline/result files are `/tmp/inception-before-recreate.txt` and `/tmp/inception-after-recreate.txt`; their sorted comparison passed. These temporary files may be lost on VM reboot. The durable evidence is recorded in [EVALUATION.md](EVALUATION.md).

Detailed supplied results and the persistence reproduction procedure are in [EVALUATION.md](EVALUATION.md). No bonuses are implemented. The last observed stack was running; no shutdown was requested or performed by the assistant.
