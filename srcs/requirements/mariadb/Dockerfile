FROM debian:12-slim

# Prevent package installation from starting a service during the image build.
RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d \
    && chmod 0755 /usr/sbin/policy-rc.d \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        mariadb-server mariadb-client \
    && rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

COPY conf/inception.cnf /etc/mysql/mariadb.conf.d/99-inception.cnf
COPY tools/common.sh /usr/local/lib/inception-db.sh
COPY tools/entrypoint.sh /usr/local/bin/db-entrypoint
COPY tools/healthcheck.sh /usr/local/bin/db-healthcheck
RUN chmod 0755 /usr/local/bin/db-entrypoint /usr/local/bin/db-healthcheck \
    && mariadbd --verbose --help > /dev/null

ENTRYPOINT ["/usr/local/bin/db-entrypoint"]
CMD ["mariadbd"]
