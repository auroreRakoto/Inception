#!/bin/sh
set -eu

if [ ! -f /etc/nginx/ssl/inception.crt ]; then
    openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
        -keyout /etc/nginx/ssl/inception.key \
        -out /etc/nginx/ssl/inception.crt \
        -subj "/CN=$DOMAIN_NAME" \
        -addext "subjectAltName=DNS:$DOMAIN_NAME"
fi

sed "s/__DOMAIN__/$DOMAIN_NAME/g" /etc/nginx/site.conf.template \
    > /etc/nginx/conf.d/site.conf

if [ $# -eq 0 ]; then
    exec nginx -g "daemon off;"
else
    exec "$@"
fi