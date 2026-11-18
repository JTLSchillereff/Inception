FROM debian:12-slim

RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d \
    && chmod 0755 /usr/sbin/policy-rc.d \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        nginx curl ca-certificates gettext-base \
    && rm -rf /var/lib/apt/lists/* /var/www/html/* \
    && rm -f /etc/nginx/sites-enabled/default \
    && install -d /etc/nginx/templates

COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY conf/inception.conf.template /etc/nginx/templates/inception.conf.template
COPY tools/entrypoint.sh /usr/local/bin/nginx-entrypoint
COPY tools/healthcheck.sh /usr/local/bin/nginx-healthcheck
RUN chmod 0755 /usr/local/bin/nginx-entrypoint /usr/local/bin/nginx-healthcheck

ENTRYPOINT ["/usr/local/bin/nginx-entrypoint"]
CMD ["nginx", "-g", "daemon off;"]
