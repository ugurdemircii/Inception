#!/bin/bash

until mariadb-admin ping -h mariadb-lab --silent; do
    sleep 1
done

if [ ! -f /var/www/html/wp-config.php ]; then
    wp core download --allow-root
    wp config create --dbname=wordpress --dbuser=wpuser --dbpass=admin123 --dbhost=mariadb-lab --allow-root
    wp core install --url=https://login.42.fr --title="Inception" --admin_user=KULLANICI --admin_password=PAROLA --admin_email=ornek@ornek.com --skip-email --allow-root
    wp user create KULLANICI2 ornek2@ornek.com --role=author --user_pass=PAROLA2 --allow-root
fi

exec php-fpm8.2 -F