-- 2026-12-23b · El índice de enunciado normalizado pasa de btree a hash.
-- Un btree no admite filas de más de 2704 bytes, y los ejercicios de supuesto llevan el
-- escenario del examen en el enunciado (varios KB): sincronizar_test_en_oposicion fallaba con
-- «index row size … exceeds btree version 4 maximum 2704». El índice solo sirve a búsquedas por
-- igualdad (lower(btrim(enunciado)) = …), que un índice hash atiende sin límite de tamaño.
-- Idempotente. Deshacer: DROP INDEX y CREATE INDEX … USING btree (fallará si ya hay enunciados largos).
BEGIN;
DROP INDEX IF EXISTS preguntas_enunciado_norm_idx;
CREATE INDEX preguntas_enunciado_norm_idx ON preguntas USING hash (lower(btrim(enunciado)));
COMMIT;
