#!/usr/bin/env bash
# Réplica local del esquema vivo (sin datos) para ensayar migraciones.
# Uso: scripts/db_local.sh reset | psql [args…]
# Necesita podman y db/vivo/replica.sql (scripts/vivo_csv_a_sql.py … --replica db/vivo/replica.sql).
set -euo pipefail
cd "$(dirname "$0")/.."
NOMBRE=aprx-pg
IMAGEN=docker.io/pgvector/pgvector:pg16
case "${1:-}" in
  reset)
    podman rm -f "$NOMBRE" >/dev/null 2>&1 || true
    podman run -d --name "$NOMBRE" -e POSTGRES_HOST_AUTH_METHOD=trust --network none "$IMAGEN" >/dev/null
    until podman exec "$NOMBRE" pg_isready -q -U postgres; do sleep 1; done
    sleep 1
    podman exec -i "$NOMBRE" psql -q -U postgres -v ON_ERROR_STOP=1 < db/vivo/replica.sql
    ;;
  psql)
    shift
    podman exec -i "$NOMBRE" psql -U postgres "$@"
    ;;
  *) echo "uso: $0 reset | psql [args]" >&2; exit 2 ;;
esac
