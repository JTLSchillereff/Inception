# Proposed architecture

All three service sources and Compose orchestration now exist. Supplied VM output confirms MariaDB and WordPress health, SQL/FastCGI, website users, both volume paths, and database crash recovery. NGINX/HTTPS and complete-stack validation remain pending. See the [original diagram](../inception_assets/infrastructure.png) and [subject](../inception.md).

```mermaid
flowchart LR
    Browser["Browser: https://jleal.42.fr"] -->|"TLS: host port 443"| N[NGINX]
    subgraph VM["Required virtual machine"]
        subgraph Network["Explicit Docker network"]
            N -->|FastCGI| W[WordPress + PHP-FPM]
            W -->|SQL| M[MariaDB]
        end
        Web[(Website named volume)]
        DB[(Database named volume)]
        Web -->|Read-only| N
        W -->|Read / write| Web
        M -->|Read / write| DB
    end
```

The browser machine resolves the login domain to the VM's reachable IP. NGINX terminates TLS, serves static files, and forwards PHP execution to PHP-FPM over the internal Docker network. WordPress connects to MariaDB using its service name and a dedicated database account. PHP-FPM and MariaDB do not publish host ports.

| Service | Planned build context | Responsibility | Persistent data |
| --- | --- | --- | --- |
| `nginx` | `srcs/requirements/nginx` | HTTPS and FastCGI forwarding | Website volume, read-only |
| `wordpress` | `srcs/requirements/wordpress` | PHP-FPM, website bootstrap and execution | Website volume, read/write |
| `mariadb` | `srcs/requirements/mariadb` | Database initialization and SQL service | Database volume, read/write |

MariaDB uses internal port 3306 and `inception_mariadb_data` at `/var/lib/mysql`. WordPress/PHP-FPM uses internal port 9000 and `inception_wordpress_data` at `/var/www/html`. All three services join bridge network `inception`. Only NGINX publishes host port 443; it mounts website storage read-only and forwards PHP over FastCGI. Dependency health checks order MariaDB, WordPress, then NGINX. Docker DNS is re-resolved for backend changes. NGINX runtime behavior remains unverified.

## Initialization and readiness

MariaDB initialization must distinguish empty from existing data. WordPress must wait for usable database access with a finite failure path, install only when needed, and preserve user changes. NGINX must serve the same website files that PHP-FPM executes. Dependency order alone is insufficient evidence of service readiness; see the [Compose startup documentation](https://docs.docker.com/compose/how-tos/startup-order/).

After initialization, entrypoints hand over to the foreground service with `exec` so Docker can manage process termination and restart behavior. Choose actual commands for the selected distribution and validate them inside the VM.

## Persistence and secrets

Both named volumes must store data beneath `/home/jleal/data`, using the explicitly confirmed 42 login. The learner supplied checks confirming the active Docker data root `/home/jleal/data/docker`. Compose will use ordinary named volumes under that root. Actual volume mountpoints and persistence remain unverified; do not treat the diagram as proof of storage compliance.

Nonconfidential values belong in local `srcs/.env`. Services receive only their required confidential files through Compose secrets. Passwords and private keys stay outside image layers and tracked source. `make tls` generates the ignored certificate/key pair on the VM and grants it only to NGINX. Certificate generation, rendering, and preservation were checked in an isolated editor fixture; actual VM HTTPS remains pending.
