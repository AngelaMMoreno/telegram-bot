-- Enunciados largos (ejercicios de supuesto con el escenario del examen): el índice de
-- preguntas_enunciado_norm_idx no debe limitar su tamaño (migración 2026-12-23b).
\set ON_ERROR_STOP 1
\i db/tests/fixtures.sql

DO $t$
DECLARE v_largo text;
BEGIN
    -- ~12 KB poco comprimibles: en btree superan el máximo de 2704 bytes por fila de índice.
    SELECT string_agg(md5(i::text), ' ') INTO v_largo FROM generate_series(1, 360) i;
    INSERT INTO preguntas(enunciado, opciones, formato)
    VALUES ('[[ejercicio]] ' || v_largo, '[{"texto":"x","correcta":true}]', 'tarjeta');
    ASSERT (SELECT count(*) FROM preguntas WHERE lower(btrim(enunciado)) = lower(btrim('[[ejercicio]] ' || v_largo))) = 1,
           'el enunciado largo se encuentra por igualdad normalizada';
END $t$;

-- La búsqueda por igualdad normalizada (sincronizar_test_en_oposicion) sigue usando el índice.
SET enable_seqscan = off;
DO $t$
DECLARE v_plan text;
BEGIN
    EXECUTE $q$EXPLAIN (FORMAT TEXT) SELECT id FROM preguntas WHERE lower(btrim(enunciado)) = lower(btrim('x'))$q$ INTO v_plan;
    ASSERT v_plan LIKE '%preguntas_enunciado_norm_idx%', 'el plan usa preguntas_enunciado_norm_idx: ' || v_plan;
END $t$;
RESET enable_seqscan;
\echo 'enunciados largos: OK'
