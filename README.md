# PostgreSQL 18 addon (docker-library)

Minimalny addon HA oparty na obrazie postgres:18-trixie. Dane w `/data/pgdata`.

## Konfiguracja (options)
- username: nazwa użytkownika (domyślnie `homeassistant`)
- password: hasło (wymagane)
- database: nazwa bazy (domyślnie `homeassistant`)
- listen_addresses: np. `*` albo `localhost`
- port: numer portu (domyślnie 5432)
- extra_conf: lista kluczy w formacie `param=wartość`, przekazywana do `postgres -c`

## Uwagi
- Pierwszy start wykona `initdb` na podstawie POSTGRES_*.
- Dane są w `/data/pgdata` (persistencja add-onu).
