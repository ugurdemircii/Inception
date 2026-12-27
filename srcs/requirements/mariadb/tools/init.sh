#!/bin/bash
set -e
DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

chown -R mysql:mysql /var/lib/mysql
if [ ! -d /var/lib/mysql/mysql ]; then
    mariadb-install-db --user=mysql --datadir=/var/lib/mysql
fi

if [ ! -d /var/lib/mysql/$MYSQL_DATABASE ]; then
    mariadbd --skip-networking &
    pid_no=$!
    until mariadb-admin -h localhost ping --silent; do
        sleep 1
    done
    mariadb -h localhost << EOF
    CREATE DATABASE IF NOT EXISTS $MYSQL_DATABASE;
    CREATE USER IF NOT EXISTS '$MYSQL_USER'@'%' IDENTIFIED BY '$DB_PASSWORD';
    GRANT ALL PRIVILEGES ON $MYSQL_DATABASE.* TO '$MYSQL_USER'@'%';
    ALTER USER 'root'@'localhost' IDENTIFIED BY '$DB_ROOT_PASSWORD';
    FLUSH PRIVILEGES;
EOF
    mariadb-admin -h localhost -u root -p"$DB_ROOT_PASSWORD" shutdown
    wait $pid_no
fi

exec mariadbd
