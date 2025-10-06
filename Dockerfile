# ha-addons/postgresql18/Dockerfile
FROM postgres:18-trixie

# Narzędzia do parsowania JSON i porządek
RUN apt-get update \
    && apt-get install -y --no-install-recommends jq gosu ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Domyślny katalog danych add-onu (persistuje w HA pod /data)
ENV PGDATA=/data/pgdata

# Skrypt startowy HA -> wywoła official docker-entrypoint.sh
COPY entrypoint.sh /usr/local/bin/ha-entrypoint.sh
RUN chmod +x /usr/local/bin/ha-entrypoint.sh

# port
EXPOSE 5432

# Najpierw oficjalny entrypoint jest domyślny w obrazie bazowym,
# my go owijamy naszym skryptem
ENTRYPOINT ["ha-entrypoint.sh"]
CMD ["postgres"]
