-- ─────────────────────────────────────────────────────────────────────────
-- 2026-12-23 · Formatos de pregunta para estudiar de memoria
--
--   'opciones' (lo de siempre), 'tarjeta' (se destapa la respuesta y uno se
--   puntúa) y 'hueco' (frase con 1-3 marcas "____" que se escriben o destapan).
--   La respuesta sigue en preguntas.opciones:
--     tarjeta → [{"texto": "...", "correcta": true}]
--     hueco   → [{"texto": "...", "alternativas": ["..."], "correcta": true}, …] (uno por hueco)
--   «A medias» se guarda en respuestas.parcial y deja la caja de repaso igual.
--
-- Diseño: docs/superpowers/specs/2026-12-23-tarjetas-y-huecos-design.md
-- Escrita sobre las definiciones VIVAS (db/vivo/2026-12-23_vivo.sql), no sobre
-- 01_esquema.sql, que no refleja la gamificación de producción.
-- Idempotente. Vuelta atrás: 2026-12-23_formatos_tarjeta_hueco_rollback.sql
-- ─────────────────────────────────────────────────────────────────────────
BEGIN;

-- ── 1. Columnas ──────────────────────────────────────────────────────────
ALTER TABLE preguntas  ADD COLUMN IF NOT EXISTS formato text NOT NULL DEFAULT 'opciones';
ALTER TABLE respuestas ADD COLUMN IF NOT EXISTS parcial boolean NOT NULL DEFAULT false;
DO $mig$ BEGIN
    ALTER TABLE preguntas ADD CONSTRAINT preguntas_formato_check
        CHECK (formato IN ('opciones', 'tarjeta', 'hueco'));
EXCEPTION WHEN duplicate_object THEN NULL;
END $mig$;

-- ── 2. Hash de contenido con formato ─────────────────────────────────────
-- Para 'opciones' la expresión da lo mismo que antes: los hashes existentes
-- no cambian. Una tarjeta y un hueco con el mismo texto no colisionan.
DO $mig$
DECLARE v_expr text;
BEGIN
    SELECT pg_get_expr(d.adbin, d.adrelid) INTO v_expr
      FROM pg_attribute a
      JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
     WHERE a.attrelid = 'preguntas'::regclass AND a.attname = 'hash_contenido';
    IF v_expr IS NULL OR position('formato' IN v_expr) = 0 THEN
        ALTER TABLE preguntas DROP COLUMN IF EXISTS hash_contenido;
        ALTER TABLE preguntas ADD COLUMN hash_contenido text
            GENERATED ALWAYS AS (md5(lower(btrim(enunciado)) || '|' || lower(opciones::text)
                || CASE WHEN formato = 'opciones' THEN '' ELSE '|' || formato END)) STORED;
        ALTER TABLE preguntas ADD CONSTRAINT preguntas_hash_contenido_key UNIQUE (hash_contenido);
    END IF;
END $mig$;

DROP FUNCTION IF EXISTS _hash_pregunta(text, jsonb);
CREATE OR REPLACE FUNCTION _hash_pregunta(p_enunciado text, p_opciones jsonb, p_formato text DEFAULT 'opciones')
RETURNS text LANGUAGE sql IMMUTABLE AS $fn$
    SELECT md5(lower(btrim(p_enunciado)) || '|' || lower(p_opciones::text)
        || CASE WHEN COALESCE(p_formato, 'opciones') = 'opciones' THEN '' ELSE '|' || p_formato END);
$fn$;
GRANT EXECUTE ON FUNCTION _hash_pregunta(text, jsonb, text) TO aprentix, web_user;

-- ── 3. Validación y altas ────────────────────────────────────────────────
-- Respuestas según el formato. 'opciones' delega en _normalizar_opciones.
-- Cada elemento de tarjeta/hueco puede ser un texto o {texto, alternativas?}.
CREATE OR REPLACE FUNCTION _normalizar_respuestas(p_formato text, p_enunciado text, p_opciones jsonb, p_idx int DEFAULT 1)
RETURNS jsonb LANGUAGE plpgsql IMMUTABLE AS $fn$
DECLARE
    v_formato text := COALESCE(p_formato, 'opciones');
    v_huecos  int;
    v_salida  jsonb;
BEGIN
    IF v_formato = 'opciones' THEN
        RETURN _normalizar_opciones(p_opciones, p_idx);
    END IF;
    IF v_formato NOT IN ('tarjeta', 'hueco') THEN
        RAISE EXCEPTION 'pregunta_invalida'
            USING DETAIL = 'Pregunta ' || p_idx || ': formato "' || v_formato || '" desconocido (opciones, tarjeta o hueco).';
    END IF;
    IF jsonb_typeof(p_opciones) IS DISTINCT FROM 'array' OR jsonb_array_length(p_opciones) = 0 THEN
        RAISE EXCEPTION 'pregunta_invalida'
            USING DETAIL = 'Pregunta ' || p_idx || ': "opciones" debe traer la respuesta.';
    END IF;
    IF EXISTS (SELECT 1 FROM jsonb_array_elements(p_opciones) e
                WHERE btrim(COALESCE(CASE jsonb_typeof(e) WHEN 'string' THEN e #>> '{}'
                                                          WHEN 'object' THEN e->>'texto' END, '')) = '') THEN
        RAISE EXCEPTION 'pregunta_invalida'
            USING DETAIL = 'Pregunta ' || p_idx || ': cada respuesta debe ser un texto no vacío o {"texto": "..."}.';
    END IF;
    IF v_formato = 'tarjeta' AND jsonb_array_length(p_opciones) <> 1 THEN
        RAISE EXCEPTION 'pregunta_invalida'
            USING DETAIL = 'Pregunta ' || p_idx || ': una tarjeta lleva exactamente 1 respuesta.';
    END IF;
    IF v_formato = 'hueco' THEN
        SELECT count(*) INTO v_huecos FROM regexp_matches(COALESCE(p_enunciado, ''), '_{4,}', 'g');
        IF v_huecos NOT BETWEEN 1 AND 3 OR v_huecos <> jsonb_array_length(p_opciones) THEN
            RAISE EXCEPTION 'pregunta_invalida'
                USING DETAIL = 'Pregunta ' || p_idx || ': el enunciado tiene ' || v_huecos || ' huecos "____" y hay '
                               || jsonb_array_length(p_opciones) || ' respuestas (deben coincidir, de 1 a 3).';
        END IF;
    END IF;
    SELECT jsonb_agg(
             jsonb_build_object('texto', btrim(CASE jsonb_typeof(e) WHEN 'string' THEN e #>> '{}' ELSE e->>'texto' END))
             || CASE WHEN jsonb_typeof(e->'alternativas') = 'array'
                      AND EXISTS (SELECT 1 FROM jsonb_array_elements_text(e->'alternativas') a WHERE btrim(a) <> '')
                     THEN jsonb_build_object('alternativas',
                            (SELECT jsonb_agg(btrim(a)) FROM jsonb_array_elements_text(e->'alternativas') a WHERE btrim(a) <> ''))
                     ELSE '{}'::jsonb END
             || jsonb_build_object('correcta', true)
             ORDER BY i)
      INTO v_salida
      FROM jsonb_array_elements(p_opciones) WITH ORDINALITY AS x(e, i);
    RETURN v_salida;
END $fn$;
GRANT EXECUTE ON FUNCTION _normalizar_respuestas(text, text, jsonb, int) TO aprentix, web_user;

-- Igual que la versión viva, más el campo "formato" (por defecto 'opciones').
CREATE OR REPLACE FUNCTION public._normalizar_preguntas(p_preguntas jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
DECLARE
    v_preguntas jsonb := p_preguntas;
    v_preg      jsonb;
    v_opc       jsonb;
    v_formato   text;
    v_idx       int   := 0;
    v_salida    jsonb := '[]'::jsonb;
BEGIN
    IF jsonb_typeof(v_preguntas) = 'object' THEN
        v_preguntas := v_preguntas->'preguntas';
    END IF;
    IF jsonb_typeof(v_preguntas) IS DISTINCT FROM 'array'
       OR jsonb_array_length(v_preguntas) = 0 THEN
        RAISE EXCEPTION 'preguntas_invalidas'
            USING HINT = 'Se espera un array JSON no vacío de preguntas.';
    END IF;

    FOR v_preg IN SELECT * FROM jsonb_array_elements(v_preguntas) LOOP
        v_idx := v_idx + 1;
        IF jsonb_typeof(v_preg) <> 'object'
           OR btrim(COALESCE(v_preg->>'pregunta', '')) = '' THEN
            RAISE EXCEPTION 'pregunta_invalida'
                USING DETAIL = 'Pregunta ' || v_idx || ': falta el campo "pregunta".';
        END IF;
        v_formato := COALESCE(NULLIF(btrim(v_preg->>'formato'), ''), 'opciones');
        v_opc := _normalizar_respuestas(v_formato, btrim(v_preg->>'pregunta'), v_preg->'opciones', v_idx);
        v_salida := v_salida || jsonb_build_array(jsonb_build_object(
            'pregunta',    btrim(v_preg->>'pregunta'),
            'formato',     v_formato,
            'opciones',    v_opc,
            'explicacion', NULLIF(btrim(COALESCE(v_preg->>'explicacion', '')), ''),
            'etiquetas',   CASE WHEN jsonb_typeof(v_preg->'etiquetas') = 'array'
                                THEN v_preg->'etiquetas' ELSE '[]'::jsonb END
        ));
    END LOOP;
    RETURN v_salida;
END $function$;

-- Versión viva + formato. Las preguntas de opciones se insertan exactamente
-- igual que antes (sin normalizar), las de memoria con su respuesta validada.
CREATE OR REPLACE FUNCTION public.importar_test_normalizado(p_titulo text, p_descripcion text, p_preguntas jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_test uuid;
    v_preg jsonb;
    v_pid  uuid;
    v_pos  int := 0;
    v_opc  jsonb;
    v_etiq text[];
    v_formato text;
BEGIN
    IF NOT (tiene_permiso('test.crear') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    INSERT INTO tests(titulo, descripcion) VALUES (p_titulo, p_descripcion)
    RETURNING id INTO v_test;

    FOR v_preg IN SELECT * FROM jsonb_array_elements(p_preguntas) LOOP
        v_formato := COALESCE(NULLIF(btrim(v_preg->>'formato'), ''), 'opciones');
        IF v_formato <> 'opciones' THEN
            v_opc := _normalizar_respuestas(v_formato, v_preg->>'pregunta', v_preg->'opciones', v_pos + 1);
        -- Opciones: si es array de strings, las convierto a {texto,correcta}
        -- con la convención antigua "primera = correcta".
        ELSIF jsonb_typeof(v_preg->'opciones'->0) = 'string' THEN
            SELECT jsonb_agg(jsonb_build_object(
                       'texto', t,
                       'correcta', i = 1
                   ) ORDER BY i)
              INTO v_opc
              FROM jsonb_array_elements_text(v_preg->'opciones')
                   WITH ORDINALITY AS x(t, i);
        ELSE
            v_opc := v_preg->'opciones';
        END IF;

        v_etiq := COALESCE(
            ARRAY(SELECT jsonb_array_elements_text(v_preg->'etiquetas')),
            ARRAY[]::text[]
        );

        INSERT INTO preguntas(enunciado, opciones, explicacion, etiquetas, formato)
        VALUES (
            v_preg->>'pregunta',
            v_opc,
            NULLIF(v_preg->>'explicacion',''),
            v_etiq,
            v_formato
        )
        ON CONFLICT (hash_contenido) DO UPDATE
            SET enunciado = EXCLUDED.enunciado
        RETURNING id INTO v_pid;

        v_pos := v_pos + 1;
        INSERT INTO test_preguntas(test_id, pregunta_id, posicion)
        VALUES (v_test, v_pid, v_pos);
    END LOOP;

    RETURN v_test;
END $function$;

-- Versión viva; las preguntas de tarjeta/hueco se validan con
-- _normalizar_respuestas y las de opciones exactamente igual que antes.
CREATE OR REPLACE FUNCTION public.subir_test_a_oposicion(p_oposicion_id uuid, p_titulo text, p_descripcion text, p_preguntas jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_titulo    text  := btrim(COALESCE(p_titulo, ''));
    v_preguntas jsonb := p_preguntas;
    v_preg      jsonb;
    v_opc       jsonb;
    v_idx       int   := 0;
    v_test      uuid;
    v_formato   text;
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;

    IF v_titulo = '' THEN
        RAISE EXCEPTION 'titulo_obligatorio'
            USING HINT = 'Indica el nombre del test.';
    END IF;

    IF p_oposicion_id IS NULL
       OR NOT EXISTS (SELECT 1 FROM oposiciones WHERE id = p_oposicion_id) THEN
        RAISE EXCEPTION 'oposicion_no_encontrada'
            USING HINT = 'Lista las oposiciones con /rpc/listar_oposiciones_admin.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM   tests t
        JOIN   test_oposiciones tox ON tox.test_id = t.id
        WHERE  tox.oposicion_id = p_oposicion_id
          AND  lower(btrim(t.titulo)) = lower(v_titulo)
    ) THEN
        RAISE EXCEPTION 'test_duplicado'
            USING HINT = 'Ya existe un test con ese nombre en la oposición.';
    END IF;

    -- Se acepta tanto el array de preguntas como el objeto exportado por
    -- `descargar_test` ({titulo, descripcion, preguntas: [...]}).
    IF jsonb_typeof(v_preguntas) = 'object' THEN
        v_preguntas := v_preguntas->'preguntas';
    END IF;
    IF jsonb_typeof(v_preguntas) IS DISTINCT FROM 'array'
       OR jsonb_array_length(v_preguntas) = 0 THEN
        RAISE EXCEPTION 'preguntas_invalidas'
            USING HINT = 'Se espera un array JSON no vacío de preguntas.';
    END IF;

    -- Validación pregunta a pregunta. Dos formatos de opciones:
    --   ["correcta", "otra", ...]                      (la primera es la correcta)
    --   [{"texto": "...", "correcta": true|false}, ...] (al menos una correcta)
    -- Tarjetas y huecos ("formato"): ver _normalizar_respuestas.
    FOR v_preg IN SELECT * FROM jsonb_array_elements(v_preguntas) LOOP
        v_idx := v_idx + 1;

        IF jsonb_typeof(v_preg) <> 'object'
           OR btrim(COALESCE(v_preg->>'pregunta', '')) = '' THEN
            RAISE EXCEPTION 'pregunta_invalida'
                USING DETAIL = 'Pregunta ' || v_idx || ': falta el campo "pregunta".';
        END IF;

        v_formato := COALESCE(NULLIF(btrim(v_preg->>'formato'), ''), 'opciones');
        IF v_formato <> 'opciones' THEN
            PERFORM _normalizar_respuestas(v_formato, v_preg->>'pregunta', v_preg->'opciones', v_idx);
            CONTINUE;
        END IF;

        v_opc := v_preg->'opciones';
        IF jsonb_typeof(v_opc) IS DISTINCT FROM 'array'
           OR jsonb_array_length(v_opc) < 2 THEN
            RAISE EXCEPTION 'pregunta_invalida'
                USING DETAIL = 'Pregunta ' || v_idx || ': "opciones" debe ser un array de al menos 2 elementos.';
        END IF;

        IF jsonb_typeof(v_opc->0) = 'string' THEN
            IF EXISTS (
                SELECT 1 FROM jsonb_array_elements(v_opc) e
                WHERE jsonb_typeof(e) <> 'string' OR btrim(e #>> '{}') = ''
            ) THEN
                RAISE EXCEPTION 'pregunta_invalida'
                    USING DETAIL = 'Pregunta ' || v_idx || ': todas las opciones deben ser textos no vacíos.';
            END IF;
        ELSE
            IF EXISTS (
                SELECT 1 FROM jsonb_array_elements(v_opc) e
                WHERE jsonb_typeof(e) <> 'object'
                   OR btrim(COALESCE(e->>'texto', '')) = ''
                   OR jsonb_typeof(e->'correcta') IS DISTINCT FROM 'boolean'
            ) THEN
                RAISE EXCEPTION 'pregunta_invalida'
                    USING DETAIL = 'Pregunta ' || v_idx || ': cada opción debe ser {"texto": "...", "correcta": true|false}.';
            END IF;
            IF NOT EXISTS (
                SELECT 1 FROM jsonb_array_elements(v_opc) e
                WHERE (e->>'correcta')::boolean
            ) THEN
                RAISE EXCEPTION 'pregunta_invalida'
                    USING DETAIL = 'Pregunta ' || v_idx || ': ninguna opción está marcada como correcta.';
            END IF;
        END IF;
    END LOOP;

    v_test := importar_test_normalizado(
        v_titulo, NULLIF(btrim(COALESCE(p_descripcion, '')), ''), v_preguntas
    );

    UPDATE tests SET autor_id = jwt_usuario_id() WHERE id = v_test;

    INSERT INTO test_oposiciones(test_id, oposicion_id)
    VALUES (v_test, p_oposicion_id)
    ON CONFLICT DO NOTHING;

    RETURN jsonb_build_object(
        'id',            v_test,
        'titulo',        v_titulo,
        'descripcion',   NULLIF(btrim(COALESCE(p_descripcion, '')), ''),
        'oposicion_id',  p_oposicion_id,
        'num_preguntas', jsonb_array_length(v_preguntas)
    );
END $function$;

-- Versión viva + formato en el hash, en la corrección y en el alta.
CREATE OR REPLACE FUNCTION public.reemplazar_preguntas_test(p_test_id uuid, p_preguntas jsonb, p_borrar_huerfanas boolean DEFAULT true)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_nuevas_preg jsonb;
    v_preg        jsonb;
    v_hash        text;
    v_pid         uuid;
    v_antes       uuid[];
    v_despues     uuid[] := '{}';
    v_compartida  boolean;
    v_etiq        text[];
    n_reutilizadas int := 0; n_corregidas int := 0; n_nuevas int := 0;
    n_explicaciones int := 0; n_expl_compartidas int := 0; n_repetidas int := 0;
    n_retiradas int := 0; n_borradas int := 0;
    v_mismo_orden boolean;
BEGIN
    IF NOT _puede_editar_tests() THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    IF NOT EXISTS (SELECT 1 FROM tests WHERE id = p_test_id) THEN
        RAISE EXCEPTION 'test_no_encontrado';
    END IF;
    v_nuevas_preg := _normalizar_preguntas(p_preguntas);

    SELECT COALESCE(array_agg(pregunta_id ORDER BY posicion), '{}') INTO v_antes
      FROM test_preguntas WHERE test_id = p_test_id;

    FOR v_preg IN SELECT * FROM jsonb_array_elements(v_nuevas_preg) LOOP
        v_hash := _hash_pregunta(v_preg->>'pregunta', v_preg->'opciones', v_preg->>'formato');
        v_etiq := ARRAY(SELECT jsonb_array_elements_text(v_preg->'etiquetas'));
        v_pid  := NULL;

        SELECT id INTO v_pid FROM preguntas WHERE hash_contenido = v_hash;
        IF v_pid IS NOT NULL THEN
            n_reutilizadas := n_reutilizadas + 1;
            IF (SELECT explicacion FROM preguntas WHERE id = v_pid)
               IS DISTINCT FROM (v_preg->>'explicacion') THEN
                v_compartida := EXISTS (SELECT 1 FROM test_preguntas
                                         WHERE pregunta_id = v_pid AND test_id <> p_test_id);
                IF v_compartida THEN
                    n_expl_compartidas := n_expl_compartidas + 1;
                ELSE
                    UPDATE preguntas SET explicacion = v_preg->>'explicacion', actualizado_en = now()
                     WHERE id = v_pid;
                    n_explicaciones := n_explicaciones + 1;
                END IF;
            END IF;
        ELSE
            -- ¿Una pregunta del test con el mismo enunciado, solo de este test?
            SELECT p.id INTO v_pid
              FROM preguntas p
             WHERE p.id = ANY(v_antes)
               AND NOT (p.id = ANY(v_despues))
               AND lower(btrim(p.enunciado)) = lower(btrim(v_preg->>'pregunta'))
               AND NOT EXISTS (SELECT 1 FROM test_preguntas tp
                                WHERE tp.pregunta_id = p.id AND tp.test_id <> p_test_id)
             LIMIT 1;
            IF v_pid IS NOT NULL THEN
                UPDATE preguntas
                   SET enunciado = v_preg->>'pregunta',
                       opciones = v_preg->'opciones',
                       formato = v_preg->>'formato',
                       explicacion = v_preg->>'explicacion',
                       etiquetas = (SELECT ARRAY(SELECT DISTINCT unnest(etiquetas || v_etiq))),
                       actualizado_en = now()
                 WHERE id = v_pid;
                n_corregidas := n_corregidas + 1;
            ELSE
                INSERT INTO preguntas(enunciado, opciones, formato, explicacion, etiquetas, autor_id)
                VALUES (v_preg->>'pregunta', v_preg->'opciones', v_preg->>'formato', v_preg->>'explicacion',
                        v_etiq, jwt_usuario_id())
                RETURNING id INTO v_pid;
                n_nuevas := n_nuevas + 1;
            END IF;
        END IF;

        IF v_pid = ANY(v_despues) THEN
            n_repetidas := n_repetidas + 1;   -- la misma pregunta dos veces en el fichero
        ELSE
            v_despues := v_despues || v_pid;
        END IF;
    END LOOP;

    v_mismo_orden := v_antes = v_despues;
    IF NOT v_mismo_orden THEN
        DELETE FROM test_preguntas WHERE test_id = p_test_id;
        INSERT INTO test_preguntas(test_id, pregunta_id, posicion)
        SELECT p_test_id, pid, pos FROM unnest(v_despues) WITH ORDINALITY AS x(pid, pos);
    END IF;

    SELECT count(*) INTO n_retiradas FROM unnest(v_antes) a WHERE NOT (a = ANY(v_despues));
    IF p_borrar_huerfanas AND n_retiradas > 0 THEN
        WITH borradas AS (
            DELETE FROM preguntas p
             WHERE p.id = ANY(v_antes) AND NOT (p.id = ANY(v_despues))
               AND NOT EXISTS (SELECT 1 FROM test_preguntas tp WHERE tp.pregunta_id = p.id)
            RETURNING 1
        ) SELECT count(*) INTO n_borradas FROM borradas;
    END IF;

    RETURN jsonb_build_object(
        'id',                         p_test_id,
        'num_preguntas',              cardinality(v_despues),
        'sin_cambios',                v_mismo_orden AND n_corregidas = 0 AND n_explicaciones = 0,
        'reutilizadas',               n_reutilizadas,
        'corregidas',                 n_corregidas,
        'nuevas',                     n_nuevas,
        'explicaciones_actualizadas', n_explicaciones,
        'explicaciones_compartidas',  n_expl_compartidas,
        'repetidas_en_el_fichero',    n_repetidas,
        'retiradas',                  n_retiradas,
        'borradas',                   n_borradas
    );
END $function$;

-- Versión viva; las respuestas se validan con el formato de la fila (que no
-- se edita) y, en huecos, contra el enunciado final.
CREATE OR REPLACE FUNCTION public.editar_pregunta(p_pregunta_id uuid, p_enunciado text DEFAULT NULL::text, p_opciones jsonb DEFAULT NULL::jsonb, p_explicacion text DEFAULT NULL::text, p_etiquetas text[] DEFAULT NULL::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_enun text;
    v_opc  jsonb;
    v_formato text;
BEGIN
    IF NOT (es_admin() OR tiene_permiso('pregunta.editar')) THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    SELECT enunciado, opciones, formato INTO v_enun, v_opc, v_formato FROM preguntas WHERE id = p_pregunta_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'pregunta_no_encontrada'; END IF;
    IF p_enunciado IS NOT NULL THEN
        IF btrim(p_enunciado) = '' THEN
            RAISE EXCEPTION 'pregunta_invalida' USING DETAIL = 'El enunciado no puede quedar vacío.';
        END IF;
        v_enun := btrim(p_enunciado);
    END IF;
    IF p_opciones IS NOT NULL OR (v_formato = 'hueco' AND p_enunciado IS NOT NULL) THEN
        v_opc := _normalizar_respuestas(v_formato, v_enun, COALESCE(p_opciones, v_opc), 1);
    END IF;
    IF EXISTS (SELECT 1 FROM preguntas WHERE hash_contenido = _hash_pregunta(v_enun, v_opc, v_formato)
                                         AND id <> p_pregunta_id) THEN
        RAISE EXCEPTION 'pregunta_duplicada'
            USING HINT = 'Ya existe otra pregunta con el mismo enunciado y las mismas opciones.';
    END IF;
    UPDATE preguntas
       SET enunciado   = v_enun,
           opciones    = v_opc,
           explicacion = CASE WHEN p_explicacion IS NULL THEN explicacion
                              ELSE NULLIF(btrim(p_explicacion), '') END,
           etiquetas   = COALESCE(p_etiquetas, etiquetas),
           actualizado_en = now()
     WHERE id = p_pregunta_id;
    RETURN (
        SELECT jsonb_build_object(
            'id', p.id, 'pregunta', p.enunciado, 'formato', p.formato, 'opciones', p.opciones,
            'explicacion', p.explicacion, 'etiquetas', p.etiquetas,
            'tests', COALESCE((SELECT jsonb_agg(jsonb_build_object('id', t.id, 'titulo', t.titulo))
                                 FROM test_preguntas tp JOIN tests t ON t.id = tp.test_id
                                WHERE tp.pregunta_id = p.id), '[]'::jsonb))
          FROM preguntas p WHERE p.id = p_pregunta_id);
END $function$;

COMMIT;
NOTIFY pgrst, 'reload schema';
