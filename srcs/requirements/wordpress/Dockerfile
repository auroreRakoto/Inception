FROM debian:bookworm

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      php8.2-fpm php8.2-cli php8.2-mysql php8.2-curl php8.2-gd \
      php8.2-intl php8.2-mbstring php8.2-xml php8.2-zip \
      mariadb-client ca-certificates curl \
 && curl -fsSL -o /usr/local/bin/wp \
      https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
 && chmod +x /usr/local/bin/wp \
 && mkdir -p /run/php /var/www/html \
 && rm -rf /var/lib/apt/lists/*

RUN touch /var/log/php8.2-fpm.log
RUN chown 1000:1000 /var/log/php8.2-fpm.log 

RUN chown -R 1000:1000 /var/www/html /run/php

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY --chmod=755 tools/entrypoint.sh /usr/local/bin/entrypoint.sh

WORKDIR /var/www/html
EXPOSE 9000
ENTRYPOINT ["entrypoint.sh"]
#CMD ["php-fpm8.2", "-F"]
