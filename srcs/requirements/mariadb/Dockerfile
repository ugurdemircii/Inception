FROM debian:bookworm
RUN apt update && apt install -y mariadb-server
RUN mkdir -p /run/mysqld && chown mysql:mysql /run/mysqld
COPY ./conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY tools/init.sh /usr/local/bin/init.sh
RUN chmod +x /usr/local/bin/init.sh
EXPOSE 3306
CMD ["/usr/local/bin/init.sh"]
