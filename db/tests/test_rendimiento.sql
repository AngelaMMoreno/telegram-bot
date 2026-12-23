-- Migración 2026-12-23c (rendimiento de la lista de tests): mismo resultado, menos trabajo.
-- Requiere db/tests/politicas_rls.sql y la migración aplicadas (scripts/test_sql.sh).
\set ON_ERROR_STOP 1
\i db/tests/fixtures.sql

-- listar_etiquetas tal como estaba en producción (db/vivo/2026-12-23_vivo.sql), para comparar.
CREATE FUNCTION pg_temp.listar_etiquetas_antes(p_oposicion_id uuid DEFAULT NULL::uuid) RETURNS jsonb
LANGUAGE sql STABLE AS $f$
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'nombre', c.nombre, 'descripcion', c.descripcion, 'palabras_clave', c.palabras_clave, 'padre', c.padre,
        'num_hijas',     (SELECT count(*) FROM catalogo_etiquetas h WHERE h.padre = c.nombre),
        'creada_en',     c.creado_en, 'vectorizada', c.embedding IS NOT NULL,
        'num_preguntas', (SELECT count(*) FROM preguntas WHERE c.nombre = ANY(etiquetas)),
        'num_tests',     (SELECT count(*) FROM tests     WHERE c.nombre = ANY(etiquetas))
    ) ORDER BY c.nombre), '[]'::jsonb)
    FROM catalogo_etiquetas c
    WHERE p_oposicion_id IS NULL
       OR EXISTS (SELECT 1 FROM tests t JOIN test_oposiciones tox ON tox.test_id = t.id
                   WHERE tox.oposicion_id = p_oposicion_id AND c.nombre = ANY(t.etiquetas));
$f$;

-- Datos: dos usuarios (a1 admin, a2 no), dos oposiciones, etiquetas repetidas dentro de un array,
-- una etiqueta fuera del catálogo y una sin preguntas.
INSERT INTO usuarios(id, username) VALUES ('00000000-0000-0000-0000-0000000000a2', 'otra_prueba');
INSERT INTO oposiciones(id, nombre) VALUES ('00000000-0000-0000-0000-0000000000b2', 'Otra oposición');
INSERT INTO usuario_oposiciones(usuario_id, oposicion_id) VALUES
    ('00000000-0000-0000-0000-0000000000a2', '00000000-0000-0000-0000-0000000000b2');
INSERT INTO catalogo_etiquetas(nombre, descripcion, padre) VALUES
    ('r ta', 'A', NULL), ('r tb', 'B', 'r ta'), ('r tc', 'C', 'r ta'), ('r td', 'D', NULL);
INSERT INTO preguntas(enunciado, opciones, etiquetas) VALUES
    ('R1', '[{"texto":"a","correcta":true},{"texto":"b","correcta":false}]', '{r ta,r ta,r tb}'),
    ('R2', '[{"texto":"a","correcta":true},{"texto":"b","correcta":false}]', '{r tb}'),
    ('R3', '[{"texto":"a","correcta":true},{"texto":"b","correcta":false}]', '{}'),
    ('R4', '[{"texto":"a","correcta":true},{"texto":"b","correcta":false}]', '{r tc,fuera}');
INSERT INTO tests(id, titulo, etiquetas, autor_id, publico) VALUES
    ('00000000-0000-0000-0000-0000000000c1', 'RT1', '{r ta}',      '00000000-0000-0000-0000-0000000000a1', false),
    ('00000000-0000-0000-0000-0000000000c2', 'RT2', '{r tb,r tb}', '00000000-0000-0000-0000-0000000000a1', false),
    ('00000000-0000-0000-0000-0000000000c3', 'RT3', '{r tc}',      '00000000-0000-0000-0000-0000000000a1', true),
    ('00000000-0000-0000-0000-0000000000c4', 'RT4', '{}',          '00000000-0000-0000-0000-0000000000a2', false),
    ('00000000-0000-0000-0000-0000000000c5', 'RT5', '{r td}',      '00000000-0000-0000-0000-0000000000a1', false);
INSERT INTO test_oposiciones(test_id, oposicion_id) VALUES
    ('00000000-0000-0000-0000-0000000000c1', '00000000-0000-0000-0000-0000000000b1'),
    ('00000000-0000-0000-0000-0000000000c2', '00000000-0000-0000-0000-0000000000b2');
INSERT INTO intentos(usuario_id, test_id, finalizado_en) VALUES
    ('00000000-0000-0000-0000-0000000000a1', '00000000-0000-0000-0000-0000000000c1', now()),
    ('00000000-0000-0000-0000-0000000000a2', '00000000-0000-0000-0000-0000000000c2', NULL);
INSERT INTO respuestas(intento_id, pregunta_id, opcion_elegida, correcta)
SELECT i.id, (SELECT id FROM preguntas WHERE enunciado = 'R1'), 'a', true
  FROM intentos i JOIN tests t ON t.id = i.test_id WHERE t.titulo LIKE 'RT%';
INSERT INTO marcadores(usuario_id, tipo, test_id) VALUES
    ('00000000-0000-0000-0000-0000000000a2', 'test_favorito', '00000000-0000-0000-0000-0000000000c2');

-- ── listar_etiquetas: idéntico al de antes, con y sin oposición, admin y no admin ──
SET ROLE web_user;
DO $t$ BEGIN
    ASSERT listar_etiquetas() = pg_temp.listar_etiquetas_antes(), 'admin, sin oposición';
    ASSERT listar_etiquetas('00000000-0000-0000-0000-0000000000b1') = pg_temp.listar_etiquetas_antes('00000000-0000-0000-0000-0000000000b1'), 'admin, b1';
    ASSERT listar_etiquetas('00000000-0000-0000-0000-0000000000b2') = pg_temp.listar_etiquetas_antes('00000000-0000-0000-0000-0000000000b2'), 'admin, b2';
    ASSERT (SELECT e->>'num_preguntas' FROM jsonb_array_elements(listar_etiquetas()) e WHERE e->>'nombre' = 'r ta') = '1',
           'una etiqueta repetida en la misma pregunta cuenta una vez';
    ASSERT (SELECT e->>'num_hijas' FROM jsonb_array_elements(listar_etiquetas()) e WHERE e->>'nombre' = 'r ta') = '2', 'hijas';
END $t$;
SELECT set_config('request.jwt.claims', '{"sub": "00000000-0000-0000-0000-0000000000a2", "roles": ["tests"]}', false);
DO $t$ BEGIN
    ASSERT listar_etiquetas() = pg_temp.listar_etiquetas_antes(), 'no admin, sin oposición';
    ASSERT listar_etiquetas('00000000-0000-0000-0000-0000000000b2') = pg_temp.listar_etiquetas_antes('00000000-0000-0000-0000-0000000000b2'), 'no admin, b2';
    ASSERT listar_etiquetas('00000000-0000-0000-0000-0000000000b1') = '[]'::jsonb, 'no admin no ve los tests de b1';

-- ── Las políticas ven lo mismo que antes ─────────────────────────────────────
    ASSERT (SELECT array_agg(titulo ORDER BY titulo) FROM tests WHERE titulo LIKE 'RT%') = '{RT2,RT3,RT4}',
           'no admin: tests de su oposición, públicos y propios';
    ASSERT (SELECT count(*) FROM intentos) = 1 AND (SELECT count(*) FROM marcadores) = 1
       AND (SELECT count(*) FROM usuario_oposiciones) = 1, 'no admin: solo lo suyo';
    ASSERT (SELECT count(*) FROM preguntas WHERE enunciado LIKE 'R_') = 4, 'preguntas: cualquier usuario identificado';
    ASSERT (SELECT count(*) FROM respuestas r JOIN intentos i ON i.id = r.intento_id
             WHERE i.usuario_id <> '00000000-0000-0000-0000-0000000000a2') = 0
       AND (SELECT count(*) FROM respuestas) = 1, 'respuestas: solo las de sus intentos';
    ASSERT (listar_tests(false, 1, 12, NULL, true, 'reciente', NULL, NULL)->>'total') = '1', 'pendientes del no admin';
END $t$;
SELECT set_config('request.jwt.claims', '{"roles": ["tests"]}', false);
DO $t$ BEGIN
    ASSERT (SELECT count(*) FROM preguntas) = 0 AND (SELECT count(*) FROM intentos) = 0, 'sin usuario no ve nada';
END $t$;
SELECT set_config('request.jwt.claims', '{"sub": "00000000-0000-0000-0000-0000000000a1", "roles": ["admin"]}', false);
DO $t$ BEGIN
    ASSERT (SELECT count(*) FROM tests WHERE titulo LIKE 'RT%') = 5
       AND (SELECT count(*) FROM intentos   i JOIN tests t ON t.id = i.test_id WHERE t.titulo LIKE 'RT%') = 2
       AND (SELECT count(*) FROM marcadores m JOIN tests t ON t.id = m.test_id WHERE t.titulo LIKE 'RT%') = 1, 'admin: todo';
END $t$;
-- El no admin no puede escribir intentos de otro (WITH CHECK).
SELECT set_config('request.jwt.claims', '{"sub": "00000000-0000-0000-0000-0000000000a2", "roles": ["tests"]}', false);
RESET ROLE;
GRANT INSERT ON intentos TO web_user;
SET ROLE web_user;
SELECT pg_temp.espera_error($$INSERT INTO intentos(usuario_id, test_id) VALUES ('00000000-0000-0000-0000-0000000000a1', NULL)$$,
                            'new row violates row-level security policy');
RESET ROLE;

-- ── Las políticas evalúan las funciones una vez (InitPlan) y el índice existe ──
DO $t$ BEGIN
    ASSERT NOT EXISTS (SELECT 1 FROM pg_policies
                        WHERE schemaname = 'public'
                          AND (coalesce(qual, '') || ' ' || coalesce(with_check, ''))
                              ~ '(?<!SELECT )(?<![[:alnum:]_.])(jwt_usuario_id\(\)|es_admin\(\)|tiene_permiso\()'),
           'quedan llamadas sin envolver: ' || (SELECT string_agg(policyname, ', ') FROM pg_policies
              WHERE (coalesce(qual, '') || ' ' || coalesce(with_check, '')) ~ '(?<!SELECT )(jwt_usuario_id\(\)|es_admin\(\))');
    ASSERT (SELECT qual FROM pg_policies WHERE policyname = 'etiq_escritura') LIKE '%( SELECT tiene_permiso(''etiqueta.gestionar''::text) AS tiene_permiso)%',
           'tiene_permiso envuelto con su argumento';
    ASSERT (SELECT count(*) FROM pg_policies WHERE schemaname = 'public') >= 11, 'las políticas siguen ahí';
    ASSERT (SELECT qual FROM pg_policies WHERE policyname = 'etiq_borrado_roles') = '(''admin''::text = ANY (jwt_roles()))',
           '= ANY (jwt_roles()) se queda como estaba';
    ASSERT (SELECT qual FROM pg_policies WHERE policyname = 'etiq_borrado_parecida') = 'mi_es_admin()',
           'una función de nombre parecido se queda como estaba';
    ASSERT to_regclass('intentos_usuario_test_idx') IS NOT NULL, 'índice de intentos';
END $t$;
\echo 'test_rendimiento.sql: OK'
