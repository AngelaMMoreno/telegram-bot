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

-- ── 4. Lo que recibe la app: formato (y alternativas de los huecos) ─────
-- Versiones vivas con dos añadidos por pregunta: 'formato' y, en cada
-- opción, 'alternativas' (formas aceptadas de un hueco; [] si no hay).
CREATE OR REPLACE FUNCTION public.obtener_preguntas_test(p_test_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'quiz', jsonb_build_object(
            'id',    t.id,
            'title', t.titulo
        ),
        'questions', COALESCE(jsonb_agg(
            jsonb_build_object(
                'id',          p.id,
                'text',        p.enunciado,
                'options',     (
                    SELECT jsonb_agg(jsonb_build_object(
                        'text', o.opt->>'texto',
                        'isCorrect', COALESCE((o.opt->>'correcta')::boolean,
                                              o.idx = 1),
                        'alternativas', COALESCE(o.opt->'alternativas', '[]'::jsonb)
                    ) ORDER BY o.idx)
                    FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
                ),
                'formato', p.formato,
                'explicacion', p.explicacion,
                'etiquetas',   p.etiquetas
            ) ORDER BY tp.posicion
        ), '[]'::jsonb)
    )
    FROM tests t
    LEFT JOIN test_preguntas tp ON tp.test_id = t.id
    LEFT JOIN preguntas p ON p.id = tp.pregunta_id
    WHERE t.id = p_test_id
    GROUP BY t.id, t.titulo;
$function$;

CREATE OR REPLACE FUNCTION public.mis_fallos()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'questions', COALESCE(jsonb_agg(
            jsonb_build_object(
                'id', p.id,
                'text', p.enunciado,
                'options', (
                    SELECT jsonb_agg(jsonb_build_object(
                        'text', o.opt->>'texto',
                        'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1),
                        'alternativas', COALESCE(o.opt->'alternativas', '[]'::jsonb)
                    ) ORDER BY o.idx)
                    FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
                ),
                'formato', p.formato,
                'explicacion', p.explicacion,
                'etiquetas',   p.etiquetas,
                'veces_fallada', m.contador
            ) ORDER BY m.actualizado_en DESC
        ), '[]'::jsonb)
    )
    FROM marcadores m
    JOIN preguntas p ON p.id = m.pregunta_id
    WHERE m.usuario_id = jwt_usuario_id() AND m.tipo = 'fallo';
$function$;

CREATE OR REPLACE FUNCTION public.mis_favoritas()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'questions', COALESCE(jsonb_agg(
            jsonb_build_object(
                'id', p.id,
                'text', p.enunciado,
                'options', (
                    SELECT jsonb_agg(jsonb_build_object(
                        'text', o.opt->>'texto',
                        'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1),
                        'alternativas', COALESCE(o.opt->'alternativas', '[]'::jsonb)
                    ) ORDER BY o.idx)
                    FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
                ),
                'formato', p.formato,
                'explicacion', p.explicacion,
                'etiquetas',   p.etiquetas
            ) ORDER BY m.actualizado_en DESC
        ), '[]'::jsonb)
    )
    FROM marcadores m
    JOIN preguntas p ON p.id = m.pregunta_id
    WHERE m.usuario_id = jwt_usuario_id() AND m.tipo = 'favorita';
$function$;

CREATE OR REPLACE FUNCTION public.mis_favoritas_agrupadas()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'questions', COALESCE(jsonb_agg(
            jsonb_build_object(
                'id', p.id,
                'text', p.enunciado,
                'options', (
                    SELECT jsonb_agg(jsonb_build_object(
                        'text', o.opt->>'texto',
                        'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1),
                        'alternativas', COALESCE(o.opt->'alternativas', '[]'::jsonb)
                    ) ORDER BY o.idx)
                    FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
                ),
                'formato', p.formato,
                'explicacion', p.explicacion,
                'quiz_title',  COALESCE((
                    SELECT t.titulo FROM test_preguntas tp
                    JOIN tests t ON t.id = tp.test_id
                    WHERE tp.pregunta_id = p.id
                    ORDER BY t.creado_en LIMIT 1
                ), '(sin test)')
            ) ORDER BY 1
        ), '[]'::jsonb)
    )
    FROM marcadores m
    JOIN preguntas p ON p.id = m.pregunta_id
    WHERE m.usuario_id = jwt_usuario_id() AND m.tipo = 'favorita';
$function$;

CREATE OR REPLACE FUNCTION public.preguntas_de_tests(p_test_ids uuid[])
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'questions', COALESCE(jsonb_agg(jsonb_build_object(
            'id',          p.id,
            'text',        p.enunciado,
            'options',     (
                SELECT jsonb_agg(jsonb_build_object(
                    'text', o.opt->>'texto',
                    'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1),
                        'alternativas', COALESCE(o.opt->'alternativas', '[]'::jsonb)
                ) ORDER BY o.idx)
                FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
            ),
            'formato', p.formato,
                'explicacion', p.explicacion,
            'etiquetas',   p.etiquetas,
            'quiz_title',  (
                SELECT t.titulo FROM test_preguntas tp2
                JOIN tests t ON t.id = tp2.test_id
                WHERE tp2.pregunta_id = p.id
                ORDER BY t.creado_en LIMIT 1
            )
        )), '[]'::jsonb)
    )
    FROM (
        SELECT DISTINCT tp.pregunta_id FROM test_preguntas tp
        WHERE tp.test_id = ANY(p_test_ids)
    ) ids
    JOIN preguntas p ON p.id = ids.pregunta_id;
$function$;

CREATE OR REPLACE FUNCTION public.preguntas_repaso_test(p_test_id uuid, p_n integer DEFAULT 20, p_adelantar boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_uid    uuid := jwt_usuario_id();
    v_ritmo  text := ritmo_repaso_usuario(v_uid);
    v_titulo text;
    v_qs     jsonb;
BEGIN
    SELECT titulo INTO v_titulo FROM tests WHERE id = p_test_id;

    WITH pool AS (
        SELECT r.pregunta_id,
               r.caja,
               r.ultima_en + intervalo_repaso(r.caja, v_ritmo) AS proximo_repaso
        FROM repasos r
        JOIN test_preguntas tp ON tp.pregunta_id = r.pregunta_id
        WHERE tp.test_id = p_test_id
          AND r.usuario_id = v_uid
    ), filtro AS (
        SELECT * FROM pool
        WHERE p_adelantar OR proximo_repaso <= now()
        ORDER BY proximo_repaso ASC
        LIMIT GREATEST(p_n, 0)
    )
    SELECT COALESCE(jsonb_agg(
        jsonb_build_object(
            'id',   p.id,
            'text', p.enunciado,
            'options', (
                SELECT jsonb_agg(jsonb_build_object(
                    'text',      o.opt->>'texto',
                    'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1),
                        'alternativas', COALESCE(o.opt->'alternativas', '[]'::jsonb)
                ) ORDER BY o.idx)
                FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
            ),
            'formato', p.formato,
                'explicacion', p.explicacion,
            'etiquetas',   p.etiquetas,
            'caja',        filtro.caja
        ) ORDER BY filtro.proximo_repaso ASC
    ), '[]'::jsonb)
    INTO v_qs
    FROM filtro
    JOIN preguntas p ON p.id = filtro.pregunta_id;

    RETURN jsonb_build_object(
        'quiz',       jsonb_build_object('id', p_test_id, 'title', v_titulo),
        'questions',  v_qs,
        'adelantada', p_adelantar
    );
END $function$;

CREATE OR REPLACE FUNCTION public.preguntas_repaso_global(p_n integer DEFAULT 20, p_adelantar boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_uid   uuid := jwt_usuario_id();
    v_ritmo text := ritmo_repaso_usuario(v_uid);
    v_qs    jsonb;
BEGIN
    WITH pool AS (
        SELECT r.pregunta_id,
               r.caja,
               r.ultima_en + intervalo_repaso(r.caja, v_ritmo) AS proximo_repaso
        FROM repasos r
        WHERE r.usuario_id = v_uid
          AND EXISTS (
            SELECT 1 FROM test_preguntas tp
            JOIN intentos i ON i.test_id = tp.test_id
            WHERE tp.pregunta_id = r.pregunta_id
              AND i.usuario_id = r.usuario_id
          )
    ), filtro AS (
        SELECT * FROM pool
        WHERE p_adelantar OR proximo_repaso <= now()
        ORDER BY proximo_repaso ASC
        LIMIT GREATEST(p_n, 0)
    )
    SELECT COALESCE(jsonb_agg(
        jsonb_build_object(
            'id',   p.id,
            'text', p.enunciado,
            'options', (
                SELECT jsonb_agg(jsonb_build_object(
                    'text',      o.opt->>'texto',
                    'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1),
                        'alternativas', COALESCE(o.opt->'alternativas', '[]'::jsonb)
                ) ORDER BY o.idx)
                FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
            ),
            'formato', p.formato,
                'explicacion', p.explicacion,
            'etiquetas',   p.etiquetas,
            'caja',        filtro.caja
        ) ORDER BY filtro.proximo_repaso ASC
    ), '[]'::jsonb)
    INTO v_qs
    FROM filtro
    JOIN preguntas p ON p.id = filtro.pregunta_id;

    RETURN jsonb_build_object(
        'questions',  v_qs,
        'adelantada', p_adelantar
    );
END $function$;

CREATE OR REPLACE FUNCTION public.descargar_test(p_test_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'titulo',      t.titulo,
        'descripcion', t.descripcion,
        'preguntas',   (
            SELECT jsonb_agg(jsonb_build_object(
                'pregunta',    p.enunciado,
                'opciones',    p.opciones,
                'formato', p.formato,
                'explicacion', p.explicacion,
                'etiquetas',   p.etiquetas
            ) ORDER BY tp.posicion)
            FROM test_preguntas tp
            JOIN preguntas p ON p.id = tp.pregunta_id
            WHERE tp.test_id = t.id
        )
    )
    FROM tests t WHERE t.id = p_test_id;
$function$;

CREATE OR REPLACE FUNCTION public.obtener_test(p_test_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM tests WHERE id = p_test_id) THEN
        RAISE EXCEPTION 'test_no_encontrado';
    END IF;
    IF NOT _puede_ver_test(p_test_id) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    RETURN (
        SELECT jsonb_build_object(
            'id',            t.id,
            'titulo',        t.titulo,
            'descripcion',   t.descripcion,
            'tipo',          t.tipo,
            'publico',       t.publico,
            'creado_en',     t.creado_en,
            'oposiciones',   COALESCE((
                SELECT jsonb_agg(jsonb_build_object('id', o.id, 'nombre', o.nombre) ORDER BY o.nombre)
                  FROM test_oposiciones tox JOIN oposiciones o ON o.id = tox.oposicion_id
                 WHERE tox.test_id = t.id), '[]'::jsonb),
            'num_preguntas', (SELECT count(*) FROM test_preguntas WHERE test_id = t.id),
            'preguntas',     COALESCE((
                SELECT jsonb_agg(jsonb_build_object(
                    'id',          p.id,
                    'posicion',    tp.posicion,
                    'pregunta',    p.enunciado,
                    'opciones',    p.opciones,
                    'formato', p.formato,
                'explicacion', p.explicacion,
                    'etiquetas',   p.etiquetas,
                    -- en cuántos tests más está: editarla los cambia todos
                    'otros_tests', (SELECT count(*) FROM test_preguntas tp2
                                     WHERE tp2.pregunta_id = p.id AND tp2.test_id <> t.id)
                ) ORDER BY tp.posicion)
                  FROM test_preguntas tp JOIN preguntas p ON p.id = tp.pregunta_id
                 WHERE tp.test_id = t.id), '[]'::jsonb)
        )
        FROM tests t WHERE t.id = p_test_id
    );
END $function$;

CREATE OR REPLACE FUNCTION public.reanudar_intento(p_intento_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_int  intentos;
    v_pend jsonb;
    v_corr int;
    v_wrong int;
    v_tot_efectivo int;
    v_mem  int;
BEGIN
    SELECT * INTO v_int FROM intentos WHERE id = p_intento_id;
    IF v_int.id IS NULL OR v_int.usuario_id <> jwt_usuario_id() THEN
        RAISE EXCEPTION 'intento_invalido';
    END IF;

    DELETE FROM marcadores m
    USING respuestas r, preguntas p
    WHERE r.intento_id = p_intento_id
      AND p.id = r.pregunta_id
      AND p.actualizado_en > r.respondida_en
      AND NOT r.correcta
      AND m.usuario_id = v_int.usuario_id
      AND m.tipo = 'fallo'
      AND m.pregunta_id = r.pregunta_id;

    DELETE FROM respuestas r
    USING preguntas p
    WHERE r.intento_id = p_intento_id
      AND p.id = r.pregunta_id
      AND p.actualizado_en > r.respondida_en;

    -- Aciertos y fallos solo de preguntas de opciones (cuentan en la nota);
    -- las de tarjeta/hueco respondidas van en 'memoria_previas'.
    SELECT
        count(*) FILTER (WHERE r.correcta AND p.formato = 'opciones'),
        count(*) FILTER (WHERE NOT r.correcta AND p.formato = 'opciones'),
        count(*) FILTER (WHERE p.formato <> 'opciones')
      INTO v_corr, v_wrong, v_mem
      FROM respuestas r
      JOIN preguntas p ON p.id = r.pregunta_id
     WHERE r.intento_id = p_intento_id;

    WITH pendientes AS (
        SELECT u.qid, u.ord
        FROM unnest(v_int.question_ids) WITH ORDINALITY AS u(qid, ord)
        JOIN preguntas p ON p.id = u.qid
        WHERE u.qid NOT IN (
            SELECT pregunta_id FROM respuestas WHERE intento_id = p_intento_id
        )
        ORDER BY u.ord
    )
    SELECT COALESCE(jsonb_agg(
        jsonb_build_object(
            'id', p.id,
            'text', p.enunciado,
            'options', (
                SELECT jsonb_agg(jsonb_build_object(
                    'text', o.opt->>'texto',
                    'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1),
                        'alternativas', COALESCE(o.opt->'alternativas', '[]'::jsonb)
                ) ORDER BY o.idx)
                FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
            ),
            'formato', p.formato,
                'explicacion', p.explicacion,
            'etiquetas', p.etiquetas
        ) ORDER BY pe.ord
    ), '[]'::jsonb)
    INTO v_pend
    FROM pendientes pe
    JOIN preguntas p ON p.id = pe.qid;

    v_tot_efectivo := COALESCE(jsonb_array_length(v_pend), 0) + v_corr + v_wrong + v_mem;

    RETURN jsonb_build_object(
        'attempt_id',     v_int.id,
        'attempt_type',   v_int.tipo,
        'quiz_id',        v_int.test_id,
        'nombre',         v_int.nombre,
        'questions',      v_pend,
        'correct',        v_corr,
        'wrong',          v_wrong,
        'respondidas',    v_corr + v_wrong + v_mem,
        'memoria_previas', v_mem,
        'total_efectivo', v_tot_efectivo
    );
END $function$;

-- ── 5. Selectores: temáticos y simulacros solo con preguntas de opciones ─
CREATE OR REPLACE FUNCTION public.generar_test_tematico(p_etiqueta text, p_n integer DEFAULT 20)
 RETURNS uuid
 LANGUAGE plpgsql
AS $function$
DECLARE v_test uuid;
BEGIN
    IF jwt_usuario_id() IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;

    INSERT INTO tests(titulo, tipo, autor_id)
    VALUES ('Etiqueta: ' || p_etiqueta, 'tematico', jwt_usuario_id())
    RETURNING id INTO v_test;

    INSERT INTO test_preguntas(test_id, pregunta_id, posicion)
    SELECT v_test, id, row_number() OVER (ORDER BY random())
    FROM preguntas
    WHERE p_etiqueta = ANY(etiquetas)
      AND formato = 'opciones'
    LIMIT p_n;

    RETURN v_test;
END $function$;

CREATE OR REPLACE FUNCTION public.crear_test_tematico_multi(p_etiquetas text[], p_n integer DEFAULT 20, p_titulo text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_test       uuid;
    v_titulo     text;
    v_expandidas text[];
    v_n_real     int;
BEGIN
    IF jwt_usuario_id() IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;
    IF p_etiquetas IS NULL OR cardinality(p_etiquetas) = 0 THEN
        RAISE EXCEPTION 'etiquetas_vacias';
    END IF;
    IF p_n IS NULL OR p_n < 1 THEN p_n := 20; END IF;

    -- Une la expansión jerárquica de cada etiqueta (incluye descendientes).
    SELECT COALESCE(array_agg(DISTINCT e), '{}'::text[]) INTO v_expandidas
      FROM unnest(p_etiquetas) AS t
           CROSS JOIN LATERAL unnest(etiqueta_y_descendientes(t)) AS e;

    v_titulo := COALESCE(
        NULLIF(btrim(p_titulo), ''),
        'Test temático: ' || array_to_string(p_etiquetas, ', ')
    );

    INSERT INTO tests(titulo, tipo, autor_id)
    VALUES (v_titulo, 'tematico', jwt_usuario_id())
    RETURNING id INTO v_test;

    -- Selecciona N preguntas dando prioridad a las menos vistas por el usuario.
    -- random() rompe los empates dentro de un mismo nivel de "visto".
    WITH candidatas AS (
        SELECT p.id,
               (SELECT count(*) FROM respuestas r
                  JOIN intentos i ON i.id = r.intento_id
                 WHERE r.pregunta_id = p.id
                   AND i.usuario_id = jwt_usuario_id()) AS veces_vista
          FROM preguntas p
         WHERE p.etiquetas && v_expandidas
           AND p.formato = 'opciones'
    ),
    elegidas AS (
        SELECT id, row_number() OVER (ORDER BY veces_vista ASC, random()) AS pos
          FROM candidatas
         LIMIT p_n
    )
    INSERT INTO test_preguntas(test_id, pregunta_id, posicion)
    SELECT v_test, id, pos FROM elegidas;

    GET DIAGNOSTICS v_n_real = ROW_COUNT;
    IF v_n_real = 0 THEN
        -- Limpia el test vacío y avisa.
        DELETE FROM tests WHERE id = v_test;
        RAISE EXCEPTION 'sin_preguntas_para_etiquetas';
    END IF;

    RETURN v_test;
END $function$;

CREATE OR REPLACE FUNCTION public.crear_simulacro(p_titulo text, p_test_id uuid, p_nota_corte numeric, p_escala_maxima numeric)
 RETURNS uuid
 LANGUAGE plpgsql
AS $function$
DECLARE v_id uuid;
BEGIN
    IF NOT (tiene_permiso('test.crear') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;
    -- Los simulacros puntúan con penalización: no admiten tarjetas ni huecos.
    IF EXISTS (SELECT 1 FROM test_preguntas tp JOIN preguntas p ON p.id = tp.pregunta_id
                WHERE tp.test_id = p_test_id AND p.formato <> 'opciones') THEN
        RAISE EXCEPTION 'test_no_apto_simulacro'
            USING HINT = 'Un simulacro solo puede tener preguntas de opciones.';
    END IF;
    -- Marca el test indicado como simulacro y guarda nota_corte/escala_maxima.
    UPDATE tests
       SET tipo = 'simulacro',
           titulo = COALESCE(NULLIF(p_titulo,''), titulo),
           nota_corte = p_nota_corte,
           escala_maxima = p_escala_maxima
     WHERE id = p_test_id
     RETURNING id INTO v_id;
    IF v_id IS NULL THEN
        RAISE EXCEPTION 'test_no_encontrado';
    END IF;
    RETURN v_id;
END $function$;


-- ── 6. Respuestas: «a medias», sin gamificación en memoria, estadísticas ─
-- Cambia la firma de registrar_respuesta (nuevo p_parcial): se borra la
-- antigua y se vuelven a dar los permisos que tenía.
DROP FUNCTION IF EXISTS registrar_respuesta(uuid, uuid, text, boolean, boolean);
CREATE OR REPLACE FUNCTION public.registrar_respuesta(p_intento_id uuid, p_pregunta_id uuid, p_texto text, p_correcta boolean, p_adelantada boolean DEFAULT false, p_parcial boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_uid       uuid := jwt_usuario_id();
    v_ritmo     text;
    v_caja_new  int;
    v_caja_prev int;
    v_intv      interval;
    v_era_fallo boolean;
    v_es_repaso boolean;
    v_logros    jsonb;
    v_parcial   boolean := COALESCE(p_parcial, false);
    v_memoria   boolean;
BEGIN
    -- Tarjetas y huecos: misma caja de repaso, pero sin XP, logros ni retos.
    SELECT formato <> 'opciones' INTO v_memoria FROM preguntas WHERE id = p_pregunta_id;
    v_memoria := COALESCE(v_memoria, false);

    INSERT INTO respuestas(intento_id, pregunta_id, opcion_elegida, correcta, parcial)
    VALUES (p_intento_id, p_pregunta_id, p_texto, p_correcta AND NOT v_parcial, v_parcial);

    SELECT true INTO v_era_fallo
      FROM marcadores
     WHERE usuario_id = v_uid AND tipo = 'fallo' AND pregunta_id = p_pregunta_id;
    v_era_fallo := COALESCE(v_era_fallo, false);

    SELECT caja INTO v_caja_prev
      FROM repasos WHERE usuario_id = v_uid AND pregunta_id = p_pregunta_id;
    v_es_repaso := v_caja_prev IS NOT NULL;

    IF v_parcial THEN
        NULL;   -- «A medias»: el marcador de fallo se queda como estaba.
    ELSIF NOT p_correcta THEN
        INSERT INTO marcadores(usuario_id, tipo, pregunta_id, contador, actualizado_en)
        VALUES (v_uid, 'fallo', p_pregunta_id, 1, now())
        ON CONFLICT (usuario_id, tipo, COALESCE(pregunta_id, test_id))
        DO UPDATE SET contador = marcadores.contador + 1,
                       actualizado_en = now();
    ELSE
        DELETE FROM marcadores
         WHERE usuario_id = v_uid
           AND tipo = 'fallo'
           AND pregunta_id = p_pregunta_id;
    END IF;

    v_ritmo := ritmo_repaso_usuario(v_uid);

    IF v_parcial THEN
        -- «A medias»: la caja no cambia (nueva → caja 1) y vuelve a contar desde ahora.
        v_caja_new := COALESCE(v_caja_prev, 1);
        INSERT INTO repasos(usuario_id, pregunta_id, caja, aciertos, fallos, ultima_en)
        VALUES (v_uid, p_pregunta_id, 1, 0, 0, now())
        ON CONFLICT (usuario_id, pregunta_id) DO UPDATE
            SET ultima_en = now();

    ELSIF p_correcta AND p_adelantada THEN
        v_caja_new := COALESCE(v_caja_prev, 1);
        INSERT INTO repasos(usuario_id, pregunta_id, caja, aciertos, fallos, ultima_en)
        VALUES (v_uid, p_pregunta_id, 2, 1, 0, now())
        ON CONFLICT (usuario_id, pregunta_id) DO UPDATE
            SET aciertos = repasos.aciertos + 1;

    ELSIF p_correcta THEN
        v_caja_new := LEAST(COALESCE(v_caja_prev, 1) + 1, 7);
        IF v_caja_prev IS NULL THEN v_caja_new := 2; END IF;

        INSERT INTO repasos(usuario_id, pregunta_id, caja, aciertos, fallos, ultima_en)
        VALUES (v_uid, p_pregunta_id, v_caja_new, 1, 0, now())
        ON CONFLICT (usuario_id, pregunta_id) DO UPDATE
            SET caja      = v_caja_new,
                aciertos  = repasos.aciertos + 1,
                ultima_en = now();

    ELSE
        v_caja_new := GREATEST(COALESCE(v_caja_prev, 1) - 2, 1);
        v_intv := intervalo_repaso(v_caja_new, v_ritmo);

        INSERT INTO repasos(usuario_id, pregunta_id, caja, aciertos, fallos, ultima_en)
        VALUES (v_uid, p_pregunta_id, v_caja_new, 0, 1, now() - v_intv)
        ON CONFLICT (usuario_id, pregunta_id) DO UPDATE
            SET caja      = v_caja_new,
                fallos    = repasos.fallos + 1,
                ultima_en = now() - v_intv;
    END IF;

    IF NOT v_memoria THEN
        v_logros := _gamif_on_respuesta(
            v_uid, p_pregunta_id, p_correcta, p_adelantada,
            v_es_repaso, v_caja_prev, v_caja_new, v_era_fallo
        );
    END IF;

    RETURN jsonb_build_object('logros_desbloqueados', COALESCE(v_logros, '[]'::jsonb));
END $function$;
GRANT EXECUTE ON FUNCTION registrar_respuesta(uuid, uuid, text, boolean, boolean, boolean) TO aprentix, web_user;

CREATE OR REPLACE FUNCTION public.finalizar_intento(p_intento_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_test_id   uuid;
    v_uid       uuid;
    v_tipo      text;
    v_desglose  jsonb;
    v_xp        int;
BEGIN
    UPDATE intentos SET finalizado_en = now()
     WHERE id = p_intento_id AND finalizado_en IS NULL
     RETURNING test_id, usuario_id INTO v_test_id, v_uid;

    IF v_uid IS NULL OR v_test_id IS NULL THEN
        -- Intento ya finalizado o inexistente: no premiamos otra vez.
        RETURN jsonb_build_object('xp', 0, 'ya_finalizado', true);
    END IF;

    SELECT tipo INTO v_tipo FROM tests WHERE id = v_test_id;
    -- Un intento solo de tarjetas/huecos no cuenta como test terminado.
    IF EXISTS (SELECT 1 FROM respuestas r JOIN preguntas p ON p.id = r.pregunta_id
                WHERE r.intento_id = p_intento_id AND p.formato = 'opciones') THEN
        PERFORM _gamif_on_test_finalizado(v_uid, v_test_id, COALESCE(v_tipo, 'manual'));
    END IF;

    v_desglose := _gamif_desglose_test(p_intento_id);
    v_xp := COALESCE((v_desglose->>'xp')::int, 0);
    IF v_xp > 0 THEN
        PERFORM _gamif_sumar_xp(v_uid, v_xp);
    END IF;

    RETURN v_desglose;
END $function$;

CREATE OR REPLACE FUNCTION public._gamif_desglose_test(p_intento_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_total     int := 0;
    v_correctas int := 0;
    v_nota      numeric(4,2);
    v_racha_max int := 0;
    v_racha     int := 0;
    v_correcta  boolean;
    v_base      int := 10;
    v_volumen   int := 0;
    v_bono_nota int := 0;
    v_bono_racha int := 0;
BEGIN
    -- Solo las preguntas de opciones dan XP.
    SELECT count(*), count(*) FILTER (WHERE r.correcta)
      INTO v_total, v_correctas
      FROM respuestas r
      JOIN preguntas p ON p.id = r.pregunta_id
     WHERE r.intento_id = p_intento_id
       AND p.formato = 'opciones';

    IF v_total = 0 THEN
        RETURN jsonb_build_object(
            'xp',       0,
            'base',     0,
            'volumen',  0,
            'nota',     0,
            'racha',    0,
            'total_preg', 0,
            'correctas', 0,
            'nota_sobre_10', 0
        );
    END IF;

    v_nota := round((v_correctas::numeric * 10) / v_total, 2);

    -- Racha máxima dentro del intento.
    FOR v_correcta IN
        SELECT r.correcta FROM respuestas r
          JOIN preguntas p ON p.id = r.pregunta_id
         WHERE r.intento_id = p_intento_id
           AND p.formato = 'opciones'
         ORDER BY r.respondida_en, r.id
    LOOP
        IF v_correcta THEN
            v_racha := v_racha + 1;
            IF v_racha > v_racha_max THEN v_racha_max := v_racha; END IF;
        ELSE
            v_racha := 0;
        END IF;
    END LOOP;

    v_volumen := v_total * 2;

    -- Bono por nota: escalonado, se queda con el mejor tramo alcanzado.
    IF v_nota >= 10 THEN
        v_bono_nota := 80;
    ELSIF v_nota >= 9 THEN
        v_bono_nota := 50;
    ELSIF v_nota >= 8 THEN
        v_bono_nota := 30;
    END IF;

    v_bono_racha := (v_racha_max / 5) * 10;

    RETURN jsonb_build_object(
        'xp',            v_base + v_volumen + v_bono_nota + v_bono_racha,
        'base',          v_base,
        'volumen',       v_volumen,
        'nota',          v_bono_nota,
        'racha',         v_bono_racha,
        'racha_maxima',  v_racha_max,
        'total_preg',    v_total,
        'correctas',     v_correctas,
        'nota_sobre_10', v_nota
    );
END $function$;

CREATE OR REPLACE FUNCTION public.mi_progreso()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'respondidas_hoy', (
            SELECT count(*)
            FROM respuestas r
            JOIN intentos i ON i.id = r.intento_id
            WHERE i.usuario_id = jwt_usuario_id()
              AND r.respondida_en::date = current_date
        ),
        'nota_general', (
            SELECT COALESCE(
                avg(CASE WHEN r.correcta THEN 10 ELSE 0 END),
                0
            )::numeric(5,2)
            FROM respuestas r
            JOIN intentos i ON i.id = r.intento_id
            JOIN preguntas p ON p.id = r.pregunta_id
            WHERE i.usuario_id = jwt_usuario_id()
              AND p.formato = 'opciones'      -- tarjetas y huecos no hacen nota
        ),
        'preguntas_falladas', (
            SELECT count(*) FROM marcadores
            WHERE usuario_id = jwt_usuario_id() AND tipo = 'fallo'
        ),
        'preguntas_favoritas', (
            SELECT count(*) FROM marcadores
            WHERE usuario_id = jwt_usuario_id() AND tipo = 'favorita'
        ),
        'total_respondidas', (
            SELECT count(*) FROM respuestas r
            JOIN intentos i ON i.id = r.intento_id
            WHERE i.usuario_id = jwt_usuario_id()
        )
    );
$function$;

CREATE OR REPLACE FUNCTION public.mi_progreso_detallado()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    WITH base AS (
        SELECT mi_progreso() AS p
    ),
    intentos_q AS (
        SELECT i.test_id, i.id AS attempt_id, i.iniciado_en,
               count(*) FILTER (WHERE r.correcta AND p.formato = 'opciones')     AS correct,
               count(*) FILTER (WHERE NOT r.correcta AND p.formato = 'opciones') AS wrong
        FROM intentos i
        LEFT JOIN respuestas r ON r.intento_id = i.id
        LEFT JOIN preguntas p ON p.id = r.pregunta_id
        WHERE i.usuario_id = jwt_usuario_id()
          AND i.tipo = 'quiz'
          AND i.finalizado_en IS NOT NULL
        GROUP BY i.id
        -- Un intento solo de tarjetas/huecos no tiene nota.
        HAVING count(r.id) = 0 OR count(*) FILTER (WHERE p.formato = 'opciones') > 0
    ),
    por_test AS (
        SELECT iq.test_id AS quiz_id,
               t.titulo AS titulo,
               jsonb_agg(jsonb_build_object(
                   'correct', iq.correct,
                   'wrong',   iq.wrong,
                   'nota',    CASE WHEN (iq.correct+iq.wrong) = 0 THEN 0
                                    ELSE GREATEST(
                                        ((iq.correct - (1.0/3)*iq.wrong) / (iq.correct+iq.wrong)) * 10,
                                        0
                                    )
                              END
               ) ORDER BY iq.iniciado_en) AS intentos
        FROM intentos_q iq
        JOIN tests t ON t.id = iq.test_id
        GROUP BY iq.test_id, t.titulo
    )
    SELECT (
        SELECT p FROM base
    ) || jsonb_build_object(
        'por_test', COALESCE((SELECT jsonb_agg(jsonb_build_object(
            'quiz_id', quiz_id,
            'titulo',  titulo,
            'intentos', intentos
        )) FROM por_test), '[]'::jsonb)
    );
$function$;


COMMIT;
NOTIFY pgrst, 'reload schema';
