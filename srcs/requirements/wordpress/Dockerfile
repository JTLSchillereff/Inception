FROM debian:12-slim

ARG WORDPRESS_VERSION=7.1.4
ARG WP_CLI_VERSION=2.12.0
ENV WP_CLI_CACHE_DIR=/tmp/wp-cli-cache

RUN printf '#!/bin/sh\nexit 101\n' > /usr/sbin/policy-rc.d \
    && chmod 0755 /usr/sbin/policy-rc.d \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates curl util-linux libfcgi-bin \
        php8.2-fpm php8.2-cli php8.2-mysql php8.2-curl php8.2-gd \
        php8.2-mbstring php8.2-xml php8.2-zip php8.2-intl \
    && rm -rf /var/lib/apt/lists/* \
    && curl -fsSL "https://github.com/wp-cli/wp-cli/releases/download/v${WP_CLI_VERSION}/wp-cli-${WP_CLI_VERSION}.phar" \
        -o /usr/local/bin/wp \
    && chmod 0755 /usr/local/bin/wp \
    && test "$(wp --allow-root --version)" = "WP-CLI ${WP_CLI_VERSION}" \
    && wp --allow-root core download --version="${WORDPRESS_VERSION}" \
        --locale=en_US --path=/opt/wordpress \
    && rm -rf /tmp/wp-cli-cache \
    && install -d -o www-data -g www-data /var/www/html

COPY conf/php-fpm.conf /etc/php/8.2/fpm/php-fpm.conf
COPY conf/inception.ini /etc/php/8.2/fpm/conf.d/99-inception.ini
COPY conf/wp-config.php /usr/local/share/inception/wp-config.php
COPY tools/create-salts.php tools/db-ready.php tools/health.php /usr/local/share/inception/
COPY tools/entrypoint.sh /usr/local/bin/wordpress-entrypoint
COPY tools/healthcheck.sh /usr/local/bin/wordpress-healthcheck
COPY tools/wpctl.sh /usr/local/bin/wpctl
RUN chmod 0755 /usr/local/bin/wordpress-entrypoint /usr/local/bin/wordpress-healthcheck /usr/local/bin/wpctl \
    && php-fpm8.2 --test \
    && for file in /usr/local/share/inception/*.php; do php -l "$file"; done

WORKDIR /var/www/html
ENTRYPOINT ["/usr/local/bin/wordpress-entrypoint"]
CMD ["php-fpm8.2", "-F"]
