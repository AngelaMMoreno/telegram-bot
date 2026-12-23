-- La vuelta atrás deja el esquema como el vivo del 2026-12-23 (se ejecuta tras la migración).
\set ON_ERROR_STOP 1
DO $t$ BEGIN
    ASSERT NOT EXISTS (SELECT 1 FROM information_schema.columns
                        WHERE table_name IN ('preguntas', 'respuestas') AND column_name IN ('formato', 'parcial')),
           'columnas nuevas fuera';
    ASSERT (SELECT pg_get_expr(d.adbin, d.adrelid) FROM pg_attribute a
              JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
             WHERE a.attrelid = 'preguntas'::regclass AND a.attname = 'hash_contenido') NOT LIKE '%formato%', 'hash antiguo';
    ASSERT to_regprocedure('registrar_respuesta(uuid, uuid, text, boolean, boolean)') IS NOT NULL, 'registrar_respuesta antigua';
    ASSERT to_regprocedure('registrar_respuesta(uuid, uuid, text, boolean, boolean, boolean)') IS NULL, 'sin la nueva';
    ASSERT has_function_privilege('web_user', 'registrar_respuesta(uuid, uuid, text, boolean, boolean)', 'EXECUTE'), 'permiso';
    ASSERT to_regprocedure('_hash_pregunta(text, jsonb)') IS NOT NULL, '_hash_pregunta antigua';
    ASSERT to_regprocedure('_normalizar_respuestas(text, text, jsonb, integer)') IS NULL, 'sin _normalizar_respuestas';
END $t$;
\echo 'test_rollback.sql: OK'
