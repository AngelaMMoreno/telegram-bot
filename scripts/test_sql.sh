#!/usr/bin/env bash
# Pruebas SQL de la migración de formatos sobre la réplica local del esquema vivo.
# Aplica la migración dos veces (idempotencia) y ejecuta db/tests/test_formatos.sql.
set -euo pipefail
cd "$(dirname "$0")/.."
MIG=db/migraciones/2026-12-23_formatos_tarjeta_hueco.sql
scripts/db_local.sh reset
for i in 1 2; do scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 < "$MIG" >/dev/null; done
podman cp db/tests aprx-pg:/db-tests >/dev/null
podman exec -w / aprx-pg sh -c 'mkdir -p db && rm -rf db/tests && cp -r /db-tests db/tests'
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 -f db/tests/test_formatos.sql
