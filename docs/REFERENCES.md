# Reference index

The local [Inception v5.4 subject](../inception.md) defines assignment requirements. Upstream documentation explains mechanisms; its examples may use prebuilt images, `latest`, bind mounts, or ports that this assignment forbids. Adapt examples to the subject rather than copying them unchanged.

Collected on 2026-11-09 from official documentation. Recheck release tables and version-specific syntax before implementation. These are reading pointers and original study notes, not offline copies of upstream manuals.

## Containers, builds, and Compose

| Reference | Read to answer |
| --- | --- |
| [Docker Compose overview](https://docs.docker.com/compose/) | How do services, networks, volumes, and lifecycle commands fit together? |
| [Dockerfile build practices](https://docs.docker.com/build/building/best-practices/) | Why pin a base tag, keep build contexts small, and use appropriate entrypoints? |
| [Running containers](https://docs.docker.com/engine/containers/run/) | What process runs in a container, and how do foreground execution and image tags work? |
| [Compose startup order](https://docs.docker.com/compose/how-tos/startup-order/) | Why does dependency order not guarantee a database is ready? |
| [Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/) | How are secret files granted to individual services and mounted under `/run/secrets/`? |
| [Docker volumes](https://docs.docker.com/engine/storage/volumes/) | How are named volumes created, inspected, persisted, backed up, and removed? |

Study notes: a container isolates processes on its host; it does not supply a separate guest kernel. Compose manages the application configuration and lifecycle. Startup order and readiness are distinct. Secrets require explicit service access, and custom application code must consume the secret files; naming a variable with `_FILE` does not implement file reading. Volume lifetime is separate from container lifetime. Named-volume location and driver options must be inspected for this project's special storage requirement.

## Service documentation

| Reference | Read to answer |
| --- | --- |
| [NGINX TLS module](https://nginx.org/en/docs/http/ngx_http_ssl_module.html) | How are certificates, keys, and allowed TLS protocols configured? |
| [PHP-FPM manual](https://www.php.net/manual/en/install.fpm.php) | What is FPM's role in PHP request execution and process management? |
| [MariaDB initialization](https://mariadb.com/docs/server/clients-and-utilities/deployment-tools/mariadb-install-db) | How are system tables initialized, and which operating-system user owns the data? |
| [MariaDB server executable](https://mariadb.com/docs/server/server-management/starting-and-stopping-mariadb/mariadbd) | Which process actually runs the database service? |
| [WP-CLI command reference](https://developer.wordpress.org/cli/commands/) | How can installation state and website users be managed reproducibly? |
| [WP-CLI core installation](https://developer.wordpress.org/cli/commands/core/install/) | Which parameters initialize the site and its administrator? |

## Release selection

- [Debian releases](https://www.debian.org/releases/)
- [Alpine release branches](https://www.alpinelinux.org/releases/)

Record the selected penultimate stable release, exact image tag, verification date, and source in [DECISIONS.md](DECISIONS.md). No base image is selected yet. Avoid making a moving tag such as `stable` the project's version pin.

## Adding references

Keep a link, the question it answers, any relevant version/date, and a short explanation in your own words. Store original project diagrams and useful project-specific notes locally. Prefer linking third-party manuals instead of duplicating them. Record important ambiguities in the decision log so they can be resolved against the subject.
