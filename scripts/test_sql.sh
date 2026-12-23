#!/usr/bin/env bash
# Pruebas SQL de las migraciones de formatos e índice de enunciado sobre la réplica local del esquema vivo.
# Aplica la migración dos veces (idempotencia), ejecuta db/tests/test_formatos.sql,
# deshace con el rollback (test_rollback.sql) y vuelve a aplicar la migración.
set -euo pipefail
cd "$(dirname "$0")/.."
MIG=db/migraciones/2026-12-23_formatos_tarjeta_hueco.sql
scripts/db_local.sh reset
for i in 1 2; do scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 < "$MIG" >/dev/null; done
podman cp db/tests aprx-pg:/db-tests >/dev/null
podman exec -w / aprx-pg sh -c 'mkdir -p db && rm -rf db/tests && cp -r /db-tests db/tests'
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 -f db/tests/test_formatos.sql
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 < "${MIG%.sql}_rollback.sql" >/dev/null
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 -f db/tests/test_rollback.sql
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 < "$MIG" >/dev/null
echo "migración reaplicada tras el rollback: OK"
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 < db/migraciones/2026-12-23b_indice_enunciado_hash.sql >/dev/null
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 -f db/tests/test_enunciado_largo.sql
# 2026-12-23c: rendimiento de la lista de tests (con las políticas RLS de producción).
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 < db/tests/politicas_rls.sql >/dev/null
POLITICAS="SELECT tablename, policyname, qual, with_check FROM pg_policies ORDER BY 1, 2"
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 < db/migraciones/2026-12-23c_rendimiento_listas.sql >/dev/null 2>&1
tras1=$(scripts/db_local.sh psql -At -c "$POLITICAS")
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 < db/migraciones/2026-12-23c_rendimiento_listas.sql >/dev/null 2>&1
[ "$tras1" = "$(scripts/db_local.sh psql -At -c "$POLITICAS")" ] || { echo "2026-12-23c no es idempotente" >&2; exit 1; }
echo "2026-12-23c idempotente: OK"
scripts/db_local.sh psql -q -v ON_ERROR_STOP=1 -f db/tests/test_rendimiento.sql
