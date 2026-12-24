#!/bin/bash
set -e

if [ ! -f /etc/nginx/ssl/inception.crt ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -out /etc/nginx/ssl/inception.crt \
        -keyout /etc/nginx/ssl/inception.key \
        -subj "/C=TR/ST=Istanbul/L=Istanbul/O=42/OU=42Istanbul/CN=$DOMAIN_NAME"
fi

sed -i "s/DOMAIN_NAME/$DOMAIN_NAME/g" /etc/nginx/sites-available/default

exec nginx -g "daemon off;"
