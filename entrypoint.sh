#!/usr/bin/env bash
set -euo pipefail

OPTIONS_FILE="/data/options.json"

# Domyślne wartości, gdyby user nie podał nic w options
PGUSER_DEFAULT="homeassistant"
PGDB_DEFAULT="homeassistant"
# Hasło musi być podane w options; jeśli nie – blokujemy start.

# Wczytaj z options.json (jeśli istnieje)
if [ -f "$OPTIONS_FILE" ]; then
  PGUSER="$(jq -r '.username // empty' "$OPTIONS_FILE")"
  PGPASS="$(jq -r '.password // empty' "$OPTIONS_FILE")"
  PGDB="$(jq -r '.database // empty' "$OPTIONS_FILE")"
  LISTEN="$(jq -r '.listen_addresses // empty' "$OPTIONS_FILE")"
  PORT_OPTION="$(jq -r '.port // empty' "$OPTIONS_FILE")"
  EXTRA_CONF="$(jq -r '.extra_conf // empty' "$OPTIONS_FILE")"
else
  PGUSER=""
  PGPASS=""
  PGDB=""
  LISTEN=""
  PORT_OPTION=""
  EXTRA_CONF=""
fi

# Ustaw domyślne
PGUSER="${PGUSER:-$PGUSER_DEFAULT}"
PGDB="${PGDB:-$PGDB_DEFAULT}"

# Walidacja hasła
if [ -z "${PGPASS:-}" ]; then
  echo "ERROR: Brak 'password' w options.json. Ustaw hasło w konfiguracji add-onu." >&2
  exit 1
fi

# Eksport zmiennych oczekiwanych przez oficjalny entrypoint Postgresa
export POSTGRES_USER="$PGUSER"
export POSTGRES_PASSWORD="$PGPASS"
export POSTGRES_DB="$PGDB"

# Przygotuj katalog danych
mkdir -p "$PGDATA"
chown -R postgres:postgres "$PGDATA"

# Zbuduj listę parametrów -c (tylko te ustawione)
PG_ARGS=()

# listen_addresses
if [ -n "$LISTEN" ] && [ "$LISTEN" != "null" ]; then
  PG_ARGS+=("-c" "listen_addresses=${LISTEN}")
fi

# port
if [ -n "$PORT_OPTION" ] && [ "$PORT_OPTION" != "null" ]; then
  PG_ARGS+=("-c" "port=${PORT_OPTION}")
fi

# dodatkowe pary klucz=wartość w extra_conf (array w JSON)
# przykład w config.yaml niżej
if [ -n "$EXTRA_CONF" ] && [ "$EXTRA_CONF" != "null" ]; then
  # oczekujemy listy stringów "klucz=wartość"
  mapfile -t EXTRA_ARRAY < <(jq -r '.extra_conf[]? // empty' "$OPTIONS_FILE")
  for kv in "${EXTRA_ARRAY[@]}"; do
    PG_ARGS+=("-c" "$kv")
  done
fi

# Uruchom oficjalny entrypoint z naszym CMD i parametrami
# docker-entrypoint.sh pochodzi z obrazu postgres i zrobi initdb na podstawie POSTGRES_*
exec /usr/local/bin/docker-entrypoint.sh "$@" "${PG_ARGS[@]}"
