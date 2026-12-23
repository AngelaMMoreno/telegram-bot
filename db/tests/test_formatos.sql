-- Pruebas de los formatos de pregunta 'tarjeta' y 'hueco' (migración 2026-12-23).
-- Se ejecutan sobre la réplica local con scripts/test_sql.sh; cada bloque aborta si falla.
\set ON_ERROR_STOP 1
\i db/tests/fixtures.sql

-- ── Validación ───────────────────────────────────────────────────────────
DO $t$ BEGIN
    ASSERT _normalizar_respuestas('tarjeta', 'Di X', '["Respuesta"]'::jsonb)
         = '[{"texto": "Respuesta", "correcta": true}]'::jsonb, 'tarjeta con 1 respuesta';
    ASSERT _normalizar_respuestas('hueco', 'El RD ____/2022 y ____ años',
             '[{"texto": "311", "alternativas": ["RD 311"]}, "2"]'::jsonb)
         = '[{"texto": "311", "alternativas": ["RD 311"], "correcta": true}, {"texto": "2", "correcta": true}]'::jsonb,
           'hueco con 2 respuestas';
    ASSERT jsonb_array_length(_normalizar_respuestas('opciones', 'P', '["a","b"]'::jsonb)) = 2, 'opciones como antes';
END $t$;
SELECT pg_temp.espera_error($$SELECT _normalizar_respuestas('tarjeta', 'Di X', '[]'::jsonb)$$, 'pregunta_invalida');
SELECT pg_temp.espera_error($$SELECT _normalizar_respuestas('tarjeta', 'Di X', '["a","b"]'::jsonb)$$, 'pregunta_invalida');
SELECT pg_temp.espera_error($$SELECT _normalizar_respuestas('hueco', 'El RD ____ y ____', '["311"]'::jsonb)$$, 'pregunta_invalida');
SELECT pg_temp.espera_error($$SELECT _normalizar_respuestas('hueco', '____ ____ ____ ____', '["a","b","c","d"]'::jsonb)$$, 'pregunta_invalida');
SELECT pg_temp.espera_error($$SELECT _normalizar_respuestas('hueco', 'Sin marcas', '["a"]'::jsonb)$$, 'pregunta_invalida');
SELECT pg_temp.espera_error($$SELECT _normalizar_respuestas('otro', 'P', '["a","b"]'::jsonb)$$, 'pregunta_invalida');
SELECT pg_temp.espera_error($$SELECT _normalizar_preguntas('[{"pregunta": "P", "formato": "otro", "opciones": ["a","b"]}]')$$, 'pregunta_invalida');

-- ── Hash: el de las preguntas de opciones no cambia ─────────────────────
DO $t$
DECLARE v_id uuid;
BEGIN
    INSERT INTO preguntas(enunciado, opciones) VALUES ('Hash estable', '[{"texto":"a","correcta":true},{"texto":"b","correcta":false}]')
    RETURNING id INTO v_id;
    ASSERT (SELECT hash_contenido FROM preguntas WHERE id = v_id)
         = md5(lower(btrim('Hash estable')) || '|' || lower('[{"texto":"a","correcta":true},{"texto":"b","correcta":false}]'::jsonb::text)),
           'hash de opciones idéntico al de antes';
    ASSERT _hash_pregunta('Hash estable', '[{"texto":"a","correcta":true},{"texto":"b","correcta":false}]')
         = (SELECT hash_contenido FROM preguntas WHERE id = v_id), '_hash_pregunta coincide (2 argumentos)';
    INSERT INTO preguntas(enunciado, opciones, formato) VALUES ('Misma', '[{"texto":"x","correcta":true}]', 'tarjeta');
    INSERT INTO preguntas(enunciado, opciones, formato) VALUES ('Misma ____', '[{"texto":"x","correcta":true}]', 'hueco');
    INSERT INTO preguntas(enunciado, opciones, formato) VALUES ('Misma ____', '[{"texto":"x","correcta":true}]', 'tarjeta');
    ASSERT (SELECT count(*) FROM preguntas WHERE enunciado = 'Misma ____') = 2, 'tarjeta y hueco iguales conviven';
    ASSERT (SELECT hash_contenido FROM preguntas WHERE enunciado = 'Misma ____' AND formato = 'hueco')
         = _hash_pregunta('Misma ____', '[{"texto":"x","correcta":true}]', 'hueco'), '_hash_pregunta con formato';
END $t$;
SELECT pg_temp.espera_error($$INSERT INTO preguntas(enunciado, opciones, formato) VALUES ('P', '[]', 'otro')$$, 'new row for relation "preguntas" violates check constraint');

-- ── Subida por API: mezcla de formatos ──────────────────────────────────
DO $t$
DECLARE r jsonb; v_test uuid;
BEGIN
    r := subir_test_a_oposicion('00000000-0000-0000-0000-0000000000b1', 'Mezcla subir', NULL, '[
        {"pregunta": "¿Opciones?", "opciones": ["Sí", "No"]},
        {"pregunta": "T16 · Di las dimensiones", "formato": "tarjeta", "opciones": ["Cinco"]},
        {"pregunta": "El RD ____", "formato": "hueco", "opciones": [{"texto": "311/2022", "alternativas": ["RD 311/2022"]}]}
    ]');
    v_test := (r->>'id')::uuid;
    ASSERT (r->>'num_preguntas')::int = 3, 'subidas 3';
    ASSERT (SELECT array_agg(p.formato ORDER BY tp.posicion) FROM test_preguntas tp JOIN preguntas p ON p.id = tp.pregunta_id
             WHERE tp.test_id = v_test) = ARRAY['opciones','tarjeta','hueco'], 'formatos guardados';
    ASSERT (SELECT opciones FROM preguntas WHERE enunciado = 'El RD ____')
         = '[{"texto": "311/2022", "alternativas": ["RD 311/2022"], "correcta": true}]', 'alternativas guardadas';
END $t$;
SELECT pg_temp.espera_error($$SELECT subir_test_a_oposicion('00000000-0000-0000-0000-0000000000b1', 'Mala', NULL,
    '[{"pregunta": "El RD ____ y ____", "formato": "hueco", "opciones": ["311"]}]')$$, 'pregunta_invalida');

-- ── Sincronizar (idempotente) y editar ──────────────────────────────────
DO $t$
DECLARE r jsonb; r2 jsonb; v_tj uuid;
BEGIN
    r := sincronizar_test_en_oposicion('00000000-0000-0000-0000-0000000000b1', 'Memoria sync', NULL, '[
        {"pregunta": "T15 · Di los principios", "formato": "tarjeta", "opciones": [{"texto": "Licitud…", "correcta": true}]},
        {"pregunta": "Brechas en ____ horas", "formato": "hueco", "opciones": [{"texto": "72", "correcta": true}]},
        {"pregunta": "Sin formato", "opciones": ["a", "b"]}
    ]');
    ASSERT r->>'accion' = 'CREADO', 'creado';
    SELECT id INTO v_tj FROM preguntas WHERE enunciado = 'T15 · Di los principios';
    ASSERT (SELECT formato FROM preguntas WHERE enunciado = 'Sin formato') = 'opciones', 'por defecto opciones';
    r2 := sincronizar_test_en_oposicion('00000000-0000-0000-0000-0000000000b1', 'Memoria sync', NULL, '[
        {"pregunta": "T15 · Di los principios", "formato": "tarjeta", "opciones": [{"texto": "Licitud…", "correcta": true}]},
        {"pregunta": "Brechas en ____ horas", "formato": "hueco", "opciones": [{"texto": "72", "correcta": true}]},
        {"pregunta": "Sin formato", "opciones": ["a", "b"]}
    ]');
    ASSERT r2->>'accion' = 'SIN_CAMBIOS', 'resubir sin cambios: ' || r2::text;
    -- Corregir la respuesta de una tarjeta conserva su id (y su historial de repaso).
    r2 := sincronizar_test_en_oposicion('00000000-0000-0000-0000-0000000000b1', 'Memoria sync', NULL, '[
        {"pregunta": "T15 · Di los principios", "formato": "tarjeta", "opciones": [{"texto": "Licitud, lealtad…", "correcta": true}]},
        {"pregunta": "Brechas en ____ horas", "formato": "hueco", "opciones": [{"texto": "72", "correcta": true}]},
        {"pregunta": "Sin formato", "opciones": ["a", "b"]}
    ]');
    ASSERT (SELECT id FROM preguntas WHERE enunciado = 'T15 · Di los principios') = v_tj, 'misma pregunta corregida';
    -- editar_pregunta valida según el formato de la fila.
    r2 := editar_pregunta(v_tj, NULL, '["Otra respuesta"]'::jsonb, NULL, NULL);
    ASSERT r2->>'formato' = 'tarjeta' AND r2->'opciones' = '[{"texto": "Otra respuesta", "correcta": true}]', 'editar tarjeta: ' || r2::text;
END $t$;
SELECT pg_temp.espera_error($$SELECT editar_pregunta((SELECT id FROM preguntas WHERE enunciado = 'T15 · Di los principios'),
    NULL, '["a", "b"]'::jsonb, NULL, NULL)$$, 'pregunta_invalida');
SELECT pg_temp.espera_error($$SELECT editar_pregunta((SELECT id FROM preguntas WHERE enunciado = 'Brechas en ____ horas'),
    'Brechas en ____ horas a la ____', NULL, NULL, NULL)$$, 'pregunta_invalida');


-- ── Lo que recibe la app: formato y alternativas en cada pregunta ────────
DO $t$
DECLARE
    v_t uuid := _test_de_oposicion_por_titulo('00000000-0000-0000-0000-0000000000b1', 'Memoria sync');
    v_tj uuid; v_hu uuid; v_mc uuid; v_int uuid; j jsonb; v_mega uuid; v_tem uuid;
BEGIN
    SELECT id INTO v_tj FROM preguntas WHERE enunciado = 'T15 · Di los principios';
    SELECT id INTO v_hu FROM preguntas WHERE enunciado = 'Brechas en ____ horas';
    SELECT id INTO v_mc FROM preguntas WHERE enunciado = 'Sin formato';
    UPDATE preguntas SET opciones = '[{"texto": "72", "alternativas": ["setenta y dos"], "correcta": true}]' WHERE id = v_hu;

    j := obtener_preguntas_test(v_t)->'questions';
    ASSERT (SELECT array_agg(q->>'formato' ORDER BY q->>'formato') FROM jsonb_array_elements(j) q)
         = ARRAY['hueco','opciones','tarjeta'], 'obtener_preguntas_test: ' || j::text;
    ASSERT (SELECT q->'options'->0->'alternativas' FROM jsonb_array_elements(j) q WHERE q->>'formato' = 'hueco')
         = '["setenta y dos"]', 'alternativas del hueco';
    ASSERT (SELECT q->'options'->0->'alternativas' FROM jsonb_array_elements(j) q WHERE q->>'formato' = 'opciones')
         = '[]', 'alternativas vacías en opciones';
    j := preguntas_de_tests(ARRAY[v_t]);
    ASSERT jsonb_path_exists(j, '$.**.formato ? (@ == "tarjeta")'), 'preguntas_de_tests: ' || j::text;
    ASSERT jsonb_path_exists(descargar_test(v_t), '$.**.formato ? (@ == "hueco")'), 'descargar_test';
    ASSERT jsonb_path_exists(obtener_test(v_t), '$.**.formato ? (@ == "hueco")'), 'obtener_test';

    INSERT INTO marcadores(usuario_id, tipo, pregunta_id, contador, actualizado_en)
    VALUES (jwt_usuario_id(), 'fallo', v_tj, 1, now());
    ASSERT jsonb_path_exists(mis_fallos(), '$.**.formato ? (@ == "tarjeta")'), 'mis_fallos';
    PERFORM toggle_favorita_pregunta(v_hu);
    ASSERT jsonb_path_exists(mis_favoritas(), '$.**.formato ? (@ == "hueco")'), 'mis_favoritas';
    ASSERT jsonb_path_exists(mis_favoritas_agrupadas(), '$.**.formato ? (@ == "hueco")'), 'mis_favoritas_agrupadas';
    INSERT INTO repasos(usuario_id, pregunta_id, caja, ultima_en) VALUES (jwt_usuario_id(), v_tj, 1, now() - interval '30 days');
    ASSERT jsonb_path_exists(preguntas_repaso_test(v_t, 20, true), '$.**.formato ? (@ == "tarjeta")'), 'preguntas_repaso_test';
    -- El repaso global solo mira tests que el usuario ha hecho alguna vez.
    INSERT INTO intentos(usuario_id, test_id, tipo) VALUES (jwt_usuario_id(), v_t, 'quiz');
    ASSERT jsonb_path_exists(preguntas_repaso_global(20, true), '$.**.formato ? (@ == "tarjeta")'), 'preguntas_repaso_global';
    DELETE FROM marcadores WHERE usuario_id = jwt_usuario_id();
    DELETE FROM repasos WHERE usuario_id = jwt_usuario_id();

    -- Reanudar: aciertos/fallos solo de opciones; las de memoria aparte.
    v_int := (iniciar_intento(v_t, 'quiz', 'Memoria sync', ARRAY[v_mc, v_tj, v_hu])->>'attempt_id')::uuid;
    PERFORM registrar_respuesta(v_int, v_mc, 'a', true, false);
    PERFORM registrar_respuesta(v_int, v_tj, 'Destapada', true, false);
    j := reanudar_intento(v_int);
    ASSERT (j->>'correct')::int = 1 AND (j->>'wrong')::int = 0 AND (j->>'memoria_previas')::int = 1
       AND (j->>'total_efectivo')::int = 3 AND j->'questions'->0->>'formato' = 'hueco', 'reanudar_intento: ' || j::text;
    DELETE FROM respuestas WHERE intento_id = v_int;
    DELETE FROM repasos WHERE usuario_id = jwt_usuario_id();

    -- Temáticos y simulacros solo con preguntas de opciones; el mega test copia todo.
    UPDATE preguntas SET etiquetas = ARRAY['etq-mem'] WHERE id IN (v_tj, v_hu, v_mc);
    v_tem := generar_test_tematico('etq-mem', 20);
    ASSERT (SELECT array_agg(p.formato) FROM test_preguntas tp JOIN preguntas p ON p.id = tp.pregunta_id
             WHERE tp.test_id = v_tem) = ARRAY['opciones'], 'generar_test_tematico';
    v_tem := crear_test_tematico_multi(ARRAY['etq-mem'], 20, NULL);
    ASSERT (SELECT array_agg(p.formato) FROM test_preguntas tp JOIN preguntas p ON p.id = tp.pregunta_id
             WHERE tp.test_id = v_tem) = ARRAY['opciones'], 'crear_test_tematico_multi';
    v_mega := crear_mega_test('Mega', ARRAY[v_t]);
    ASSERT (SELECT count(*) FROM test_preguntas WHERE test_id = v_mega) = 3, 'crear_mega_test';
END $t$;
SELECT pg_temp.espera_error($$SELECT crear_simulacro('Sim', _test_de_oposicion_por_titulo('00000000-0000-0000-0000-0000000000b1', 'Memoria sync'), 5, 10)$$,
    'test_no_apto_simulacro');


-- ── registrar_respuesta: «a medias», cajas, fallos y gamificación ────────
CREATE OR REPLACE FUNCTION pg_temp.gamif() RETURNS text LANGUAGE sql AS $$
    SELECT md5(COALESCE((SELECT jsonb_agg(to_jsonb(g)) FROM usuario_gamificacion g WHERE usuario_id = jwt_usuario_id())::text, '')
            || COALESCE((SELECT jsonb_agg(to_jsonb(l)) FROM logros_usuario l WHERE usuario_id = jwt_usuario_id())::text, '')
            || COALESCE((SELECT jsonb_agg(to_jsonb(r)) FROM retos_usuario r WHERE usuario_id = jwt_usuario_id())::text, ''));
$$;
DO $t$
DECLARE
    v_t uuid := _test_de_oposicion_por_titulo('00000000-0000-0000-0000-0000000000b1', 'Memoria sync');
    v_tj uuid; v_hu uuid; v_mc uuid; v_int uuid; v_g text; v_u timestamptz; j jsonb;
BEGIN
    SELECT id INTO v_tj FROM preguntas WHERE enunciado = 'T15 · Di los principios';
    SELECT id INTO v_hu FROM preguntas WHERE enunciado = 'Brechas en ____ horas';
    SELECT id INTO v_mc FROM preguntas WHERE enunciado = 'Sin formato';
    DELETE FROM repasos WHERE usuario_id = jwt_usuario_id();
    DELETE FROM marcadores WHERE usuario_id = jwt_usuario_id();
    v_int := (iniciar_intento(v_t, 'quiz', 'Memoria sync', ARRAY[v_mc, v_tj, v_hu])->>'attempt_id')::uuid;

    -- A medias en caja 4: la caja no cambia, ultima_en = ahora, sin tocar aciertos/fallos ni el marcador de fallo.
    INSERT INTO repasos(usuario_id, pregunta_id, caja, aciertos, fallos, ultima_en)
    VALUES (jwt_usuario_id(), v_tj, 4, 3, 1, now() - interval '20 days');
    INSERT INTO marcadores(usuario_id, tipo, pregunta_id, contador, actualizado_en)
    VALUES (jwt_usuario_id(), 'fallo', v_tj, 1, now());
    v_g := pg_temp.gamif();
    j := registrar_respuesta(v_int, v_tj, 'A medias', false, false, true);
    ASSERT (SELECT (caja, aciertos, fallos) = (4, 3, 1) AND ultima_en > now() - interval '1 minute'
              FROM repasos WHERE usuario_id = jwt_usuario_id() AND pregunta_id = v_tj), 'a medias deja la caja';
    ASSERT EXISTS (SELECT 1 FROM marcadores WHERE usuario_id = jwt_usuario_id() AND tipo = 'fallo' AND pregunta_id = v_tj),
           'a medias no quita el fallo';
    ASSERT (SELECT parcial AND NOT correcta FROM respuestas WHERE intento_id = v_int AND pregunta_id = v_tj), 'respuesta parcial';
    ASSERT j->'logros_desbloqueados' = '[]', 'devuelve el mismo jsonb';
    ASSERT pg_temp.gamif() = v_g, 'tarjeta: sin gamificación';

    -- A medias en una pregunta nueva: caja 1 y sin marcador de fallo.
    PERFORM registrar_respuesta(v_int, v_hu, 'A medias', false, false, true);
    ASSERT (SELECT caja FROM repasos WHERE usuario_id = jwt_usuario_id() AND pregunta_id = v_hu) = 1, 'nueva a medias → caja 1';
    ASSERT NOT EXISTS (SELECT 1 FROM marcadores WHERE usuario_id = jwt_usuario_id() AND tipo = 'fallo' AND pregunta_id = v_hu),
           'a medias no crea fallo';

    -- Tarjeta sabida: sube la caja como en opciones; tampoco da gamificación.
    DELETE FROM respuestas WHERE intento_id = v_int;
    PERFORM registrar_respuesta(v_int, v_tj, 'Destapada', true, false);
    ASSERT (SELECT caja FROM repasos WHERE usuario_id = jwt_usuario_id() AND pregunta_id = v_tj) = 5, 'tarjeta sabida sube';
    ASSERT pg_temp.gamif() = v_g, 'tarjeta sabida: sin gamificación';
    -- Hueco fallado: baja 2 y entra en fallos.
    PERFORM registrar_respuesta(v_int, v_hu, '73', false, false);
    ASSERT EXISTS (SELECT 1 FROM marcadores WHERE usuario_id = jwt_usuario_id() AND tipo = 'fallo' AND pregunta_id = v_hu),
           'hueco fallado → fallos';
    -- Opciones: la gamificación sigue funcionando.
    PERFORM registrar_respuesta(v_int, v_mc, 'a', true, false);
    ASSERT pg_temp.gamif() <> v_g, 'opciones: con gamificación';

    -- XP de fin de test: solo cuentan las preguntas de opciones (1 de 1 acertada).
    j := finalizar_intento(v_int);
    ASSERT (j->>'total_preg')::int = 1 AND (j->>'correctas')::int = 1, 'finalizar_intento: ' || j::text;

    -- Estadísticas: las respuestas de memoria no cuentan en la nota.
    ASSERT (mi_progreso()->>'nota_general')::numeric = 10, 'mi_progreso: ' || mi_progreso()::text;
    ASSERT jsonb_path_query_first(mi_progreso_detallado(), '$.por_test[*].intentos[*] ? (@.correct == 1)') ->> 'wrong' = '0',
           'mi_progreso_detallado: ' || mi_progreso_detallado()::text;

    -- Un intento solo de memoria: sin XP y sin nota.
    v_int := (iniciar_intento(v_t, 'quiz', 'Memoria sync', ARRAY[v_tj])->>'attempt_id')::uuid;
    PERFORM registrar_respuesta(v_int, v_tj, 'Destapada', true, false);
    v_g := pg_temp.gamif();
    j := finalizar_intento(v_int);
    ASSERT (j->>'xp')::int = 0, 'solo memoria: 0 XP ' || j::text;
    ASSERT pg_temp.gamif() = v_g, 'solo memoria: sin retos de test terminado';
    ASSERT jsonb_array_length(jsonb_path_query_array(mi_progreso_detallado(), '$.por_test[*].intentos[*]')) = 1,
           'el intento solo de memoria no tiene nota';
END $t$;

\echo 'test_formatos.sql: OK'
