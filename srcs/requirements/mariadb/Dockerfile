FROM debian:bookworm
RUN apt update && apt install -y mariadb-server
RUN mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld
COPY ./conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
CMD ["mariadbd"]