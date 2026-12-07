FROM debian:bookworm

RUN apt-get update \
 && apt-get install -y --no-install-recommends mariadb-server mariadb-client \
 && rm -rf /var/lib/apt/lists/* /var/lib/mysql/*

RUN mkdir -p /run/mysqld
RUN chown -R 1000:1000 /run/mysqld /var/lib/mysql

COPY conf/99-inception.cnf /etc/mysql/mariadb.conf.d/99-inception.cnf
COPY --chmod=755 tools/init-db.sh /usr/local/bin/init-db.sh

EXPOSE 3306
ENTRYPOINT ["init-db.sh"]
#CMD ["mariadbd", "--user=1000"]
