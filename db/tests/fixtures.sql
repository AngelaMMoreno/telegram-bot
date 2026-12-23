-- Datos mínimos para las pruebas SQL sobre la réplica local (scripts/test_sql.sh).
INSERT INTO usuarios(id, username) VALUES ('00000000-0000-0000-0000-0000000000a1', 'carlos_prueba')
ON CONFLICT DO NOTHING;
INSERT INTO oposiciones(id, nombre) VALUES ('00000000-0000-0000-0000-0000000000b1', 'Oposición de prueba')
ON CONFLICT DO NOTHING;
INSERT INTO config(clave, valor) VALUES ('ritmos_repaso', jsonb_build_object(
    'intensivo', jsonb_build_array(2,   8,   24,  72,   168,  360,  720),
    'normal',    jsonb_build_array(24,  72,  168, 360,  720,  1440, 2880),
    'relajado',  jsonb_build_array(48,  168, 504, 1080, 2160, 4320, 8760)))
ON CONFLICT DO NOTHING;

-- Un reto diario, para comprobar si una respuesta pasa por la gamificación.
INSERT INTO retos_catalogo(codigo, titulo, descripcion, periodo, objetivo)
SELECT 'diario_responder_30', 'Responde 30', 'Prueba', 'diario', 30
WHERE NOT EXISTS (SELECT 1 FROM retos_catalogo WHERE codigo = 'diario_responder_30');

-- Ejecuta p_sql y comprueba que falla con el mensaje p_error.
CREATE OR REPLACE FUNCTION pg_temp.espera_error(p_sql text, p_error text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
    EXECUTE p_sql;
    RAISE EXCEPTION 'se esperaba el error % y no hubo error: %', p_error, p_sql;
EXCEPTION WHEN OTHERS THEN
    IF SQLERRM NOT LIKE p_error || '%' THEN
        RAISE EXCEPTION 'se esperaba el error % y llegó %: %', p_error, SQLERRM, p_sql;
    END IF;
END $$;

SELECT set_config('request.jwt.claims',
    '{"sub": "00000000-0000-0000-0000-0000000000a1", "roles": ["admin"]}', false);
