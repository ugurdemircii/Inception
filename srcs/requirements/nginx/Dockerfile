FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    nginx \
    openssl \

RUN mkdir -p /etc/nginx/ssl

COPY conf/nginx.conf /etc/nginx/sites-available/default
COPY tools/init.sh /usr/local/bin/init.sh
RUN chmod +x /usr/local/bin/init.sh

EXPOSE 443

CMD ["/usr/local/bin/init.sh"]
