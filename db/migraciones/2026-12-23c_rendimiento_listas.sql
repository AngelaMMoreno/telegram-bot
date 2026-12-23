-- 2026-12-23c · Carga más rápida de la lista de tests.
-- Medido en producción: listar_etiquetas 3-5 s (sin oposición) y 1,2 s (con oposición), que la SPA
-- espera antes de pedir listar_tests (0,1 s); y el filtro «pendientes» de listar_tests, 1 s.
-- Causas:
--   1. Las políticas RLS llaman a jwt_usuario_id() y es_admin() fila a fila: son SECURITY DEFINER y
--      PostgreSQL no las puede plegar. Envueltas en (SELECT …) se evalúan una vez por consulta
--      (InitPlan). El resultado es el mismo: ambas son STABLE.
--   2. listar_etiquetas contaba preguntas y tests de cada etiqueta con `c.nombre = ANY(etiquetas)`,
--      que no usa el índice GIN: 64 etiquetas × 56.000 preguntas. Ahora cuenta en una sola pasada.
--   3. tiene_pendiente/num_intentos buscan intentos por (usuario, test): índice compuesto.
-- Idempotente: una segunda ejecución no cambia nada.
BEGIN;
-- Si alguien usa la app y una tabla está ocupada, mejor fallar y repetir que dejarla esperando.
SET LOCAL lock_timeout = '5s';

-- ── 1. Políticas RLS ────────────────────────────────────────────────────────
-- En todas las políticas del esquema public, cada llamada a jwt_usuario_id(), es_admin() o
-- tiene_permiso('<literal>') que no esté ya envuelta pasa a (SELECT …). Se parte del texto que
-- PostgreSQL guarda de la política, así que el resto de la expresión queda igual. jwt_roles() no se
-- toca: devuelve un array y `= ANY ((SELECT jwt_roles()))` no es válido.
DO $m$
DECLARE
    r record;
    v_qual text; v_check text;
    -- Llamadas sin argumentos de fila. Los lookbehind dejan en paz las ya envueltas y los nombres
    -- que solo terminan igual (otra_es_admin()); un prefijo public. entra en el paréntesis.
    c_patron constant text := '(?<!SELECT )(?<![[:alnum:]_.])((public\.)?(jwt_usuario_id\(\)|es_admin\(\)|tiene_permiso\(''[^'']*''::text\)))';
BEGIN
    FOR r IN SELECT * FROM pg_policies WHERE schemaname = 'public' LOOP
        v_qual  := regexp_replace(r.qual,       c_patron, '(SELECT \1)', 'g');
        v_check := regexp_replace(r.with_check, c_patron, '(SELECT \1)', 'g');
        IF v_qual IS DISTINCT FROM r.qual OR v_check IS DISTINCT FROM r.with_check THEN
            RAISE NOTICE 'política %.%: funciones envueltas', r.tablename, r.policyname;
        END IF;
        IF v_qual IS DISTINCT FROM r.qual THEN
            EXECUTE format('ALTER POLICY %I ON %I.%I USING (%s)', r.policyname, r.schemaname, r.tablename, v_qual);
        END IF;
        IF v_check IS DISTINCT FROM r.with_check THEN
            EXECUTE format('ALTER POLICY %I ON %I.%I WITH CHECK (%s)', r.policyname, r.schemaname, r.tablename, v_check);
        END IF;
    END LOOP;
END $m$;

-- ── 2. Índice para los intentos de un usuario en un test ───────────────────
CREATE INDEX IF NOT EXISTS intentos_usuario_test_idx ON intentos (usuario_id, test_id);

-- ── 3. listar_etiquetas: mismos campos, conteos en una pasada ──────────────
CREATE OR REPLACE FUNCTION public.listar_etiquetas(p_oposicion_id uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    WITH en_preguntas AS (
        SELECT e AS nombre, count(*) AS n
          FROM preguntas p, LATERAL (SELECT DISTINCT unnest(p.etiquetas)) u(e)
         GROUP BY e
    ), en_tests AS (
        SELECT e AS nombre, count(*) AS n
          FROM tests t, LATERAL (SELECT DISTINCT unnest(t.etiquetas)) u(e)
         GROUP BY e
    ), hijas AS (
        SELECT padre AS nombre, count(*) AS n FROM catalogo_etiquetas WHERE padre IS NOT NULL GROUP BY padre
    ), de_la_oposicion AS (
        SELECT DISTINCT unnest(t.etiquetas) AS nombre
          FROM tests t
          JOIN test_oposiciones tox ON tox.test_id = t.id
         WHERE tox.oposicion_id = p_oposicion_id
    )
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'nombre',         c.nombre,
        'descripcion',    c.descripcion,
        'palabras_clave', c.palabras_clave,
        'padre',          c.padre,
        'num_hijas',      COALESCE(h.n, 0),
        'creada_en',      c.creado_en,
        'vectorizada',    c.embedding IS NOT NULL,
        'num_preguntas',  COALESCE(ep.n, 0),
        'num_tests',      COALESCE(et.n, 0)
    ) ORDER BY c.nombre), '[]'::jsonb)
    FROM catalogo_etiquetas c
    LEFT JOIN hijas        h  ON h.nombre  = c.nombre
    LEFT JOIN en_preguntas ep ON ep.nombre = c.nombre
    LEFT JOIN en_tests     et ON et.nombre = c.nombre
    WHERE p_oposicion_id IS NULL
       OR c.nombre IN (SELECT nombre FROM de_la_oposicion);
$function$;

COMMIT;
