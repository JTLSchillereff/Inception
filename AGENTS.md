# Working on Inception

## Start here

Read `README.md`, `inception.md`, `docs/PLAN.md`, and `docs/DECISIONS.md` before making project changes. Use `docs/REQUIREMENTS.md` to check coverage. The supplied subject is version 5.4 and is the authority for project requirements; preserve it and `inception_assets/` as reference material.

This repository is a learning workspace as well as the eventual submission. Keep useful explanations, reference links, decisions, and reproducible validation evidence here. Prefer updating the existing documents over creating overlapping notes. Clearly distinguish planned work, implementation, and verified behavior.

## Project constraints

- Implement and validate the stack inside a virtual machine. Do not assume the current editor environment is that VM.
- Put application configuration in `srcs/`; the required root `Makefile` must orchestrate `srcs/docker-compose.yml`.
- Build one image per service, named for that service, from custom Dockerfiles. Use only an explicitly versioned Alpine or Debian base from the penultimate stable release. Verify release information at implementation time and record the choice and date in `docs/DECISIONS.md`. Never use `latest` or prebuilt application images.
- Mandatory services: NGINX, WordPress with PHP-FPM, and MariaDB, each in its own container. Publish only NGINX port 443, allowing TLS 1.2 and/or 1.3 only.
- Define an explicit Docker network. Do not use host networking, `links`, or `--link`.
- Use two Docker named volumes for database and website data, stored under `/home/<login>/data`. Do not silently substitute service bind mounts. Resolve the host-storage configuration explicitly; see `docs/DECISIONS.md`.
- Use a crash restart policy and run the real service in the foreground. Entrypoints should hand over with `exec`. Do not use infinite loops or keepalive commands such as `tail -f`, `sleep infinity`, or a shell as the container's main process. Use bounded readiness checks if needed.
- Create two WordPress users, including an administrator whose name contains no `admin` or `administrator` in any case. These are WordPress accounts, separate from MariaDB accounts.
- The learner login is not confirmed. Do not infer it from the host username. Use it consistently for `<login>.42.fr` and the host data path once confirmed.
- Finish and validate the mandatory part before implementing bonuses.

## Configuration and secrets

Track only nonconfidential examples. Keep real `srcs/.env`, passwords, private keys, database exports, and runtime data out of version control and build contexts. Use local ignored files in `secrets/` and Compose secrets for confidential values. Do not print secrets, embed them in Dockerfiles, or write them into notes or validation evidence. Custom images must implement secret-file reading themselves; official-image `_FILE` behavior is not automatic.

## Workflow and learning

Make focused changes with short explanations of what each service does and why its configuration is needed. Help the learner understand and defend the result. Use official upstream documentation first; `docs/REFERENCES.md` provides starting points. Recheck facts that change, particularly releases, package names, and configuration syntax.

Keep `README.md`, `USER_DOC.md`, and `DEV_DOC.md` in English and synchronized with working commands. Keep the README's required italic first line. Record meaningful design choices in `docs/DECISIONS.md`, progress in `docs/PLAN.md`, and actual evaluation evidence in `docs/EVALUATION.md`. Mark checklist items complete only after the corresponding check succeeds. Document AI assistance accurately.

Validate in proportion to the change. For implementation changes, use Compose configuration validation, image builds, service configuration checks, and the relevant runtime checks from `docs/EVALUATION.md`. If Docker or a VM is unavailable, state that limitation; do not claim runtime validation. Do not add tests that merely restate configuration. Never remove persisted data or run broad Docker cleanup as a routine verification step.

## Current workspace limits

As of 2026-11-24, this directory is a working Git checkout of `git@github.com:JTLSchillereff/Inception.git`, with `main` tracking `origin/main`. Existing files were preserved when attaching the remote history; no second editor checkout was created. The initial unusable/missing Git metadata limitation is superseded. Edit and review here, commit and push intended changes, then use `git pull --ff-only` in `/home/jleal/Inception` on the VM after checking its working tree. Keep real configuration, secrets, and runtime data local and ignored. Git synchronization does not establish VM runtime validation; run stack checks inside the VM. Docker was unavailable in the initial editor environment; recheck availability when needed.
