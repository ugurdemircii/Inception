#!/bin/bash
mariadbd &
pid_no=$!
until mariadb-admin ping --silent; do
    sleep 1
done
mariadb << EOF
    CREATE DATABASE IF NOT EXISTS wordpress;
    CREATE USER IF NOT EXISTS 'wpuser'@'%' IDENTIFIED BY 'admin123';
    GRANT ALL PRIVILEGES ON wordpress.* TO 'wpuser'@'%';
    FLUSH PRIVILEGES;
    ALTER USER 'root'@'localhost' IDENTIFIED BY 'rootdeneme123';
EOF
mariadb-admin shutdown
wait $pid_no
exec mariadbd
