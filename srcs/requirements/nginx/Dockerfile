FROM debian:bookworm

RUN apt-get update \
 && apt-get install -y --no-install-recommends nginx openssl \
 && rm -rf /var/lib/apt/lists/* /etc/nginx/sites-enabled/default /var/www/html/* \
 && sed -i 's/ssl_protocols .*;/ssl_protocols TLSv1.2 TLSv1.3;/' /etc/nginx/nginx.conf \
 && mkdir -p /etc/nginx/ssl

COPY conf/site.conf.template /etc/nginx/site.conf.template
COPY --chmod=755 tools/entrypoint.sh /usr/local/bin/entrypoint.sh

EXPOSE 443
ENTRYPOINT ["entrypoint.sh"]
#CMD ["nginx", "-g", "daemon off;"]