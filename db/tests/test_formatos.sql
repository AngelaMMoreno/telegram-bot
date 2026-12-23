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

\echo 'test_formatos.sql: OK'
