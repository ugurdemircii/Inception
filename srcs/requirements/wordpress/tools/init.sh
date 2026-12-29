#!/bin/bash
set -e
DB_PASSWORD=$(cat /run/secrets/db_password)
source /run/secrets/credentials

until mariadb-admin ping -h "$MYSQL_HOST" -P "$MYSQL_PORT" -u "$MYSQL_USER" -p"$DB_PASSWORD" --silent; do
    sleep 1
done

WP_URL="https://$DOMAIN_NAME"
if [ -n "$NGINX_PORT" ] && [ "$NGINX_PORT" != "443" ]; then
    WP_URL="https://$DOMAIN_NAME:$NGINX_PORT"
fi

if [ ! -f /var/www/html/wp-config.php ]; then
    wp core download --allow-root
    wp config create --dbname="$MYSQL_DATABASE" --dbuser="$MYSQL_USER" --dbpass="$DB_PASSWORD" --dbhost="$MYSQL_HOST:$MYSQL_PORT" --allow-root
    wp core install --url="$WP_URL" --title="$WP_TITLE" --admin_user="$WP_ADMIN_USER" --admin_password="$WP_ADMIN_PASSWORD" --admin_email="$WP_ADMIN_EMAIL" --skip-email --allow-root
    wp user create "$WP_USER" "$WP_USER_EMAIL" --role="$WP_USER_ROLE" --user_pass="$WP_USER_PASSWORD" --allow-root
fi

wp config set DB_HOST "$MYSQL_HOST:$MYSQL_PORT" --allow-root
wp option update siteurl "$WP_URL" --allow-root
wp option update home "$WP_URL" --allow-root
chown -R www-data:www-data /var/www/html
exec php-fpm8.2 -F