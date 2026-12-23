-- Esquema vivo de Aprentix volcado desde pgAdmin (aprentix_volcado.csv).
-- No editar: es una instantánea. Las funciones se pueden aplicar tal cual.

-- [tabla] carpeta_oposiciones
-- ruta text NOT NULL,
-- oposicion_id uuid NOT NULL
-- [tabla] catalogo_etiquetas
-- nombre text NOT NULL,
-- descripcion text,
-- embedding vector(1024),
-- creado_en timestamp with time zone NOT NULL DEFAULT now(),
-- palabras_clave text[] NOT NULL DEFAULT '{}'::text[],
-- padre text
-- [tabla] codigos_vinculacion_telegram
-- codigo text NOT NULL,
-- usuario_id uuid NOT NULL,
-- expira_en timestamp with time zone NOT NULL
-- [tabla] cola_embeddings
-- id bigint NOT NULL DEFAULT nextval('cola_embeddings_id_seq'::regclass),
-- entidad text NOT NULL,
-- entidad_id text NOT NULL,
-- encolado_en timestamp with time zone NOT NULL DEFAULT now(),
-- procesado_en timestamp with time zone
-- [tabla] config
-- clave text NOT NULL,
-- valor jsonb
-- [tabla] ficheros_vistas
-- usuario_id uuid NOT NULL DEFAULT jwt_usuario_id(),
-- ruta text NOT NULL,
-- vista_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] intentos
-- id uuid NOT NULL DEFAULT gen_random_uuid(),
-- usuario_id uuid NOT NULL DEFAULT jwt_usuario_id(),
-- test_id uuid,
-- nombre text,
-- tipo text NOT NULL DEFAULT 'normal'::text,
-- iniciado_en timestamp with time zone NOT NULL DEFAULT now(),
-- finalizado_en timestamp with time zone,
-- question_ids uuid[]
-- [tabla] logros_catalogo
-- id integer NOT NULL DEFAULT nextval('logros_catalogo_id_seq'::regclass),
-- codigo text NOT NULL,
-- titulo text NOT NULL,
-- descripcion text NOT NULL,
-- objetivo integer NOT NULL DEFAULT 1,
-- xp integer NOT NULL DEFAULT 100,
-- icono text NOT NULL DEFAULT '🏆'::text,
-- activo boolean NOT NULL DEFAULT true,
-- creado_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] logros_usuario
-- usuario_id uuid NOT NULL DEFAULT jwt_usuario_id(),
-- logro_id integer NOT NULL,
-- progreso integer NOT NULL DEFAULT 0,
-- obtenido_en timestamp with time zone
-- [tabla] marcadores
-- usuario_id uuid DEFAULT jwt_usuario_id(),
-- tipo text NOT NULL,
-- pregunta_id uuid,
-- test_id uuid,
-- contador integer NOT NULL DEFAULT 1,
-- actualizado_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] oposiciones
-- id uuid NOT NULL DEFAULT gen_random_uuid(),
-- nombre text NOT NULL,
-- descripcion text,
-- activa boolean NOT NULL DEFAULT true,
-- creado_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] permisos
-- id text NOT NULL,
-- descripcion text
-- [tabla] preferencias_usuario
-- usuario_id uuid NOT NULL,
-- ritmo_repaso text NOT NULL DEFAULT 'normal'::text,
-- actualizado_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] preguntas
-- id uuid NOT NULL DEFAULT gen_random_uuid(),
-- enunciado text NOT NULL,
-- opciones jsonb NOT NULL,
-- explicacion text,
-- etiquetas text[] NOT NULL DEFAULT '{}'::text[],
-- embedding vector(1024),
-- autor_id uuid DEFAULT jwt_usuario_id(),
-- creado_en timestamp with time zone NOT NULL DEFAULT now(),
-- actualizado_en timestamp with time zone NOT NULL DEFAULT now(),
-- etiquetas_manuales text[] NOT NULL DEFAULT '{}'::text[],
-- etiquetas_bloqueadas text[] NOT NULL DEFAULT '{}'::text[],
-- hash_contenido text GENERATED ALWAYS AS (md5(((lower(btrim(enunciado)) || '|'::text) || lower((opciones)::text)))) STORED
-- [tabla] push_envios
-- usuario_id uuid NOT NULL,
-- tipo text NOT NULL,
-- enviado_en timestamp with time zone NOT NULL DEFAULT now(),
-- payload jsonb
-- [tabla] push_suscripciones
-- endpoint text NOT NULL,
-- usuario_id uuid NOT NULL DEFAULT jwt_usuario_id(),
-- p256dh text NOT NULL,
-- auth text NOT NULL,
-- ua text,
-- tz text NOT NULL DEFAULT 'Europe/Madrid'::text,
-- activa boolean NOT NULL DEFAULT true,
-- creada_en timestamp with time zone NOT NULL DEFAULT now(),
-- ultima_ok_en timestamp with time zone,
-- ultimo_error text
-- [tabla] repasos
-- usuario_id uuid NOT NULL DEFAULT jwt_usuario_id(),
-- pregunta_id uuid NOT NULL,
-- caja integer NOT NULL DEFAULT 1,
-- aciertos integer NOT NULL DEFAULT 0,
-- fallos integer NOT NULL DEFAULT 0,
-- ultima_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] respuestas
-- id bigint NOT NULL DEFAULT nextval('respuestas_id_seq'::regclass),
-- intento_id uuid NOT NULL,
-- pregunta_id uuid NOT NULL,
-- opcion_elegida text NOT NULL,
-- correcta boolean NOT NULL,
-- respondida_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] retos_catalogo
-- id integer NOT NULL DEFAULT nextval('retos_catalogo_id_seq'::regclass),
-- codigo text NOT NULL,
-- titulo text NOT NULL,
-- descripcion text NOT NULL,
-- periodo text NOT NULL,
-- objetivo integer NOT NULL,
-- xp integer NOT NULL DEFAULT 20,
-- icono text NOT NULL DEFAULT '🎯'::text,
-- activo boolean NOT NULL DEFAULT true,
-- creado_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] retos_usuario
-- usuario_id uuid NOT NULL DEFAULT jwt_usuario_id(),
-- reto_id integer NOT NULL,
-- periodo_inicio date NOT NULL,
-- progreso integer NOT NULL DEFAULT 0,
-- completado_en timestamp with time zone,
-- meta jsonb NOT NULL DEFAULT '{}'::jsonb,
-- actualizado_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] rol_permisos
-- rol_id text NOT NULL,
-- permiso_id text NOT NULL
-- [tabla] roles
-- id text NOT NULL,
-- descripcion text
-- [tabla] test_oposiciones
-- test_id uuid NOT NULL,
-- oposicion_id uuid NOT NULL
-- [tabla] test_preguntas
-- test_id uuid NOT NULL,
-- pregunta_id uuid,
-- posicion integer NOT NULL
-- [tabla] tests
-- id uuid NOT NULL DEFAULT gen_random_uuid(),
-- titulo text NOT NULL,
-- descripcion text,
-- tipo text NOT NULL DEFAULT 'manual'::text,
-- autor_id uuid DEFAULT jwt_usuario_id(),
-- publico boolean NOT NULL DEFAULT false,
-- nota_corte numeric,
-- escala_maxima numeric,
-- creado_en timestamp with time zone NOT NULL DEFAULT now(),
-- etiquetas text[] NOT NULL DEFAULT '{}'::text[],
-- etiquetas_manuales text[] NOT NULL DEFAULT '{}'::text[],
-- etiquetas_bloqueadas text[] NOT NULL DEFAULT '{}'::text[]
-- [tabla] usuario_gamificacion
-- usuario_id uuid NOT NULL DEFAULT jwt_usuario_id(),
-- xp_total integer NOT NULL DEFAULT 0,
-- racha_actual integer NOT NULL DEFAULT 0,
-- racha_maxima integer NOT NULL DEFAULT 0,
-- ultimo_dia_activo date,
-- actualizado_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] usuario_oposiciones
-- usuario_id uuid NOT NULL,
-- oposicion_id uuid NOT NULL,
-- asignado_en timestamp with time zone NOT NULL DEFAULT now()
-- [tabla] usuario_roles
-- usuario_id uuid NOT NULL,
-- rol_id text NOT NULL
-- [tabla] usuarios
-- id uuid NOT NULL DEFAULT gen_random_uuid(),
-- username text NOT NULL,
-- email text,
-- chat_id text,
-- password_hash text,
-- activo boolean NOT NULL DEFAULT true,
-- creado_en timestamp with time zone NOT NULL DEFAULT now()

-- [restriccion] carpeta_oposiciones.carpeta_oposiciones_oposicion_id_fkey
--   FOREIGN KEY (oposicion_id) REFERENCES oposiciones(id) ON DELETE CASCADE
-- [restriccion] carpeta_oposiciones.carpeta_oposiciones_pkey
--   PRIMARY KEY (ruta, oposicion_id)
-- [restriccion] catalogo_etiquetas.catalogo_etiquetas_padre_fkey
--   FOREIGN KEY (padre) REFERENCES catalogo_etiquetas(nombre) ON UPDATE CASCADE ON DELETE SET NULL
-- [restriccion] catalogo_etiquetas.catalogo_etiquetas_pkey
--   PRIMARY KEY (nombre)
-- [restriccion] codigos_vinculacion_telegram.codigos_vinculacion_telegram_pkey
--   PRIMARY KEY (codigo)
-- [restriccion] codigos_vinculacion_telegram.codigos_vinculacion_telegram_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] cola_embeddings.cola_embeddings_entidad_check
--   CHECK ((entidad = ANY (ARRAY['pregunta'::text, 'etiqueta'::text])))
-- [restriccion] cola_embeddings.cola_embeddings_pkey
--   PRIMARY KEY (id)
-- [restriccion] config.config_pkey
--   PRIMARY KEY (clave)
-- [restriccion] ficheros_vistas.ficheros_vistas_pkey
--   PRIMARY KEY (usuario_id, ruta)
-- [restriccion] ficheros_vistas.ficheros_vistas_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] intentos.intentos_pkey
--   PRIMARY KEY (id)
-- [restriccion] intentos.intentos_test_id_fkey
--   FOREIGN KEY (test_id) REFERENCES tests(id) ON DELETE SET NULL
-- [restriccion] intentos.intentos_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] logros_catalogo.logros_catalogo_codigo_key
--   UNIQUE (codigo)
-- [restriccion] logros_catalogo.logros_catalogo_objetivo_check
--   CHECK ((objetivo > 0))
-- [restriccion] logros_catalogo.logros_catalogo_pkey
--   PRIMARY KEY (id)
-- [restriccion] logros_catalogo.logros_catalogo_xp_check
--   CHECK ((xp >= 0))
-- [restriccion] logros_usuario.logros_usuario_logro_id_fkey
--   FOREIGN KEY (logro_id) REFERENCES logros_catalogo(id) ON DELETE CASCADE
-- [restriccion] logros_usuario.logros_usuario_pkey
--   PRIMARY KEY (usuario_id, logro_id)
-- [restriccion] logros_usuario.logros_usuario_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] marcadores.marcadores_check
--   CHECK ((((tipo = ANY (ARRAY['fallo'::text, 'favorita'::text])) AND (pregunta_id IS NOT NULL) AND (test_id IS NULL)) OR ((tipo = 'test_favorito'::text) AND (test_id IS NOT NULL) AND (pregunta_id IS NULL))))
-- [restriccion] marcadores.marcadores_pregunta_id_fkey
--   FOREIGN KEY (pregunta_id) REFERENCES preguntas(id) ON DELETE CASCADE
-- [restriccion] marcadores.marcadores_test_id_fkey
--   FOREIGN KEY (test_id) REFERENCES tests(id) ON DELETE CASCADE
-- [restriccion] marcadores.marcadores_tipo_check
--   CHECK ((tipo = ANY (ARRAY['fallo'::text, 'favorita'::text, 'test_favorito'::text])))
-- [restriccion] marcadores.marcadores_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] oposiciones.oposiciones_pkey
--   PRIMARY KEY (id)
-- [restriccion] permisos.permisos_pkey
--   PRIMARY KEY (id)
-- [restriccion] preferencias_usuario.preferencias_usuario_pkey
--   PRIMARY KEY (usuario_id)
-- [restriccion] preferencias_usuario.preferencias_usuario_ritmo_repaso_check
--   CHECK ((ritmo_repaso = ANY (ARRAY['intensivo'::text, 'normal'::text, 'relajado'::text])))
-- [restriccion] preferencias_usuario.preferencias_usuario_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] preguntas.preguntas_autor_id_fkey
--   FOREIGN KEY (autor_id) REFERENCES usuarios(id) ON DELETE SET NULL
-- [restriccion] preguntas.preguntas_hash_contenido_key
--   UNIQUE (hash_contenido)
-- [restriccion] preguntas.preguntas_pkey
--   PRIMARY KEY (id)
-- [restriccion] push_envios.push_envios_pkey
--   PRIMARY KEY (usuario_id, tipo)
-- [restriccion] push_envios.push_envios_tipo_check
--   CHECK ((tipo = ANY (ARRAY['repaso'::text, 'inactividad'::text, 'reto'::text])))
-- [restriccion] push_envios.push_envios_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] push_suscripciones.push_suscripciones_pkey
--   PRIMARY KEY (endpoint)
-- [restriccion] push_suscripciones.push_suscripciones_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] repasos.repasos_caja_check
--   CHECK (((caja >= 1) AND (caja <= 7)))
-- [restriccion] repasos.repasos_pkey
--   PRIMARY KEY (usuario_id, pregunta_id)
-- [restriccion] repasos.repasos_pregunta_id_fkey
--   FOREIGN KEY (pregunta_id) REFERENCES preguntas(id) ON DELETE CASCADE
-- [restriccion] repasos.repasos_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] respuestas.respuestas_intento_id_fkey
--   FOREIGN KEY (intento_id) REFERENCES intentos(id) ON DELETE CASCADE
-- [restriccion] respuestas.respuestas_pkey
--   PRIMARY KEY (id)
-- [restriccion] respuestas.respuestas_pregunta_id_fkey
--   FOREIGN KEY (pregunta_id) REFERENCES preguntas(id) ON DELETE CASCADE
-- [restriccion] retos_catalogo.retos_catalogo_codigo_key
--   UNIQUE (codigo)
-- [restriccion] retos_catalogo.retos_catalogo_objetivo_check
--   CHECK ((objetivo > 0))
-- [restriccion] retos_catalogo.retos_catalogo_periodo_check
--   CHECK ((periodo = ANY (ARRAY['diario'::text, 'semanal'::text, 'mensual'::text])))
-- [restriccion] retos_catalogo.retos_catalogo_pkey
--   PRIMARY KEY (id)
-- [restriccion] retos_catalogo.retos_catalogo_xp_check
--   CHECK ((xp >= 0))
-- [restriccion] retos_usuario.retos_usuario_pkey
--   PRIMARY KEY (usuario_id, reto_id, periodo_inicio)
-- [restriccion] retos_usuario.retos_usuario_reto_id_fkey
--   FOREIGN KEY (reto_id) REFERENCES retos_catalogo(id) ON DELETE CASCADE
-- [restriccion] retos_usuario.retos_usuario_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] rol_permisos.rol_permisos_permiso_id_fkey
--   FOREIGN KEY (permiso_id) REFERENCES permisos(id) ON DELETE CASCADE
-- [restriccion] rol_permisos.rol_permisos_pkey
--   PRIMARY KEY (rol_id, permiso_id)
-- [restriccion] rol_permisos.rol_permisos_rol_id_fkey
--   FOREIGN KEY (rol_id) REFERENCES roles(id) ON DELETE CASCADE
-- [restriccion] roles.roles_pkey
--   PRIMARY KEY (id)
-- [restriccion] test_oposiciones.test_oposiciones_oposicion_id_fkey
--   FOREIGN KEY (oposicion_id) REFERENCES oposiciones(id) ON DELETE CASCADE
-- [restriccion] test_oposiciones.test_oposiciones_pkey
--   PRIMARY KEY (test_id, oposicion_id)
-- [restriccion] test_oposiciones.test_oposiciones_test_id_fkey
--   FOREIGN KEY (test_id) REFERENCES tests(id) ON DELETE CASCADE
-- [restriccion] test_preguntas.test_preguntas_pkey
--   PRIMARY KEY (test_id, posicion)
-- [restriccion] test_preguntas.test_preguntas_pregunta_id_fkey
--   FOREIGN KEY (pregunta_id) REFERENCES preguntas(id) ON DELETE CASCADE
-- [restriccion] test_preguntas.test_preguntas_test_id_fkey
--   FOREIGN KEY (test_id) REFERENCES tests(id) ON DELETE CASCADE
-- [restriccion] tests.tests_autor_id_fkey
--   FOREIGN KEY (autor_id) REFERENCES usuarios(id) ON DELETE SET NULL
-- [restriccion] tests.tests_pkey
--   PRIMARY KEY (id)
-- [restriccion] tests.tests_tipo_check
--   CHECK ((tipo = ANY (ARRAY['manual'::text, 'simulacro'::text, 'errores'::text, 'mega'::text, 'favoritos'::text, 'tematico'::text])))
-- [restriccion] usuario_gamificacion.usuario_gamificacion_pkey
--   PRIMARY KEY (usuario_id)
-- [restriccion] usuario_gamificacion.usuario_gamificacion_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] usuario_oposiciones.usuario_oposiciones_oposicion_id_fkey
--   FOREIGN KEY (oposicion_id) REFERENCES oposiciones(id) ON DELETE CASCADE
-- [restriccion] usuario_oposiciones.usuario_oposiciones_pkey
--   PRIMARY KEY (usuario_id, oposicion_id)
-- [restriccion] usuario_oposiciones.usuario_oposiciones_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] usuario_roles.usuario_roles_pkey
--   PRIMARY KEY (usuario_id, rol_id)
-- [restriccion] usuario_roles.usuario_roles_rol_id_fkey
--   FOREIGN KEY (rol_id) REFERENCES roles(id) ON DELETE CASCADE
-- [restriccion] usuario_roles.usuario_roles_usuario_id_fkey
--   FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
-- [restriccion] usuarios.usuarios_chat_id_key
--   UNIQUE (chat_id)
-- [restriccion] usuarios.usuarios_email_key
--   UNIQUE (email)
-- [restriccion] usuarios.usuarios_pkey
--   PRIMARY KEY (id)
-- [restriccion] usuarios.usuarios_username_key
--   UNIQUE (username)

-- [indice] carpeta_oposiciones_oposicion_idx
--   CREATE INDEX carpeta_oposiciones_oposicion_idx ON public.carpeta_oposiciones USING btree (oposicion_id)
-- [indice] carpeta_oposiciones_pkey
--   CREATE UNIQUE INDEX carpeta_oposiciones_pkey ON public.carpeta_oposiciones USING btree (ruta, oposicion_id)
-- [indice] carpeta_oposiciones_ruta_idx
--   CREATE INDEX carpeta_oposiciones_ruta_idx ON public.carpeta_oposiciones USING btree (ruta)
-- [indice] catalogo_etiquetas_emb_idx
--   CREATE INDEX catalogo_etiquetas_emb_idx ON public.catalogo_etiquetas USING hnsw (embedding vector_cosine_ops)
-- [indice] catalogo_etiquetas_padre_idx
--   CREATE INDEX catalogo_etiquetas_padre_idx ON public.catalogo_etiquetas USING btree (padre)
-- [indice] catalogo_etiquetas_pkey
--   CREATE UNIQUE INDEX catalogo_etiquetas_pkey ON public.catalogo_etiquetas USING btree (nombre)
-- [indice] codigos_vinculacion_telegram_pkey
--   CREATE UNIQUE INDEX codigos_vinculacion_telegram_pkey ON public.codigos_vinculacion_telegram USING btree (codigo)
-- [indice] cola_emb_pendiente
--   CREATE INDEX cola_emb_pendiente ON public.cola_embeddings USING btree (encolado_en) WHERE (procesado_en IS NULL)
-- [indice] cola_embeddings_pkey
--   CREATE UNIQUE INDEX cola_embeddings_pkey ON public.cola_embeddings USING btree (id)
-- [indice] config_pkey
--   CREATE UNIQUE INDEX config_pkey ON public.config USING btree (clave)
-- [indice] ficheros_vistas_pkey
--   CREATE UNIQUE INDEX ficheros_vistas_pkey ON public.ficheros_vistas USING btree (usuario_id, ruta)
-- [indice] ficheros_vistas_usuario_idx
--   CREATE INDEX ficheros_vistas_usuario_idx ON public.ficheros_vistas USING btree (usuario_id)
-- [indice] intentos_pkey
--   CREATE UNIQUE INDEX intentos_pkey ON public.intentos USING btree (id)
-- [indice] intentos_usuario_idx
--   CREATE INDEX intentos_usuario_idx ON public.intentos USING btree (usuario_id)
-- [indice] logros_catalogo_codigo_key
--   CREATE UNIQUE INDEX logros_catalogo_codigo_key ON public.logros_catalogo USING btree (codigo)
-- [indice] logros_catalogo_pkey
--   CREATE UNIQUE INDEX logros_catalogo_pkey ON public.logros_catalogo USING btree (id)
-- [indice] logros_usuario_pkey
--   CREATE UNIQUE INDEX logros_usuario_pkey ON public.logros_usuario USING btree (usuario_id, logro_id)
-- [indice] logros_usuario_uid_idx
--   CREATE INDEX logros_usuario_uid_idx ON public.logros_usuario USING btree (usuario_id)
-- [indice] marcadores_unico
--   CREATE UNIQUE INDEX marcadores_unico ON public.marcadores USING btree (usuario_id, tipo, COALESCE(pregunta_id, test_id))
-- [indice] oposiciones_nombre_key
--   CREATE UNIQUE INDEX oposiciones_nombre_key ON public.oposiciones USING btree (lower(nombre))
-- [indice] oposiciones_pkey
--   CREATE UNIQUE INDEX oposiciones_pkey ON public.oposiciones USING btree (id)
-- [indice] permisos_pkey
--   CREATE UNIQUE INDEX permisos_pkey ON public.permisos USING btree (id)
-- [indice] preferencias_usuario_pkey
--   CREATE UNIQUE INDEX preferencias_usuario_pkey ON public.preferencias_usuario USING btree (usuario_id)
-- [indice] preguntas_emb_idx
--   CREATE INDEX preguntas_emb_idx ON public.preguntas USING hnsw (embedding vector_cosine_ops)
-- [indice] preguntas_enunciado_norm_idx
--   CREATE INDEX preguntas_enunciado_norm_idx ON public.preguntas USING btree (lower(btrim(enunciado)))
-- [indice] preguntas_enunciado_t
--   CREATE INDEX preguntas_enunciado_t ON public.preguntas USING gin (enunciado gin_trgm_ops)
-- [indice] preguntas_etiquetas_i
--   CREATE INDEX preguntas_etiquetas_i ON public.preguntas USING gin (etiquetas)
-- [indice] preguntas_hash_contenido_key
--   CREATE UNIQUE INDEX preguntas_hash_contenido_key ON public.preguntas USING btree (hash_contenido)
-- [indice] preguntas_pkey
--   CREATE UNIQUE INDEX preguntas_pkey ON public.preguntas USING btree (id)
-- [indice] push_envios_pkey
--   CREATE UNIQUE INDEX push_envios_pkey ON public.push_envios USING btree (usuario_id, tipo)
-- [indice] push_suscripciones_pkey
--   CREATE UNIQUE INDEX push_suscripciones_pkey ON public.push_suscripciones USING btree (endpoint)
-- [indice] push_suscripciones_usuario_idx
--   CREATE INDEX push_suscripciones_usuario_idx ON public.push_suscripciones USING btree (usuario_id) WHERE activa
-- [indice] repasos_pkey
--   CREATE UNIQUE INDEX repasos_pkey ON public.repasos USING btree (usuario_id, pregunta_id)
-- [indice] repasos_usuario_idx
--   CREATE INDEX repasos_usuario_idx ON public.repasos USING btree (usuario_id, ultima_en)
-- [indice] respuestas_intento_idx
--   CREATE INDEX respuestas_intento_idx ON public.respuestas USING btree (intento_id)
-- [indice] respuestas_pkey
--   CREATE UNIQUE INDEX respuestas_pkey ON public.respuestas USING btree (id)
-- [indice] respuestas_pregunta_idx
--   CREATE INDEX respuestas_pregunta_idx ON public.respuestas USING btree (pregunta_id)
-- [indice] retos_catalogo_codigo_key
--   CREATE UNIQUE INDEX retos_catalogo_codigo_key ON public.retos_catalogo USING btree (codigo)
-- [indice] retos_catalogo_periodo_idx
--   CREATE INDEX retos_catalogo_periodo_idx ON public.retos_catalogo USING btree (periodo) WHERE activo
-- [indice] retos_catalogo_pkey
--   CREATE UNIQUE INDEX retos_catalogo_pkey ON public.retos_catalogo USING btree (id)
-- [indice] retos_usuario_pkey
--   CREATE UNIQUE INDEX retos_usuario_pkey ON public.retos_usuario USING btree (usuario_id, reto_id, periodo_inicio)
-- [indice] retos_usuario_uid_idx
--   CREATE INDEX retos_usuario_uid_idx ON public.retos_usuario USING btree (usuario_id, periodo_inicio DESC)
-- [indice] rol_permisos_pkey
--   CREATE UNIQUE INDEX rol_permisos_pkey ON public.rol_permisos USING btree (rol_id, permiso_id)
-- [indice] roles_pkey
--   CREATE UNIQUE INDEX roles_pkey ON public.roles USING btree (id)
-- [indice] test_oposiciones_oposicion_idx
--   CREATE INDEX test_oposiciones_oposicion_idx ON public.test_oposiciones USING btree (oposicion_id)
-- [indice] test_oposiciones_pkey
--   CREATE UNIQUE INDEX test_oposiciones_pkey ON public.test_oposiciones USING btree (test_id, oposicion_id)
-- [indice] test_preguntas_pkey
--   CREATE UNIQUE INDEX test_preguntas_pkey ON public.test_preguntas USING btree (test_id, posicion)
-- [indice] test_preguntas_preg_idx
--   CREATE INDEX test_preguntas_preg_idx ON public.test_preguntas USING btree (pregunta_id)
-- [indice] tests_etiquetas_idx
--   CREATE INDEX tests_etiquetas_idx ON public.tests USING gin (etiquetas)
-- [indice] tests_pkey
--   CREATE UNIQUE INDEX tests_pkey ON public.tests USING btree (id)
-- [indice] usuario_gamificacion_pkey
--   CREATE UNIQUE INDEX usuario_gamificacion_pkey ON public.usuario_gamificacion USING btree (usuario_id)
-- [indice] usuario_oposiciones_pkey
--   CREATE UNIQUE INDEX usuario_oposiciones_pkey ON public.usuario_oposiciones USING btree (usuario_id, oposicion_id)
-- [indice] usuario_roles_pkey
--   CREATE UNIQUE INDEX usuario_roles_pkey ON public.usuario_roles USING btree (usuario_id, rol_id)
-- [indice] usuarios_chat_id_key
--   CREATE UNIQUE INDEX usuarios_chat_id_key ON public.usuarios USING btree (chat_id)
-- [indice] usuarios_email_key
--   CREATE UNIQUE INDEX usuarios_email_key ON public.usuarios USING btree (email)
-- [indice] usuarios_pkey
--   CREATE UNIQUE INDEX usuarios_pkey ON public.usuarios USING btree (id)
-- [indice] usuarios_username_key
--   CREATE UNIQUE INDEX usuarios_username_key ON public.usuarios USING btree (username)

-- [trigger] catalogo_etiquetas.catalogo_etiquetas_emb_ai
--   CREATE TRIGGER catalogo_etiquetas_emb_ai AFTER INSERT ON public.catalogo_etiquetas FOR EACH ROW EXECUTE FUNCTION encolar_embedding_etiqueta()
-- [trigger] catalogo_etiquetas.catalogo_etiquetas_emb_au
--   CREATE TRIGGER catalogo_etiquetas_emb_au AFTER UPDATE OF descripcion, nombre ON public.catalogo_etiquetas FOR EACH ROW WHEN (((new.descripcion IS DISTINCT FROM old.descripcion) OR (new.nombre IS DISTINCT FROM old.nombre))) EXECUTE FUNCTION encolar_embedding_etiqueta()
-- [trigger] preguntas.preguntas_emb_ai
--   CREATE TRIGGER preguntas_emb_ai AFTER INSERT ON public.preguntas FOR EACH ROW EXECUTE FUNCTION encolar_embedding_pregunta()
-- [trigger] preguntas.preguntas_emb_au
--   CREATE TRIGGER preguntas_emb_au AFTER UPDATE OF enunciado, opciones ON public.preguntas FOR EACH ROW WHEN (((new.enunciado IS DISTINCT FROM old.enunciado) OR (new.opciones IS DISTINCT FROM old.opciones))) EXECUTE FUNCTION encolar_embedding_pregunta()

CREATE OR REPLACE FUNCTION public._gamif_actualizar_racha(p_uid uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_hoy   date := hoy_madrid();
    v_prev  date;
    v_racha int;
    v_logros jsonb := '[]'::jsonb;
BEGIN
    SELECT ultimo_dia_activo, racha_actual
      INTO v_prev, v_racha
      FROM usuario_gamificacion WHERE usuario_id = p_uid;

    IF v_prev = v_hoy THEN
        RETURN v_logros; -- ya contó hoy
    END IF;

    IF v_prev = v_hoy - 1 THEN
        v_racha := COALESCE(v_racha, 0) + 1;
    ELSE
        v_racha := 1;
    END IF;

    INSERT INTO usuario_gamificacion(
        usuario_id, racha_actual, racha_maxima, ultimo_dia_activo, actualizado_en
    ) VALUES (
        p_uid, v_racha, v_racha, v_hoy, now()
    )
    ON CONFLICT (usuario_id) DO UPDATE
        SET racha_actual      = v_racha,
            racha_maxima      = GREATEST(usuario_gamificacion.racha_maxima, v_racha),
            ultimo_dia_activo = v_hoy,
            actualizado_en    = now();

    v_logros := _gamif_push_logro(v_logros, _gamif_bump_logro(p_uid, 'primera_semana', v_racha));
    v_logros := _gamif_push_logro(v_logros, _gamif_bump_logro(p_uid, 'veterano_30',    v_racha));

    RETURN v_logros;
END $function$;

CREATE OR REPLACE FUNCTION public._gamif_bump_logro(p_uid uuid, p_codigo text, p_progreso_nuevo integer)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_logro    logros_catalogo;
    v_prev     int;
    v_final    int;
    v_obtenido timestamptz;
BEGIN
    IF p_progreso_nuevo IS NULL OR p_progreso_nuevo <= 0 THEN RETURN NULL; END IF;

    SELECT * INTO v_logro FROM logros_catalogo
     WHERE codigo = p_codigo AND activo;
    IF v_logro.id IS NULL THEN RETURN NULL; END IF;

    INSERT INTO logros_usuario(usuario_id, logro_id, progreso)
    VALUES (p_uid, v_logro.id, 0)
    ON CONFLICT (usuario_id, logro_id) DO NOTHING;

    SELECT progreso, obtenido_en INTO v_prev, v_obtenido
      FROM logros_usuario
     WHERE usuario_id = p_uid AND logro_id = v_logro.id
     FOR UPDATE;

    IF v_obtenido IS NOT NULL THEN RETURN NULL; END IF;

    v_final := LEAST(GREATEST(v_prev, p_progreso_nuevo), v_logro.objetivo);

    UPDATE logros_usuario
       SET progreso    = v_final,
           obtenido_en = CASE WHEN v_final >= v_logro.objetivo THEN now() END
     WHERE usuario_id = p_uid AND logro_id = v_logro.id;

    IF v_final >= v_logro.objetivo AND v_prev < v_logro.objetivo THEN
        PERFORM _gamif_sumar_xp(p_uid, v_logro.xp);
        RETURN jsonb_build_object(
            'codigo',      v_logro.codigo,
            'titulo',      v_logro.titulo,
            'descripcion', v_logro.descripcion,
            'icono',       v_logro.icono,
            'xp',          v_logro.xp,
            'objetivo',    v_logro.objetivo,
            'progreso',    v_final
        );
    END IF;

    RETURN NULL;
END $function$;

CREATE OR REPLACE FUNCTION public._gamif_bump_reto(p_uid uuid, p_codigo text, p_delta integer)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_reto    retos_catalogo;
    v_periodo date;
    v_prev    int;
    v_final   int;
BEGIN
    IF p_delta IS NULL OR p_delta = 0 THEN RETURN NULL; END IF;

    SELECT * INTO v_reto FROM retos_catalogo WHERE codigo = p_codigo AND activo;
    IF v_reto.id IS NULL THEN RETURN NULL; END IF;

    v_periodo := _gamif_periodo_inicio(v_reto.periodo);

    INSERT INTO retos_usuario(usuario_id, reto_id, periodo_inicio, progreso)
    VALUES (p_uid, v_reto.id, v_periodo, 0)
    ON CONFLICT (usuario_id, reto_id, periodo_inicio) DO NOTHING;

    SELECT progreso INTO v_prev
      FROM retos_usuario
     WHERE usuario_id = p_uid AND reto_id = v_reto.id AND periodo_inicio = v_periodo
     FOR UPDATE;

    v_final := LEAST(v_prev + p_delta, v_reto.objetivo);

    UPDATE retos_usuario
       SET progreso       = v_final,
           actualizado_en = now(),
           completado_en  = CASE WHEN v_final >= v_reto.objetivo
                                  AND completado_en IS NULL THEN now()
                                 ELSE completado_en END
     WHERE usuario_id = p_uid AND reto_id = v_reto.id AND periodo_inicio = v_periodo;

    -- Solo notifica y suma XP en el *primer* cruce del umbral, para no
    -- disparar N tarjetas si el motor vuelve a llamar tras el completado.
    IF v_final >= v_reto.objetivo AND v_prev < v_reto.objetivo THEN
        PERFORM _gamif_sumar_xp(p_uid, v_reto.xp);
        RETURN jsonb_build_object(
            'tipo',        'reto',
            'codigo',      v_reto.codigo,
            'titulo',      v_reto.titulo,
            'descripcion', v_reto.descripcion,
            'icono',       v_reto.icono,
            'xp',          v_reto.xp,
            'objetivo',    v_reto.objetivo,
            'progreso',    v_final,
            'periodo',     v_reto.periodo
        );
    END IF;

    RETURN NULL;
END $function$;

CREATE OR REPLACE FUNCTION public._gamif_bump_reto_distintos(p_uid uuid, p_codigo text, p_item text)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_reto    retos_catalogo;
    v_periodo date;
    v_meta    jsonb;
    v_items   jsonb;
    v_prev    int;
    v_final   int;
BEGIN
    IF p_item IS NULL OR length(p_item) = 0 THEN RETURN NULL; END IF;

    SELECT * INTO v_reto FROM retos_catalogo WHERE codigo = p_codigo AND activo;
    IF v_reto.id IS NULL THEN RETURN NULL; END IF;

    v_periodo := _gamif_periodo_inicio(v_reto.periodo);

    INSERT INTO retos_usuario(usuario_id, reto_id, periodo_inicio, progreso, meta)
    VALUES (p_uid, v_reto.id, v_periodo, 0, jsonb_build_object('items', '[]'::jsonb))
    ON CONFLICT (usuario_id, reto_id, periodo_inicio) DO NOTHING;

    SELECT progreso, meta INTO v_prev, v_meta
      FROM retos_usuario
     WHERE usuario_id = p_uid AND reto_id = v_reto.id AND periodo_inicio = v_periodo
     FOR UPDATE;

    v_items := COALESCE(v_meta->'items', '[]'::jsonb);
    IF v_items @> to_jsonb(p_item) THEN
        RETURN NULL;  -- ya contado en este periodo
    END IF;

    v_items := v_items || to_jsonb(p_item);
    v_final := LEAST(v_prev + 1, v_reto.objetivo);

    UPDATE retos_usuario
       SET progreso       = v_final,
           meta           = jsonb_set(COALESCE(v_meta, '{}'::jsonb), '{items}', v_items),
           actualizado_en = now(),
           completado_en  = CASE WHEN v_final >= v_reto.objetivo
                                  AND completado_en IS NULL THEN now()
                                 ELSE completado_en END
     WHERE usuario_id = p_uid AND reto_id = v_reto.id AND periodo_inicio = v_periodo;

    IF v_final >= v_reto.objetivo AND v_prev < v_reto.objetivo THEN
        PERFORM _gamif_sumar_xp(p_uid, v_reto.xp);
        RETURN jsonb_build_object(
            'tipo',        'reto',
            'codigo',      v_reto.codigo,
            'titulo',      v_reto.titulo,
            'descripcion', v_reto.descripcion,
            'icono',       v_reto.icono,
            'xp',          v_reto.xp,
            'objetivo',    v_reto.objetivo,
            'progreso',    v_final,
            'periodo',     v_reto.periodo
        );
    END IF;

    RETURN NULL;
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
    SELECT count(*), count(*) FILTER (WHERE correcta)
      INTO v_total, v_correctas
      FROM respuestas
     WHERE intento_id = p_intento_id;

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
        SELECT correcta FROM respuestas
         WHERE intento_id = p_intento_id
         ORDER BY respondida_en, id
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

CREATE OR REPLACE FUNCTION public._gamif_on_fichero_visto(p_uid uuid, p_ruta text)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_distintos int;
    v_notif     jsonb;
BEGIN
    v_notif := COALESCE(_gamif_actualizar_racha(p_uid), '[]'::jsonb);

    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_teoria_1', 1));
    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto_distintos(p_uid, 'semanal_teoria_3', p_ruta));

    SELECT count(*) INTO v_distintos
      FROM ficheros_vistas WHERE usuario_id = p_uid;
    v_notif := _gamif_push_logro(v_notif,
        _gamif_bump_logro(p_uid, 'explorador_teoria_10', v_distintos));

    RETURN v_notif;
END $function$;

CREATE OR REPLACE FUNCTION public._gamif_on_respuesta(p_uid uuid, p_pregunta_id uuid, p_correcta boolean, p_adelantada boolean, p_es_repaso boolean, p_caja_prev integer, p_caja_new integer, p_era_fallo boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_hoy          date := hoy_madrid();
    v_respondidas  int;
    v_correctas    int;
    v_totales      int;
    v_domadas_hoy  int;
    v_notif        jsonb := '[]'::jsonb;
BEGIN
    v_notif := COALESCE(_gamif_actualizar_racha(p_uid), '[]'::jsonb);

    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_responder_30',  1));
    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_responder_60',  1));
    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_responder_100', 1));

    IF p_es_repaso THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_repasar_15', 1));
    END IF;

    IF p_correcta AND p_era_fallo THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_rescatar_5', 1));
    END IF;

    IF p_correcta AND p_caja_new IS NOT NULL AND p_caja_prev IS NOT NULL
       AND p_caja_new > p_caja_prev THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_domar_5', 1));
    END IF;

    IF p_correcta THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_racha_10_aciertos', 1));
    ELSE
        UPDATE retos_usuario ru
           SET progreso = 0, actualizado_en = now()
          FROM retos_catalogo rc
         WHERE ru.reto_id = rc.id
           AND rc.codigo = 'diario_racha_10_aciertos'
           AND ru.usuario_id = p_uid
           AND ru.periodo_inicio = v_hoy
           AND ru.completado_en IS NULL;
    END IF;

    SELECT count(*), count(*) FILTER (WHERE r.correcta)
      INTO v_respondidas, v_correctas
      FROM respuestas r
      JOIN intentos i ON i.id = r.intento_id
     WHERE i.usuario_id = p_uid
       AND (r.respondida_en AT TIME ZONE 'Europe/Madrid')::date = v_hoy;
    IF v_respondidas >= 20 AND v_correctas * 100 >= v_respondidas * 80 THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_acierto_80', 1));
    END IF;

    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'semanal_responder_250',  1));
    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'mensual_responder_1000', 1));

    IF p_correcta AND p_caja_new IS NOT NULL AND p_caja_new = 7
       AND p_caja_prev IS NOT NULL AND p_caja_prev < 7 THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'mensual_dominar_20', 1));
    END IF;

    IF v_respondidas = 150 THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'mensual_maraton_150', 1));
    END IF;

    SELECT count(*), count(*) FILTER (WHERE r.correcta)
      INTO v_totales, v_correctas
      FROM respuestas r
      JOIN intentos i ON i.id = r.intento_id
     WHERE i.usuario_id = p_uid
       AND (r.respondida_en AT TIME ZONE 'Europe/Madrid')
           >= date_trunc('month', hoy_madrid())::timestamp;
    IF v_totales >= 500 AND v_correctas * 10 >= v_totales * 7 THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'mensual_media_7', 1));
    END IF;

    -- ═══ LOGROS acumulativos ════════════════════════════════════════════
    SELECT count(*) INTO v_totales
      FROM respuestas r
      JOIN intentos i ON i.id = r.intento_id
     WHERE i.usuario_id = p_uid;
    v_notif := _gamif_push_logro(v_notif, _gamif_bump_logro(p_uid, 'centurion', v_totales));
    v_notif := _gamif_push_logro(v_notif, _gamif_bump_logro(p_uid, 'millar',    v_totales));
    v_notif := _gamif_push_logro(v_notif, _gamif_bump_logro(p_uid, 'decamil',   v_totales));

    IF p_correcta AND p_caja_new = 7 AND p_caja_prev IS NOT NULL AND p_caja_prev < 7 THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_logro(p_uid, 'primer_dominio', 1));
        SELECT count(*) INTO v_domadas_hoy
          FROM repasos WHERE usuario_id = p_uid AND caja = 7;
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_logro(p_uid, 'dominador_100', v_domadas_hoy));
    END IF;

    IF p_correcta AND p_era_fallo THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_logro(p_uid, 'resiliente_10',
            COALESCE((SELECT progreso FROM logros_usuario lu
                        JOIN logros_catalogo lc ON lc.id = lu.logro_id
                       WHERE lu.usuario_id = p_uid AND lc.codigo = 'resiliente_10'), 0) + 1));
    END IF;

    RETURN v_notif;
END $function$;

CREATE OR REPLACE FUNCTION public._gamif_on_test_finalizado(p_uid uuid, p_test_id uuid, p_tipo text)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE v_notif jsonb;
BEGIN
    v_notif := COALESCE(_gamif_actualizar_racha(p_uid), '[]'::jsonb);

    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'diario_test_1', 1));
    v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto_distintos(
        p_uid, 'semanal_5_tests_distintos', p_test_id::text));

    IF p_tipo = 'simulacro' THEN
        v_notif := _gamif_push_logro(v_notif, _gamif_bump_reto(p_uid, 'semanal_simulacro_1', 1));
    END IF;

    RETURN v_notif;
END $function$;

CREATE OR REPLACE FUNCTION public._gamif_periodo_inicio(p_periodo text)
 RETURNS date
 LANGUAGE sql
 STABLE
AS $function$
    SELECT CASE p_periodo
        WHEN 'diario'  THEN hoy_madrid()
        WHEN 'semanal' THEN (date_trunc('week',  hoy_madrid()))::date
        WHEN 'mensual' THEN (date_trunc('month', hoy_madrid()))::date
    END;
$function$;

CREATE OR REPLACE FUNCTION public._gamif_push_logro(p_acc jsonb, p_row jsonb)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
AS $function$
    SELECT CASE WHEN p_row IS NULL THEN p_acc
                ELSE COALESCE(p_acc, '[]'::jsonb) || jsonb_build_array(p_row) END;
$function$;

CREATE OR REPLACE FUNCTION public._gamif_sumar_xp(p_uid uuid, p_xp integer)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF p_xp IS NULL OR p_xp = 0 THEN RETURN; END IF;
    INSERT INTO usuario_gamificacion(usuario_id, xp_total, actualizado_en)
    VALUES (p_uid, GREATEST(p_xp, 0), now())
    ON CONFLICT (usuario_id) DO UPDATE
        SET xp_total       = usuario_gamificacion.xp_total + EXCLUDED.xp_total,
            actualizado_en = now();
END $function$;

CREATE OR REPLACE FUNCTION public._hash_pregunta(p_enunciado text, p_opciones jsonb)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
    SELECT md5(lower(btrim(p_enunciado)) || '|' || lower(p_opciones::text));
$function$;

CREATE OR REPLACE FUNCTION public._normalizar_opciones(p_opciones jsonb, p_idx integer DEFAULT 1)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
DECLARE v_opc jsonb;
BEGIN
    IF jsonb_typeof(p_opciones) IS DISTINCT FROM 'array'
       OR jsonb_array_length(p_opciones) < 2 THEN
        RAISE EXCEPTION 'pregunta_invalida'
            USING DETAIL = 'Pregunta ' || p_idx || ': "opciones" debe ser un array de al menos 2 elementos.';
    END IF;
    IF jsonb_typeof(p_opciones->0) = 'string' THEN
        IF EXISTS (SELECT 1 FROM jsonb_array_elements(p_opciones) e
                    WHERE jsonb_typeof(e) <> 'string' OR btrim(e #>> '{}') = '') THEN
            RAISE EXCEPTION 'pregunta_invalida'
                USING DETAIL = 'Pregunta ' || p_idx || ': todas las opciones deben ser textos no vacíos.';
        END IF;
        SELECT jsonb_agg(jsonb_build_object('texto', btrim(t), 'correcta', i = 1) ORDER BY i)
          INTO v_opc
          FROM jsonb_array_elements_text(p_opciones) WITH ORDINALITY AS x(t, i);
    ELSE
        IF EXISTS (SELECT 1 FROM jsonb_array_elements(p_opciones) e
                    WHERE jsonb_typeof(e) <> 'object'
                       OR btrim(COALESCE(e->>'texto', '')) = ''
                       OR jsonb_typeof(e->'correcta') IS DISTINCT FROM 'boolean') THEN
            RAISE EXCEPTION 'pregunta_invalida'
                USING DETAIL = 'Pregunta ' || p_idx || ': cada opción debe ser {"texto": "...", "correcta": true|false}.';
        END IF;
        IF NOT EXISTS (SELECT 1 FROM jsonb_array_elements(p_opciones) e WHERE (e->>'correcta')::boolean) THEN
            RAISE EXCEPTION 'pregunta_invalida'
                USING DETAIL = 'Pregunta ' || p_idx || ': ninguna opción está marcada como correcta.';
        END IF;
        SELECT jsonb_agg(jsonb_build_object('texto', btrim(e->>'texto'), 'correcta', (e->>'correcta')::boolean) ORDER BY i)
          INTO v_opc
          FROM jsonb_array_elements(p_opciones) WITH ORDINALITY AS x(e, i);
    END IF;
    RETURN v_opc;
END $function$;

CREATE OR REPLACE FUNCTION public._normalizar_preguntas(p_preguntas jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
DECLARE
    v_preguntas jsonb := p_preguntas;
    v_preg      jsonb;
    v_opc       jsonb;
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
        v_opc := _normalizar_opciones(v_preg->'opciones', v_idx);
        v_salida := v_salida || jsonb_build_array(jsonb_build_object(
            'pregunta',    btrim(v_preg->>'pregunta'),
            'opciones',    v_opc,
            'explicacion', NULLIF(btrim(COALESCE(v_preg->>'explicacion', '')), ''),
            'etiquetas',   CASE WHEN jsonb_typeof(v_preg->'etiquetas') = 'array'
                                THEN v_preg->'etiquetas' ELSE '[]'::jsonb END
        ));
    END LOOP;
    RETURN v_salida;
END $function$;

CREATE OR REPLACE FUNCTION public._puede_editar_tests()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT es_admin() OR tiene_permiso('test.editar') OR tiene_permiso('test.crear');
$function$;

CREATE OR REPLACE FUNCTION public._puede_ver_test(p_test_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT es_admin() OR tiene_permiso('test.crear') OR EXISTS (
        SELECT 1 FROM test_oposiciones tox
          JOIN usuario_oposiciones uo ON uo.oposicion_id = tox.oposicion_id
         WHERE tox.test_id = p_test_id AND uo.usuario_id = jwt_usuario_id()
    );
$function$;

CREATE OR REPLACE FUNCTION public._push_en_ventana()
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_cfg jsonb := push_config_worker();
    v_h   int := extract(hour FROM (now() AT TIME ZONE (v_cfg->>'tz')))::int;
BEGIN
    RETURN v_h >= (v_cfg->>'ventana_ini')::int
       AND v_h <  (v_cfg->>'ventana_fin')::int;
END $function$;

CREATE OR REPLACE FUNCTION public._test_de_oposicion_por_titulo(p_oposicion_id uuid, p_titulo text)
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT t.id
      FROM tests t JOIN test_oposiciones tox ON tox.test_id = t.id
     WHERE tox.oposicion_id = p_oposicion_id
       AND lower(btrim(t.titulo)) = lower(btrim(p_titulo))
     ORDER BY t.creado_en
     LIMIT 1;
$function$;

CREATE OR REPLACE FUNCTION public.asignar_rol(p_usuario_id uuid, p_rol_id text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT es_admin() THEN RAISE EXCEPTION 'permiso_denegado'; END IF;
    INSERT INTO usuario_roles(usuario_id, rol_id)
    VALUES (p_usuario_id, p_rol_id)
    ON CONFLICT DO NOTHING;
END $function$;

CREATE OR REPLACE FUNCTION public.asignar_tests_a_oposiciones(p_test_ids uuid[], p_oposicion_ids uuid[])
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_nuevos int;
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    WITH ins AS (
        INSERT INTO test_oposiciones(test_id, oposicion_id)
        SELECT tid, oid
        FROM   UNNEST(COALESCE(p_test_ids,      '{}'::uuid[])) tid
        CROSS JOIN UNNEST(COALESCE(p_oposicion_ids, '{}'::uuid[])) oid
        ON CONFLICT DO NOTHING
        RETURNING 1
    )
    SELECT count(*)::int INTO v_nuevos FROM ins;
    RETURN v_nuevos;
END $function$;

CREATE OR REPLACE FUNCTION public.borrar_etiqueta(p_nombre text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF NOT (tiene_permiso('etiqueta.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;
    DELETE FROM catalogo_etiquetas WHERE nombre = p_nombre;
    UPDATE preguntas
       SET etiquetas            = array_remove(etiquetas, p_nombre),
           etiquetas_manuales   = array_remove(etiquetas_manuales, p_nombre),
           etiquetas_bloqueadas = array_remove(etiquetas_bloqueadas, p_nombre),
           actualizado_en       = now()
     WHERE p_nombre = ANY(etiquetas)
        OR p_nombre = ANY(etiquetas_manuales)
        OR p_nombre = ANY(etiquetas_bloqueadas);
    UPDATE tests
       SET etiquetas            = array_remove(etiquetas, p_nombre),
           etiquetas_manuales   = array_remove(etiquetas_manuales, p_nombre),
           etiquetas_bloqueadas = array_remove(etiquetas_bloqueadas, p_nombre)
     WHERE p_nombre = ANY(etiquetas)
        OR p_nombre = ANY(etiquetas_manuales)
        OR p_nombre = ANY(etiquetas_bloqueadas);
END $function$;

CREATE OR REPLACE FUNCTION public.borrar_oposicion(p_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT es_admin() THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    DELETE FROM oposiciones WHERE id = p_id;
END $function$;

CREATE OR REPLACE FUNCTION public.borrar_pregunta(p_pregunta_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_tests int;
BEGIN
    IF NOT (es_admin() OR tiene_permiso('pregunta.borrar')) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM preguntas WHERE id = p_pregunta_id) THEN
        RAISE EXCEPTION 'pregunta_no_encontrada';
    END IF;

    SELECT count(*) INTO v_tests FROM test_preguntas WHERE pregunta_id = p_pregunta_id;

    -- ON DELETE CASCADE limpia test_preguntas, respuestas, marcadores
    -- (fallos y favoritas) y repasos de todos los usuarios.
    DELETE FROM preguntas WHERE id = p_pregunta_id;

    RETURN jsonb_build_object('id', p_pregunta_id, 'tests_afectados', v_tests);
END $function$;

CREATE OR REPLACE FUNCTION public.borrar_push_suscripcion(p_endpoint text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF jwt_usuario_id() IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;
    DELETE FROM push_suscripciones
     WHERE endpoint = p_endpoint AND usuario_id = jwt_usuario_id();
END $function$;

CREATE OR REPLACE FUNCTION public.borrar_ruta_vistas(p_ruta text)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE v_n int;
BEGIN
    IF NOT (tiene_permiso('teoria.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;
    DELETE FROM ficheros_vistas
     WHERE ruta = p_ruta OR ruta LIKE p_ruta || '/%';
    GET DIAGNOSTICS v_n = ROW_COUNT;
    RETURN v_n;
END $function$;

CREATE OR REPLACE FUNCTION public.borrar_test_y_preguntas(p_test_id uuid, p_borrar_preguntas boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_es_admin           boolean := es_admin();
    v_autor              uuid;
    v_preguntas_borradas int := 0;
    v_preguntas_compartidas int := 0;
BEGIN
    SELECT autor_id INTO v_autor FROM tests WHERE id = p_test_id;
    IF v_autor IS NULL THEN RAISE EXCEPTION 'test_no_encontrado'; END IF;

    IF NOT (v_es_admin OR v_autor = jwt_usuario_id() OR tiene_permiso('test.borrar')) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    IF p_borrar_preguntas THEN
        -- Cuenta cuántas son compartidas (solo para devolverlo en el resumen).
        SELECT count(*) INTO v_preguntas_compartidas
          FROM test_preguntas tp
         WHERE tp.test_id = p_test_id
           AND EXISTS (
               SELECT 1 FROM test_preguntas tp2
                WHERE tp2.pregunta_id = tp.pregunta_id
                  AND tp2.test_id <> p_test_id
           );

        -- Borra las exclusivas. ON DELETE CASCADE de test_preguntas se
        -- encarga de limpiar las entradas residuales.
        WITH exclusivas AS (
            SELECT tp.pregunta_id
              FROM test_preguntas tp
             WHERE tp.test_id = p_test_id
               AND NOT EXISTS (
                   SELECT 1 FROM test_preguntas tp2
                    WHERE tp2.pregunta_id = tp.pregunta_id
                      AND tp2.test_id <> p_test_id
               )
        )
        DELETE FROM preguntas p
         USING exclusivas e
         WHERE p.id = e.pregunta_id;
        GET DIAGNOSTICS v_preguntas_borradas = ROW_COUNT;
    END IF;

    DELETE FROM tests WHERE id = p_test_id;

    RETURN jsonb_build_object(
        'test_id',                  p_test_id,
        'preguntas_borradas',       v_preguntas_borradas,
        'preguntas_compartidas',    v_preguntas_compartidas
    );
END $function$;

CREATE OR REPLACE FUNCTION public.buscar_preguntas(p_q text, p_lim integer DEFAULT 20, p_etiqueta text DEFAULT NULL::text)
 RETURNS TABLE(id uuid, enunciado text, score real, etiquetas text[])
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_etiq_expandidas text[];
BEGIN
    IF p_etiqueta IS NOT NULL AND p_etiqueta <> '' THEN
        v_etiq_expandidas := etiqueta_y_descendientes(p_etiqueta);
    END IF;

    RETURN QUERY
    SELECT p.id, p.enunciado,
           similarity(p.enunciado, p_q) AS score,
           p.etiquetas
      FROM preguntas p
     WHERE (p_q IS NULL OR p_q = '' OR p.enunciado %> p_q)
       AND (
            v_etiq_expandidas IS NULL
            OR p.etiquetas && v_etiq_expandidas
       )
     ORDER BY similarity(p.enunciado, p_q) DESC NULLS LAST
     LIMIT p_lim;
END $function$;

CREATE OR REPLACE FUNCTION public.buscar_preguntas_multi(p_q text, p_lim integer DEFAULT 40, p_etiquetas text[] DEFAULT NULL::text[])
 RETURNS TABLE(id uuid, enunciado text, score real, etiquetas text[])
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_expandidas text[];
BEGIN
    IF p_etiquetas IS NOT NULL AND cardinality(p_etiquetas) > 0 THEN
        SELECT COALESCE(array_agg(DISTINCT e), '{}'::text[]) INTO v_expandidas
          FROM unnest(p_etiquetas) AS t
               CROSS JOIN LATERAL unnest(etiqueta_y_descendientes(t)) AS e;
    END IF;

    RETURN QUERY
    SELECT p.id, p.enunciado,
           similarity(p.enunciado, p_q) AS score,
           p.etiquetas
      FROM preguntas p
     WHERE (p_q IS NULL OR p_q = '' OR p.enunciado %> p_q)
       AND (
            v_expandidas IS NULL
            OR p.etiquetas && v_expandidas
       )
     ORDER BY similarity(p.enunciado, p_q) DESC NULLS LAST
     LIMIT p_lim;
END $function$;

CREATE OR REPLACE FUNCTION public.canjear_codigo_telegram(p_codigo text, p_chat_id text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_uid uuid;
BEGIN
    DELETE FROM codigos_vinculacion_telegram WHERE expira_en < now();
    SELECT usuario_id INTO v_uid FROM codigos_vinculacion_telegram
      WHERE codigo = p_codigo AND expira_en > now();
    IF v_uid IS NULL THEN RAISE EXCEPTION 'codigo_invalido'; END IF;
    UPDATE usuarios SET chat_id = p_chat_id WHERE id = v_uid;
    DELETE FROM codigos_vinculacion_telegram WHERE codigo = p_codigo;
    RETURN v_uid;
END $function$;

CREATE OR REPLACE FUNCTION public.clasificar_test(p_test_id uuid)
 RETURNS text[]
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_titulo      text;
    v_descr       text;
    v_bloq_test   text[];
    v_etiq_nuevas text[];
BEGIN
    SELECT titulo, descripcion, etiquetas_bloqueadas
      INTO v_titulo, v_descr, v_bloq_test
      FROM tests WHERE id = p_test_id;
    IF v_titulo IS NULL THEN RETURN '{}'::text[]; END IF;

    SELECT array_agg(DISTINCT c.nombre) INTO v_etiq_nuevas
      FROM catalogo_etiquetas c
     WHERE (v_titulo ILIKE '%' || c.nombre || '%'
        OR (v_descr IS NOT NULL AND v_descr ILIKE '%' || c.nombre || '%')
        OR EXISTS (
            SELECT 1 FROM unnest(c.palabras_clave) kw
            WHERE v_titulo ILIKE '%' || kw || '%'
               OR (v_descr IS NOT NULL AND v_descr ILIKE '%' || kw || '%')
        ))
       AND c.nombre <> ALL(COALESCE(v_bloq_test, '{}'::text[]));

    IF v_etiq_nuevas IS NULL OR cardinality(v_etiq_nuevas) = 0 THEN
        RETURN '{}'::text[];
    END IF;

    UPDATE tests SET etiquetas = ARRAY(
        SELECT DISTINCT e FROM unnest(etiquetas || v_etiq_nuevas) AS e
        WHERE e <> ALL(COALESCE(v_bloq_test, '{}'::text[]))
    ) WHERE id = p_test_id;

    UPDATE preguntas
       SET etiquetas = ARRAY(
               SELECT DISTINCT e
                 FROM unnest(preguntas.etiquetas || v_etiq_nuevas) AS e
                WHERE e <> ALL(COALESCE(preguntas.etiquetas_bloqueadas, '{}'::text[]))
                  AND e <> ALL(COALESCE(v_bloq_test, '{}'::text[]))
           ),
           actualizado_en = now()
     WHERE id IN (SELECT pregunta_id FROM test_preguntas WHERE test_id = p_test_id);

    RETURN v_etiq_nuevas;
END $function$;

CREATE OR REPLACE FUNCTION public.crear_etiqueta(p_nombre text, p_descripcion text)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE v jsonb;
BEGIN
    IF NOT (tiene_permiso('etiqueta.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;
    p_nombre := lower(btrim(p_nombre));
    IF length(p_nombre) = 0 THEN RAISE EXCEPTION 'nombre_vacio'; END IF;
    INSERT INTO catalogo_etiquetas(nombre, descripcion)
    VALUES (p_nombre, NULLIF(btrim(p_descripcion), ''))
    ON CONFLICT (nombre) DO UPDATE
        SET descripcion = EXCLUDED.descripcion;
    SELECT to_jsonb(c) INTO v FROM catalogo_etiquetas c WHERE nombre = p_nombre;
    RETURN v;
END $function$;

CREATE OR REPLACE FUNCTION public.crear_etiqueta(p_nombre text, p_descripcion text, p_palabras_clave text[] DEFAULT '{}'::text[], p_padre text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v jsonb;
    v_padre text;
BEGIN
    IF NOT (tiene_permiso('etiqueta.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    p_nombre := lower(btrim(p_nombre));
    IF length(p_nombre) = 0 THEN RAISE EXCEPTION 'nombre_vacio'; END IF;

    v_padre := NULLIF(lower(btrim(COALESCE(p_padre, ''))), '');

    IF v_padre IS NOT NULL THEN
        IF v_padre = p_nombre THEN
            RAISE EXCEPTION 'padre_no_puede_ser_misma_etiqueta';
        END IF;
        IF NOT EXISTS (SELECT 1 FROM catalogo_etiquetas WHERE nombre = v_padre) THEN
            RAISE EXCEPTION 'padre_no_existe: %', v_padre;
        END IF;
        -- Evita ciclos: el padre propuesto no puede ser descendiente nuestro.
        IF v_padre = ANY(etiqueta_y_descendientes(p_nombre)) THEN
            RAISE EXCEPTION 'ciclo_jerarquia';
        END IF;
    END IF;

    INSERT INTO catalogo_etiquetas(nombre, descripcion, palabras_clave, padre)
    VALUES (
        p_nombre,
        NULLIF(btrim(p_descripcion), ''),
        COALESCE(p_palabras_clave, '{}'),
        v_padre
    )
    ON CONFLICT (nombre) DO UPDATE
        SET descripcion    = EXCLUDED.descripcion,
            palabras_clave = EXCLUDED.palabras_clave,
            padre          = EXCLUDED.padre;

    SELECT to_jsonb(c) INTO v FROM catalogo_etiquetas c WHERE nombre = p_nombre;
    RETURN v;
END $function$;

CREATE OR REPLACE FUNCTION public.crear_mega_test(p_titulo text, p_test_ids uuid[])
 RETURNS uuid
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_test uuid;
    v_pos int := 0;
    v_qid uuid;
BEGIN
    IF NOT (tiene_permiso('test.crear') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    INSERT INTO tests(titulo, tipo) VALUES (p_titulo, 'mega')
    RETURNING id INTO v_test;

    FOR v_qid IN
        SELECT DISTINCT tp.pregunta_id FROM test_preguntas tp
        WHERE tp.test_id = ANY(p_test_ids)
        ORDER BY tp.pregunta_id
    LOOP
        v_pos := v_pos + 1;
        INSERT INTO test_preguntas(test_id, pregunta_id, posicion)
        VALUES (v_test, v_qid, v_pos);
    END LOOP;

    RETURN v_test;
END $function$;

CREATE OR REPLACE FUNCTION public.crear_oposicion(p_nombre text, p_descripcion text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_id uuid;
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    INSERT INTO oposiciones(nombre, descripcion)
    VALUES (trim(p_nombre), NULLIF(trim(p_descripcion), ''))
    RETURNING id INTO v_id;
    RETURN jsonb_build_object('id', v_id);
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

CREATE OR REPLACE FUNCTION public.descargar_todos_los_tests()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT COALESCE(jsonb_agg(descargar_test(id) ORDER BY creado_en), '[]'::jsonb)
    FROM tests
    WHERE autor_id = jwt_usuario_id() OR publico OR es_admin();
$function$;

CREATE OR REPLACE FUNCTION public.descartar_intento(p_intento_id uuid)
 RETURNS void
 LANGUAGE sql
AS $function$
    DELETE FROM intentos WHERE id = p_intento_id;
$function$;

CREATE OR REPLACE FUNCTION public.editar_oposicion(p_id uuid, p_nombre text, p_descripcion text DEFAULT NULL::text, p_activa boolean DEFAULT NULL::boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    UPDATE oposiciones
       SET nombre      = COALESCE(NULLIF(trim(p_nombre), ''), nombre),
           descripcion = COALESCE(NULLIF(trim(p_descripcion), ''), descripcion),
           activa      = COALESCE(p_activa, activa)
     WHERE id = p_id;
END $function$;

CREATE OR REPLACE FUNCTION public.editar_pregunta(p_pregunta_id uuid, p_enunciado text DEFAULT NULL::text, p_opciones jsonb DEFAULT NULL::jsonb, p_explicacion text DEFAULT NULL::text, p_etiquetas text[] DEFAULT NULL::text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_enun text;
    v_opc  jsonb;
BEGIN
    IF NOT (es_admin() OR tiene_permiso('pregunta.editar')) THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    SELECT enunciado, opciones INTO v_enun, v_opc FROM preguntas WHERE id = p_pregunta_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'pregunta_no_encontrada'; END IF;
    IF p_enunciado IS NOT NULL THEN
        IF btrim(p_enunciado) = '' THEN
            RAISE EXCEPTION 'pregunta_invalida' USING DETAIL = 'El enunciado no puede quedar vacío.';
        END IF;
        v_enun := btrim(p_enunciado);
    END IF;
    IF p_opciones IS NOT NULL THEN
        v_opc := _normalizar_opciones(p_opciones, 1);
    END IF;
    IF EXISTS (SELECT 1 FROM preguntas WHERE hash_contenido = _hash_pregunta(v_enun, v_opc)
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
            'id', p.id, 'pregunta', p.enunciado, 'opciones', p.opciones,
            'explicacion', p.explicacion, 'etiquetas', p.etiquetas,
            'tests', COALESCE((SELECT jsonb_agg(jsonb_build_object('id', t.id, 'titulo', t.titulo))
                                 FROM test_preguntas tp JOIN tests t ON t.id = tp.test_id
                                WHERE tp.pregunta_id = p.id), '[]'::jsonb))
          FROM preguntas p WHERE p.id = p_pregunta_id);
END $function$;

CREATE OR REPLACE FUNCTION public.editar_test(p_test_id uuid, p_titulo text DEFAULT NULL::text, p_descripcion text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_titulo text := NULLIF(btrim(COALESCE(p_titulo, '')), '');
BEGIN
    IF NOT _puede_editar_tests() THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    IF NOT EXISTS (SELECT 1 FROM tests WHERE id = p_test_id) THEN
        RAISE EXCEPTION 'test_no_encontrado';
    END IF;
    IF v_titulo IS NOT NULL AND EXISTS (
        SELECT 1
          FROM test_oposiciones mia
          JOIN test_oposiciones otra ON otra.oposicion_id = mia.oposicion_id AND otra.test_id <> p_test_id
          JOIN tests t ON t.id = otra.test_id
         WHERE mia.test_id = p_test_id AND lower(btrim(t.titulo)) = lower(v_titulo)
    ) THEN
        RAISE EXCEPTION 'test_duplicado'
            USING HINT = 'Ya existe un test con ese nombre en una de sus oposiciones.';
    END IF;
    UPDATE tests
       SET titulo      = COALESCE(v_titulo, titulo),
           descripcion = CASE WHEN p_descripcion IS NULL THEN descripcion
                              ELSE NULLIF(btrim(p_descripcion), '') END
     WHERE id = p_test_id;
    RETURN (SELECT jsonb_build_object('id', id, 'titulo', titulo, 'descripcion', descripcion)
              FROM tests WHERE id = p_test_id);
END $function$;

CREATE OR REPLACE FUNCTION public.elegir_mis_oposiciones(p_oposicion_ids uuid[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_user   uuid := jwt_usuario_id();
    v_admin  boolean := es_admin();
    v_limite int := 3;
    v_ids    uuid[] := COALESCE(p_oposicion_ids, '{}'::uuid[]);
    v_n      int    := coalesce(array_length(v_ids, 1), 0);
BEGIN
    IF v_user IS NULL THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    IF v_n = 0 THEN RAISE EXCEPTION 'sin_seleccion'; END IF;

    -- Solo el primer onboarding: si ya tiene asignaciones, denegar.
    IF NOT v_admin AND EXISTS (
        SELECT 1 FROM usuario_oposiciones WHERE usuario_id = v_user
    ) THEN
        RAISE EXCEPTION 'ya_tiene_oposiciones';
    END IF;

    IF NOT v_admin AND v_n > v_limite THEN
        RAISE EXCEPTION 'demasiadas_oposiciones' USING HINT = format('Máximo %s', v_limite);
    END IF;

    -- Todas deben existir y estar activas.
    IF EXISTS (
        SELECT 1
        FROM UNNEST(v_ids) x(id)
        WHERE NOT EXISTS (SELECT 1 FROM oposiciones o
                          WHERE o.id = x.id AND o.activa)
    ) THEN
        RAISE EXCEPTION 'oposicion_no_valida';
    END IF;

    INSERT INTO usuario_oposiciones(usuario_id, oposicion_id)
    SELECT v_user, oid
    FROM UNNEST(v_ids) oid
    ON CONFLICT DO NOTHING;
END $function$;

CREATE OR REPLACE FUNCTION public.encolar_embedding_etiqueta()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    INSERT INTO cola_embeddings(entidad, entidad_id)
    VALUES ('etiqueta', NEW.nombre);
    PERFORM pg_notify('embeddings', 'etiqueta:' || NEW.nombre);
    RETURN NEW;
END $function$;

CREATE OR REPLACE FUNCTION public.encolar_embedding_pregunta()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    INSERT INTO cola_embeddings(entidad, entidad_id)
    VALUES ('pregunta', NEW.id::text);
    PERFORM pg_notify('embeddings', 'pregunta:' || NEW.id::text);
    RETURN NEW;
END $function$;

CREATE OR REPLACE FUNCTION public.encolar_revectorizado_total()
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE v_n int;
BEGIN
    IF NOT (tiene_permiso('etiqueta.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;
    INSERT INTO cola_embeddings(entidad, entidad_id)
    SELECT 'pregunta', id::text FROM preguntas;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    PERFORM pg_notify('embeddings', 'bulk');
    RETURN v_n;
END $function$;

CREATE OR REPLACE FUNCTION public.es_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT 'admin' = ANY (jwt_roles());
$function$;

CREATE OR REPLACE FUNCTION public.estado_embeddings()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'preguntas_total',         (SELECT count(*) FROM preguntas),
        'preguntas_vectorizadas',  (SELECT count(*) FROM preguntas
                                    WHERE embedding IS NOT NULL),
        'etiquetas_total',         (SELECT count(*) FROM catalogo_etiquetas),
        'etiquetas_vectorizadas',  (SELECT count(*) FROM catalogo_etiquetas
                                    WHERE embedding IS NOT NULL),
        'cola_pendiente',          (SELECT count(*) FROM cola_embeddings
                                    WHERE procesado_en IS NULL)
    );
$function$;

CREATE OR REPLACE FUNCTION public.etiqueta_y_descendientes(p_nombre text)
 RETURNS text[]
 LANGUAGE sql
 STABLE
AS $function$
    WITH RECURSIVE arbol AS (
        SELECT nombre FROM catalogo_etiquetas WHERE nombre = p_nombre
        UNION ALL
        SELECT c.nombre
          FROM catalogo_etiquetas c
          JOIN arbol a ON c.padre = a.nombre
    )
    SELECT COALESCE(array_agg(nombre), ARRAY[p_nombre])
      FROM arbol;
$function$;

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
    PERFORM _gamif_on_test_finalizado(v_uid, v_test_id, COALESCE(v_tipo, 'manual'));

    v_desglose := _gamif_desglose_test(p_intento_id);
    v_xp := COALESCE((v_desglose->>'xp')::int, 0);
    IF v_xp > 0 THEN
        PERFORM _gamif_sumar_xp(v_uid, v_xp);
    END IF;

    RETURN v_desglose;
END $function$;

CREATE OR REPLACE FUNCTION public.firmar_jwt(payload jsonb, secret text)
 RETURNS text
 LANGUAGE sql
AS $function$
    WITH partes AS (
        SELECT url_b64(convert_to('{"alg":"HS256","typ":"JWT"}', 'utf8'))
               || '.' ||
               url_b64(convert_to(payload::text, 'utf8')) AS si
    )
    SELECT partes.si || '.' ||
           url_b64(hmac(partes.si::bytea, secret::bytea, 'sha256'))
    FROM partes;
$function$;

CREATE OR REPLACE FUNCTION public.generar_codigo_telegram()
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_uid uuid := jwt_usuario_id();
    v_cod text;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;
    v_cod := lpad((floor(random()*1000000))::text, 6, '0');
    INSERT INTO codigos_vinculacion_telegram(codigo, usuario_id, expira_en)
    VALUES (v_cod, v_uid, now() + interval '10 minutes');
    RETURN v_cod;
END $function$;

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
    LIMIT p_n;

    RETURN v_test;
END $function$;

CREATE OR REPLACE FUNCTION public.guardar_push_suscripcion(p_endpoint text, p_p256dh text, p_auth text, p_ua text DEFAULT NULL::text, p_tz text DEFAULT 'Europe/Madrid'::text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
DECLARE v_uid uuid := jwt_usuario_id();
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;
    IF length(p_endpoint) = 0 OR length(p_p256dh) = 0 OR length(p_auth) = 0 THEN
        RAISE EXCEPTION 'suscripcion_invalida';
    END IF;
    INSERT INTO push_suscripciones(endpoint, usuario_id, p256dh, auth, ua, tz)
    VALUES (p_endpoint, v_uid, p_p256dh, p_auth, p_ua, COALESCE(p_tz,'Europe/Madrid'))
    ON CONFLICT (endpoint) DO UPDATE
        SET usuario_id   = EXCLUDED.usuario_id,
            p256dh       = EXCLUDED.p256dh,
            auth         = EXCLUDED.auth,
            ua           = EXCLUDED.ua,
            tz           = EXCLUDED.tz,
            activa       = true,
            ultimo_error = NULL;
END $function$;

CREATE OR REPLACE FUNCTION public.hoy_madrid()
 RETURNS date
 LANGUAGE sql
 STABLE
AS $function$
    SELECT (now() AT TIME ZONE 'Europe/Madrid')::date;
$function$;

CREATE OR REPLACE FUNCTION public.importar_etiquetas(p_json jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_item      jsonb;
    v_pendientes jsonb[];
    v_next_pend jsonb[];
    v_nombre    text;
    v_descr     text;
    v_padre     text;
    v_pcs       text[];
    v_result    jsonb := '[]'::jsonb;
    v_existia   boolean;
    v_pass      int := 0;
    v_max_pass  int := 20;
BEGIN
    IF NOT (tiene_permiso('etiqueta.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    IF p_json IS NULL OR jsonb_typeof(p_json) <> 'array' THEN
        RAISE EXCEPTION 'json_debe_ser_array';
    END IF;

    SELECT array_agg(x) INTO v_pendientes
      FROM jsonb_array_elements(p_json) x;
    IF v_pendientes IS NULL THEN
        RETURN jsonb_build_object('procesadas', 0, 'items', '[]'::jsonb);
    END IF;

    LOOP
        v_pass := v_pass + 1;
        EXIT WHEN v_pass > v_max_pass;
        v_next_pend := '{}'::jsonb[];

        FOREACH v_item IN ARRAY v_pendientes LOOP
            v_nombre := lower(btrim(COALESCE(v_item->>'nombre', '')));
            v_descr  := NULLIF(btrim(COALESCE(v_item->>'descripcion','')), '');
            v_padre  := NULLIF(lower(btrim(COALESCE(v_item->>'padre',''))), '');
            v_pcs    := COALESCE(
                ARRAY(SELECT lower(btrim(x))
                        FROM jsonb_array_elements_text(
                              COALESCE(v_item->'palabras_clave', '[]'::jsonb)
                        ) x
                       WHERE btrim(x) <> ''),
                '{}'::text[]
            );

            IF v_nombre = '' THEN
                v_result := v_result || jsonb_build_object(
                    'nombre', v_item->>'nombre',
                    'estado', 'error',
                    'motivo', 'nombre_vacio'
                );
                CONTINUE;
            END IF;

            IF v_padre IS NOT NULL
               AND NOT EXISTS (SELECT 1 FROM catalogo_etiquetas WHERE nombre = v_padre)
            THEN
                v_next_pend := array_append(v_next_pend, v_item);
                CONTINUE;
            END IF;

            IF v_padre IS NOT NULL AND v_padre = v_nombre THEN
                v_result := v_result || jsonb_build_object(
                    'nombre', v_nombre,
                    'estado', 'error',
                    'motivo', 'padre_no_puede_ser_misma_etiqueta'
                );
                CONTINUE;
            END IF;

            IF v_padre IS NOT NULL
               AND v_padre = ANY(etiqueta_y_descendientes(v_nombre))
            THEN
                v_result := v_result || jsonb_build_object(
                    'nombre', v_nombre,
                    'estado', 'error',
                    'motivo', 'ciclo_jerarquia'
                );
                CONTINUE;
            END IF;

            SELECT EXISTS(SELECT 1 FROM catalogo_etiquetas WHERE nombre = v_nombre)
              INTO v_existia;

            INSERT INTO catalogo_etiquetas(nombre, descripcion, palabras_clave, padre)
            VALUES (v_nombre, v_descr, v_pcs, v_padre)
            ON CONFLICT (nombre) DO UPDATE
                SET descripcion    = EXCLUDED.descripcion,
                    palabras_clave = EXCLUDED.palabras_clave,
                    padre          = EXCLUDED.padre;

            v_result := v_result || jsonb_build_object(
                'nombre', v_nombre,
                'estado', CASE WHEN v_existia THEN 'actualizada' ELSE 'creada' END
            );
        END LOOP;

        EXIT WHEN cardinality(v_next_pend) = 0
               OR cardinality(v_next_pend) = cardinality(v_pendientes);
        v_pendientes := v_next_pend;
    END LOOP;

    IF v_next_pend IS NOT NULL AND cardinality(v_next_pend) > 0 THEN
        FOREACH v_item IN ARRAY v_next_pend LOOP
            v_result := v_result || jsonb_build_object(
                'nombre', lower(btrim(COALESCE(v_item->>'nombre',''))),
                'estado', 'error',
                'motivo', 'padre_no_existe: ' || COALESCE(v_item->>'padre','')
            );
        END LOOP;
    END IF;

    RETURN jsonb_build_object(
        'procesadas', jsonb_array_length(v_result),
        'items',      v_result
    );
END $function$;

CREATE OR REPLACE FUNCTION public.importar_test(p_titulo text, p_json jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_test uuid;
    v_preg jsonb;
    v_pid  uuid;
    v_pos  int := 0;
    v_etiq text[];
BEGIN
    IF NOT tiene_permiso('test.crear') THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    INSERT INTO tests(titulo, autor_id) VALUES (p_titulo, jwt_usuario_id())
    RETURNING id INTO v_test;

    FOR v_preg IN SELECT * FROM jsonb_array_elements(p_json) LOOP
        v_etiq := COALESCE(
            ARRAY(SELECT jsonb_array_elements_text(v_preg->'etiquetas')),
            ARRAY[]::text[]
        );

        INSERT INTO preguntas(enunciado, opciones, etiquetas, autor_id)
        VALUES (
            v_preg->>'pregunta',
            v_preg->'opciones',
            v_etiq,
            jwt_usuario_id()
        )
        ON CONFLICT (hash_contenido) DO UPDATE
            SET enunciado = EXCLUDED.enunciado   -- fuerza RETURNING
        RETURNING id INTO v_pid;

        v_pos := v_pos + 1;
        INSERT INTO test_preguntas(test_id, pregunta_id, posicion)
        VALUES (v_test, v_pid, v_pos);
    END LOOP;

    RETURN v_test;
END $function$;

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
BEGIN
    IF NOT (tiene_permiso('test.crear') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    INSERT INTO tests(titulo, descripcion) VALUES (p_titulo, p_descripcion)
    RETURNING id INTO v_test;

    FOR v_preg IN SELECT * FROM jsonb_array_elements(p_preguntas) LOOP
        -- Opciones: si es array de strings, las convierto a {texto,correcta}
        -- con la convención antigua "primera = correcta".
        IF jsonb_typeof(v_preg->'opciones'->0) = 'string' THEN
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

        INSERT INTO preguntas(enunciado, opciones, explicacion, etiquetas)
        VALUES (
            v_preg->>'pregunta',
            v_opc,
            NULLIF(v_preg->>'explicacion',''),
            v_etiq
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

CREATE OR REPLACE FUNCTION public.iniciar_intento(p_test_id uuid DEFAULT NULL::uuid, p_tipo text DEFAULT 'quiz'::text, p_nombre text DEFAULT NULL::text, p_question_ids uuid[] DEFAULT '{}'::uuid[])
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE v_id uuid;
BEGIN
    INSERT INTO intentos(test_id, tipo, nombre, question_ids)
    VALUES (p_test_id, p_tipo, p_nombre, p_question_ids)
    RETURNING id INTO v_id;
    RETURN jsonb_build_object('attempt_id', v_id);
END $function$;

CREATE OR REPLACE FUNCTION public.iniciar_sesion(p_username text, p_password text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_usr      usuarios;
    v_roles    text[];
    v_payload  jsonb;
    v_secret   text := current_setting('app.jwt_secret');
BEGIN
    SELECT * INTO v_usr FROM usuarios
      WHERE username = p_username AND activo;
    IF v_usr.password_hash IS NULL
       OR v_usr.password_hash <> crypt(p_password, v_usr.password_hash) THEN
        RAISE EXCEPTION 'credenciales_invalidas';
    END IF;

    SELECT COALESCE(array_agg(rol_id), ARRAY[]::text[])
    INTO v_roles FROM usuario_roles WHERE usuario_id = v_usr.id;

    v_payload := jsonb_build_object(
        'sub',   v_usr.id,
        'role',  'web_user',
        'roles', v_roles,
        'exp',   extract(epoch FROM now() + interval '12 hours')::int
    );
    RETURN firmar_jwt(v_payload, v_secret);
END $function$;

CREATE OR REPLACE FUNCTION public.intento_pendiente(p_tipo text, p_test_id uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_int   intentos;
    v_resp  int;
    v_pend  int;
    v_inval int;
    v_tot_efectivo int;
BEGIN
    SELECT * INTO v_int FROM intentos i
     WHERE i.usuario_id = jwt_usuario_id()
       AND i.finalizado_en IS NULL
       AND i.tipo = p_tipo
       AND (p_test_id IS NULL OR i.test_id = p_test_id)
     ORDER BY i.iniciado_en DESC
     LIMIT 1;

    IF v_int.id IS NULL THEN
        RETURN jsonb_build_object('attempt', NULL);
    END IF;

    SELECT count(*) INTO v_resp
      FROM respuestas r
      JOIN preguntas p ON p.id = r.pregunta_id
     WHERE r.intento_id = v_int.id
       AND p.actualizado_en <= r.respondida_en;

    SELECT count(*) INTO v_inval
      FROM respuestas r
      JOIN preguntas p ON p.id = r.pregunta_id
     WHERE r.intento_id = v_int.id
       AND p.actualizado_en > r.respondida_en;

    SELECT count(*) INTO v_pend
      FROM unnest(v_int.question_ids) AS u(qid)
      JOIN preguntas p ON p.id = u.qid
     WHERE u.qid NOT IN (
        SELECT r.pregunta_id FROM respuestas r
        JOIN preguntas p2 ON p2.id = r.pregunta_id
        WHERE r.intento_id = v_int.id
          AND p2.actualizado_en <= r.respondida_en
     );

    v_tot_efectivo := v_resp + v_pend;

    RETURN jsonb_build_object(
        'attempt', jsonb_build_object(
            'id',              v_int.id,
            'nombre',          v_int.nombre,
            'quiz_id',         v_int.test_id,
            'attempt_type',    v_int.tipo,
            'iniciado_en',     v_int.iniciado_en,
            'respondidas',     v_resp,
            'pendientes',      v_pend,
            'invalidas',       v_inval,
            'total_efectivo',  v_tot_efectivo
        )
    );
END $function$;

CREATE OR REPLACE FUNCTION public.intervalo_repaso(p_caja integer, p_ritmo text)
 RETURNS interval
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_horas numeric;
    v_arr   jsonb;
    v_idx   int;
BEGIN
    v_arr := (SELECT valor->p_ritmo FROM config WHERE clave = 'ritmos_repaso');
    IF v_arr IS NULL THEN
        -- Fallback a 'normal' si el ritmo no existe.
        v_arr := (SELECT valor->'normal' FROM config WHERE clave = 'ritmos_repaso');
    END IF;
    v_idx := LEAST(GREATEST(p_caja, 1), jsonb_array_length(v_arr));
    v_horas := (v_arr->>(v_idx - 1))::numeric;
    RETURN make_interval(hours => v_horas::int);
END $function$;

CREATE OR REPLACE FUNCTION public.jwt_roles()
 RETURNS text[]
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT COALESCE(
        ARRAY(SELECT jsonb_array_elements_text(
            current_setting('request.jwt.claims', true)::jsonb->'roles'
        )),
        ARRAY[]::text[]
    );
$function$;

CREATE OR REPLACE FUNCTION public.jwt_usuario_id()
 RETURNS uuid
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT NULLIF(
        current_setting('request.jwt.claims', true)::jsonb->>'sub',
        ''
    )::uuid;
$function$;

CREATE OR REPLACE FUNCTION public.leer_config()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT COALESCE(jsonb_object_agg(clave, valor), '{}'::jsonb) FROM config;
$function$;

CREATE OR REPLACE FUNCTION public.listar_carpeta_oposiciones()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT COALESCE(jsonb_agg(x ORDER BY x->>'ruta'), '[]'::jsonb) FROM (
        SELECT jsonb_build_object(
            'ruta',              co.ruta,
            'oposicion_ids',     jsonb_agg(co.oposicion_id ORDER BY o.nombre),
            'oposicion_nombres', jsonb_agg(o.nombre        ORDER BY o.nombre)
        ) AS x
        FROM carpeta_oposiciones co
        JOIN oposiciones o ON o.id = co.oposicion_id
        GROUP BY co.ruta
    ) t;
$function$;

CREATE OR REPLACE FUNCTION public.listar_etiquetas(p_oposicion_id uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'nombre',         c.nombre,
        'descripcion',    c.descripcion,
        'palabras_clave', c.palabras_clave,
        'padre',          c.padre,
        'num_hijas',      (SELECT count(*) FROM catalogo_etiquetas h WHERE h.padre = c.nombre),
        'creada_en',      c.creado_en,
        'vectorizada',    c.embedding IS NOT NULL,
        'num_preguntas',  (SELECT count(*) FROM preguntas WHERE c.nombre = ANY(etiquetas)),
        'num_tests',      (SELECT count(*) FROM tests     WHERE c.nombre = ANY(etiquetas))
    ) ORDER BY c.nombre), '[]'::jsonb)
    FROM catalogo_etiquetas c
    WHERE p_oposicion_id IS NULL
       OR EXISTS (
              SELECT 1
                FROM tests t
                JOIN test_oposiciones tox ON tox.test_id = t.id
               WHERE tox.oposicion_id = p_oposicion_id
                 AND c.nombre = ANY(t.etiquetas)
          );
$function$;

CREATE OR REPLACE FUNCTION public.listar_oposiciones_admin()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    RETURN COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
            'id',           o.id,
            'nombre',       o.nombre,
            'descripcion',  o.descripcion,
            'activa',       o.activa,
            'num_tests',    (SELECT count(*) FROM test_oposiciones     WHERE oposicion_id = o.id),
            'num_usuarios', (SELECT count(*) FROM usuario_oposiciones  WHERE oposicion_id = o.id)
        ) ORDER BY o.nombre)
        FROM oposiciones o
    ), '[]'::jsonb);
END $function$;

CREATE OR REPLACE FUNCTION public.listar_roles()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'id',          id,
        'descripcion', descripcion
    ) ORDER BY id), '[]'::jsonb)
    FROM roles;
$function$;

CREATE OR REPLACE FUNCTION public.listar_simulacros()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'simulacros', COALESCE(jsonb_agg(jsonb_build_object(
            'id',                 t.id,
            'nombre',             t.titulo,
            'quiz_id',            t.id,
            'nota_corte_directa', t.nota_corte,
            'escala_maxima',      t.escala_maxima,
            'preguntas_total',    (SELECT count(*) FROM test_preguntas WHERE test_id = t.id)
        ) ORDER BY t.creado_en DESC), '[]'::jsonb)
    )
    FROM tests t WHERE t.tipo = 'simulacro';
$function$;

CREATE OR REPLACE FUNCTION public.listar_tests(p_solo_favoritos boolean DEFAULT false, p_page integer DEFAULT 1, p_size integer DEFAULT 10, p_etiqueta text DEFAULT NULL::text, p_solo_pendientes boolean DEFAULT false, p_orden text DEFAULT 'reciente'::text, p_oposicion_id uuid DEFAULT NULL::uuid, p_busqueda text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_offset int := GREATEST(p_page - 1, 0) * p_size;
    v_total  int;
    v_tests  jsonb;
BEGIN
    WITH base AS (
        SELECT
            t.id, t.titulo, t.descripcion, t.tipo, t.publico,
            t.etiquetas, t.creado_en,
            (SELECT count(*) FROM test_preguntas tp WHERE tp.test_id = t.id) AS num_preguntas,
            (SELECT count(*) FROM intentos i
              WHERE i.test_id = t.id AND i.usuario_id = jwt_usuario_id()) AS num_intentos,
            EXISTS (
                SELECT 1 FROM intentos i
                 WHERE i.test_id = t.id
                   AND i.usuario_id = jwt_usuario_id()
                   AND i.finalizado_en IS NULL
            ) AS tiene_pendiente,
            EXISTS (
                SELECT 1 FROM marcadores m
                 WHERE m.usuario_id = jwt_usuario_id()
                   AND m.tipo = 'test_favorito'
                   AND m.test_id = t.id
            ) AS favorito
        FROM tests t
        WHERE (
              t.publico
              OR t.autor_id = jwt_usuario_id()
              OR es_admin()
              OR EXISTS (SELECT 1
                           FROM test_oposiciones    tox
                           JOIN usuario_oposiciones uo ON uo.oposicion_id = tox.oposicion_id
                          WHERE tox.test_id   = t.id
                            AND uo.usuario_id = jwt_usuario_id())
          )
          AND (p_busqueda IS NULL OR strpos(lower(t.titulo), lower(btrim(p_busqueda))) > 0)
          AND (p_etiqueta IS NULL OR p_etiqueta = ANY(t.etiquetas))
          AND (
              p_oposicion_id IS NULL
              OR EXISTS (SELECT 1 FROM test_oposiciones
                          WHERE test_id = t.id AND oposicion_id = p_oposicion_id)
          )
    ),
    filtrada AS (
        SELECT * FROM base
        WHERE (NOT p_solo_favoritos  OR favorito)
          AND (NOT p_solo_pendientes OR tiene_pendiente)
    )
    SELECT count(*) INTO v_total FROM filtrada;

    WITH base AS (
        SELECT
            t.id, t.titulo, t.descripcion, t.tipo, t.publico,
            t.etiquetas, t.creado_en,
            (SELECT count(*) FROM test_preguntas tp WHERE tp.test_id = t.id) AS num_preguntas,
            (SELECT count(*) FROM intentos i
              WHERE i.test_id = t.id AND i.usuario_id = jwt_usuario_id()) AS num_intentos,
            EXISTS (
                SELECT 1 FROM intentos i
                 WHERE i.test_id = t.id
                   AND i.usuario_id = jwt_usuario_id()
                   AND i.finalizado_en IS NULL
            ) AS tiene_pendiente,
            EXISTS (
                SELECT 1 FROM marcadores m
                 WHERE m.usuario_id = jwt_usuario_id()
                   AND m.tipo = 'test_favorito'
                   AND m.test_id = t.id
            ) AS favorito
        FROM tests t
        WHERE (
              t.publico
              OR t.autor_id = jwt_usuario_id()
              OR es_admin()
              OR EXISTS (SELECT 1
                           FROM test_oposiciones    tox
                           JOIN usuario_oposiciones uo ON uo.oposicion_id = tox.oposicion_id
                          WHERE tox.test_id   = t.id
                            AND uo.usuario_id = jwt_usuario_id())
          )
          AND (p_busqueda IS NULL OR strpos(lower(t.titulo), lower(btrim(p_busqueda))) > 0)
          AND (p_etiqueta IS NULL OR p_etiqueta = ANY(t.etiquetas))
          AND (
              p_oposicion_id IS NULL
              OR EXISTS (SELECT 1 FROM test_oposiciones
                          WHERE test_id = t.id AND oposicion_id = p_oposicion_id)
          )
    )
    SELECT COALESCE(jsonb_agg(row_to_json(x)), '[]'::jsonb) INTO v_tests
    FROM (
        SELECT
            b.id,
            b.titulo       AS title,
            b.descripcion  AS description,
            b.tipo,
            b.publico,
            b.etiquetas,
            b.creado_en    AS created_at,
            b.num_preguntas,
            b.num_intentos,
            b.tiene_pendiente,
            b.favorito
        FROM base b
        WHERE (NOT p_solo_favoritos  OR b.favorito)
          AND (NOT p_solo_pendientes OR b.tiene_pendiente)
        ORDER BY
            (CASE WHEN p_orden = 'intentos_desc' THEN b.num_intentos ELSE NULL END) DESC NULLS LAST,
            (CASE WHEN p_orden = 'intentos_asc'  THEN b.num_intentos ELSE NULL END) ASC  NULLS LAST,
            (CASE WHEN p_orden = 'antiguo'       THEN b.creado_en    ELSE NULL END) ASC  NULLS LAST,
            b.creado_en DESC
        LIMIT p_size OFFSET v_offset
    ) x;

    RETURN jsonb_build_object(
        'tests',       v_tests,
        'page',        p_page,
        'page_size',   p_size,
        'total',       v_total,
        'total_pages', GREATEST(1, (v_total + p_size - 1) / p_size)
    );
END $function$;

CREATE OR REPLACE FUNCTION public.listar_tests_de_oposicion(p_oposicion_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM oposiciones WHERE id = p_oposicion_id) THEN
        RAISE EXCEPTION 'oposicion_no_encontrada'
            USING HINT = 'Lista las oposiciones con /rpc/listar_oposiciones_admin.';
    END IF;
    IF NOT puedo_ver_oposicion(p_oposicion_id) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;

    RETURN COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
            'id',            t.id,
            'titulo',        t.titulo,
            'descripcion',   t.descripcion,
            'num_preguntas', (SELECT count(*) FROM test_preguntas tp WHERE tp.test_id = t.id),
            'creado_en',     t.creado_en
        ) ORDER BY t.creado_en DESC, t.titulo)
        FROM   test_oposiciones tox
        JOIN   tests t ON t.id = tox.test_id
        WHERE  tox.oposicion_id = p_oposicion_id
    ), '[]'::jsonb);
END $function$;

CREATE OR REPLACE FUNCTION public.listar_tests_min()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    RETURN COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
            'id',            t.id,
            'titulo',        t.titulo,
            'etiquetas',     t.etiquetas,
            'num_preguntas', (SELECT count(*) FROM test_preguntas tp WHERE tp.test_id = t.id)
        ) ORDER BY t.titulo)
        FROM tests t
    ), '[]'::jsonb);
END $function$;

CREATE OR REPLACE FUNCTION public.listar_usuarios()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
BEGIN
    IF NOT es_admin() THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;
    RETURN (
        SELECT COALESCE(jsonb_agg(jsonb_build_object(
            'id',         u.id,
            'username',   u.username,
            'email',      u.email,
            'chat_id',    u.chat_id,
            'activo',     u.activo,
            'creado_en',  u.creado_en,
            'tiene_pass', u.password_hash IS NOT NULL,
            'roles',      COALESCE(
                (SELECT array_agg(rol_id ORDER BY rol_id)
                 FROM usuario_roles WHERE usuario_id = u.id),
                ARRAY[]::text[]
            )
        ) ORDER BY u.username), '[]'::jsonb)
        FROM usuarios u
    );
END $function$;

CREATE OR REPLACE FUNCTION public.login_web(p_username text, p_password text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_token   text;
    v_usuario usuarios;
    v_roles   text[];
BEGIN
    v_token := iniciar_sesion(p_username, p_password);

    SELECT * INTO v_usuario FROM usuarios WHERE username = p_username;
    SELECT COALESCE(array_agg(rol_id), ARRAY[]::text[])
      INTO v_roles FROM usuario_roles WHERE usuario_id = v_usuario.id;

    RETURN jsonb_build_object(
        'token',           v_token,
        'user_id',         v_usuario.id,
        'username',        v_usuario.username,
        'roles',           v_roles,
        'puede_gestionar', ('test.crear' = ANY(
                                SELECT permiso_id FROM rol_permisos
                                WHERE rol_id = ANY(v_roles)
                            ))
                           OR ('admin' = ANY(v_roles))
    );
END $function$;

CREATE OR REPLACE FUNCTION public.marcar_fichero_no_visto(p_ruta text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF jwt_usuario_id() IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;
    DELETE FROM ficheros_vistas
     WHERE usuario_id = jwt_usuario_id() AND ruta = p_ruta;
END $function$;

CREATE OR REPLACE FUNCTION public.marcar_fichero_visto(p_ruta text)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_uid       uuid := jwt_usuario_id();
    v_ya_estaba boolean;
    v_logros    jsonb := '[]'::jsonb;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;

    SELECT true INTO v_ya_estaba
      FROM ficheros_vistas WHERE usuario_id = v_uid AND ruta = p_ruta;

    INSERT INTO ficheros_vistas(usuario_id, ruta, vista_en)
    VALUES (v_uid, p_ruta, now())
    ON CONFLICT (usuario_id, ruta) DO UPDATE
        SET vista_en = EXCLUDED.vista_en;

    IF NOT COALESCE(v_ya_estaba, false) THEN
        v_logros := _gamif_on_fichero_visto(v_uid, p_ruta);
    END IF;

    RETURN jsonb_build_object('logros_desbloqueados', COALESCE(v_logros, '[]'::jsonb));
END $function$;

CREATE OR REPLACE FUNCTION public.mi_diagnostico_push()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'public', 'pg_temp'
AS $function$
DECLARE
    v_uid          uuid := jwt_usuario_id();
    v_cfg          jsonb := push_config_worker();
    v_tz           text  := v_cfg->>'tz';
    v_now_madrid   timestamp := (now() AT TIME ZONE v_tz)::timestamp;
    v_hoy          date := v_now_madrid::date;
    v_hora         int := extract(hour FROM v_now_madrid)::int;
    v_vent_ini     int := (v_cfg->>'ventana_ini')::int;
    v_vent_fin     int := (v_cfg->>'ventana_fin')::int;
    v_min_venc     int := (v_cfg->>'min_vencidas')::int;
    v_int_repaso   int := (v_cfg->>'intervalo_repaso_horas')::int;
    v_inact_h      int := (v_cfg->>'inactividad_horas')::int;
    v_inact_cd     int := (v_cfg->>'inactividad_cooldown_h')::int;
    v_suscripciones int;
    v_vencidas     int;
    v_ultimo_dia   date;
    v_dias_inact   int;
    v_ult_env_rep  timestamptz;
    v_ult_env_ina  timestamptz;
    v_vapid_ok     boolean;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;

    SELECT count(*) INTO v_suscripciones
      FROM push_suscripciones WHERE usuario_id = v_uid AND activa;

    SELECT count(*) INTO v_vencidas
      FROM repasos r
     WHERE r.usuario_id = v_uid
       AND r.ultima_en + intervalo_repaso(r.caja, ritmo_repaso_usuario(v_uid)) <= now();

    SELECT ultimo_dia_activo INTO v_ultimo_dia
      FROM usuario_gamificacion WHERE usuario_id = v_uid;
    IF v_ultimo_dia IS NOT NULL THEN
        v_dias_inact := (v_hoy - v_ultimo_dia)::int;
    END IF;

    SELECT enviado_en INTO v_ult_env_rep FROM push_envios
     WHERE usuario_id = v_uid AND tipo = 'repaso';
    SELECT enviado_en INTO v_ult_env_ina FROM push_envios
     WHERE usuario_id = v_uid AND tipo = 'inactividad';

    v_vapid_ok := COALESCE(length((push_config_publica()->>'vapid_public_key')) > 0, false);

    RETURN jsonb_build_object(
        'ahora',              v_now_madrid,
        'zona',               v_tz,
        'ventana_ini',        v_vent_ini,
        'ventana_fin',        v_vent_fin,
        'hora_actual',        v_hora,
        'en_ventana',         v_hora >= v_vent_ini AND v_hora < v_vent_fin,
        'suscripciones',      v_suscripciones,
        'vapid_configurada',  v_vapid_ok,
        'vencidas',           v_vencidas,
        'min_vencidas',       v_min_venc,
        'ultimo_dia_activo',  v_ultimo_dia,
        'dias_inactivo',      v_dias_inact,
        'inactividad_horas',  v_inact_h,
        'ultimo_push_repaso', v_ult_env_rep,
        'cooldown_repaso_h',  v_int_repaso,
        'ultimo_push_inact',  v_ult_env_ina,
        'cooldown_inact_h',   v_inact_cd
    );
END $function$;

CREATE OR REPLACE FUNCTION public.mi_gamificacion()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_uid  uuid := jwt_usuario_id();
    v_row  usuario_gamificacion;
    v_niv  int;
    v_next int;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;

    SELECT * INTO v_row FROM usuario_gamificacion WHERE usuario_id = v_uid;
    v_niv := nivel_de_xp(COALESCE(v_row.xp_total, 0));
    v_next := xp_para_nivel(v_niv + 1);

    RETURN jsonb_build_object(
        'xp_total',         COALESCE(v_row.xp_total, 0),
        'nivel',            v_niv,
        'xp_nivel_actual',  xp_para_nivel(v_niv),
        'xp_siguiente',     v_next,
        'racha_actual',     COALESCE(v_row.racha_actual, 0),
        'racha_maxima',     COALESCE(v_row.racha_maxima, 0),
        'ultimo_dia',       v_row.ultimo_dia_activo,
        'hoy_madrid',       hoy_madrid()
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
            WHERE i.usuario_id = jwt_usuario_id()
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
               count(*) FILTER (WHERE r.correcta)     AS correct,
               count(*) FILTER (WHERE NOT r.correcta) AS wrong
        FROM intentos i
        LEFT JOIN respuestas r ON r.intento_id = i.id
        WHERE i.usuario_id = jwt_usuario_id()
          AND i.tipo = 'quiz'
          AND i.finalizado_en IS NOT NULL
        GROUP BY i.id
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

CREATE OR REPLACE FUNCTION public.mi_ritmo_repaso()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'ritmo', ritmo_repaso_usuario(jwt_usuario_id()),
        'curvas', (SELECT valor FROM config WHERE clave = 'ritmos_repaso')
    );
$function$;

CREATE OR REPLACE FUNCTION public.mi_sesion()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'user_id',          u.id,
        'username',         u.username,
        'roles',            jwt_roles(),
        'puede_gestionar',  tiene_permiso('test.crear')
                             OR tiene_permiso('pregunta.crear')
                             OR es_admin()
    )
    FROM usuarios u
    WHERE u.id = jwt_usuario_id();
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
                        'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1)
                    ) ORDER BY o.idx)
                    FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
                ),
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
                        'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1)
                    ) ORDER BY o.idx)
                    FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
                ),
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
                        'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1)
                    ) ORDER BY o.idx)
                    FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
                ),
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

CREATE OR REPLACE FUNCTION public.mis_favoritas_ids()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'question_ids',
        COALESCE(jsonb_agg(pregunta_id), '[]'::jsonb)
    )
    FROM marcadores
    WHERE usuario_id = jwt_usuario_id() AND tipo = 'favorita';
$function$;

CREATE OR REPLACE FUNCTION public.mis_ficheros_vistos(p_prefijo text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'ruta',     ruta,
        'vista_en', vista_en
    ) ORDER BY vista_en DESC), '[]'::jsonb)
    FROM ficheros_vistas
    WHERE usuario_id = jwt_usuario_id()
      AND (p_prefijo IS NULL OR p_prefijo = '' OR ruta LIKE p_prefijo || '%');
$function$;

CREATE OR REPLACE FUNCTION public.mis_logros()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE v_uid uuid := jwt_usuario_id();
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;

    RETURN (
        SELECT COALESCE(jsonb_agg(jsonb_build_object(
            'id',           lc.id,
            'codigo',       lc.codigo,
            'titulo',       lc.titulo,
            'descripcion',  lc.descripcion,
            'objetivo',     lc.objetivo,
            'xp',           lc.xp,
            'icono',        lc.icono,
            'progreso',     COALESCE(lu.progreso, 0),
            'obtenido',     lu.obtenido_en IS NOT NULL,
            'obtenido_en',  lu.obtenido_en
        ) ORDER BY (lu.obtenido_en IS NOT NULL) DESC, lc.xp DESC), '[]'::jsonb)
        FROM logros_catalogo lc
        LEFT JOIN logros_usuario lu
               ON lu.logro_id = lc.id AND lu.usuario_id = v_uid
        WHERE lc.activo
    );
END $function$;

CREATE OR REPLACE FUNCTION public.mis_oposiciones()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
DECLARE v_admin boolean := es_admin() OR tiene_permiso('test.crear');
BEGIN
    IF v_admin THEN
        RETURN COALESCE((
            SELECT jsonb_agg(jsonb_build_object(
                'id', id, 'nombre', nombre, 'descripcion', descripcion
            ) ORDER BY nombre)
            FROM oposiciones WHERE activa
        ), '[]'::jsonb);
    END IF;
    RETURN COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
            'id', o.id, 'nombre', o.nombre, 'descripcion', o.descripcion
        ) ORDER BY o.nombre)
        FROM usuario_oposiciones uo
        JOIN oposiciones o ON o.id = uo.oposicion_id
        WHERE uo.usuario_id = jwt_usuario_id() AND o.activa
    ), '[]'::jsonb);
END $function$;

CREATE OR REPLACE FUNCTION public.mis_oposiciones_ids()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
DECLARE v_admin boolean := es_admin() OR tiene_permiso('test.crear');
BEGIN
    IF v_admin THEN
        RETURN COALESCE((SELECT jsonb_agg(id) FROM oposiciones WHERE activa), '[]'::jsonb);
    END IF;
    RETURN COALESCE((
        SELECT jsonb_agg(o.id)
        FROM usuario_oposiciones uo
        JOIN oposiciones o ON o.id = uo.oposicion_id
        WHERE uo.usuario_id = jwt_usuario_id() AND o.activa
    ), '[]'::jsonb);
END $function$;

CREATE OR REPLACE FUNCTION public.mis_push_suscripciones()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT COALESCE(jsonb_agg(jsonb_build_object(
        'endpoint',  endpoint,
        'ua',        ua,
        'creada_en', creada_en,
        'activa',    activa
    ) ORDER BY creada_en DESC), '[]'::jsonb)
    FROM push_suscripciones
    WHERE usuario_id = jwt_usuario_id();
$function$;

CREATE OR REPLACE FUNCTION public.mis_retos_activos()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE v_uid uuid := jwt_usuario_id();
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;

    RETURN (
        SELECT COALESCE(jsonb_agg(jsonb_build_object(
            'id',            rc.id,
            'codigo',        rc.codigo,
            'titulo',        rc.titulo,
            'descripcion',   rc.descripcion,
            'periodo',       rc.periodo,
            'objetivo',      rc.objetivo,
            'xp',            rc.xp,
            'icono',         rc.icono,
            'progreso',      COALESCE(ru.progreso, 0),
            'completado',    ru.completado_en IS NOT NULL,
            'completado_en', ru.completado_en,
            'periodo_inicio', _gamif_periodo_inicio(rc.periodo)
        ) ORDER BY CASE rc.periodo
                     WHEN 'diario'  THEN 0
                     WHEN 'semanal' THEN 1
                     WHEN 'mensual' THEN 2
                   END,
                   rc.xp), '[]'::jsonb)
        FROM retos_catalogo rc
        LEFT JOIN retos_usuario ru
               ON ru.reto_id = rc.id
              AND ru.usuario_id = v_uid
              AND ru.periodo_inicio = _gamif_periodo_inicio(rc.periodo)
        WHERE rc.activo
    );
END $function$;

CREATE OR REPLACE FUNCTION public.nivel_de_xp(p_xp integer)
 RETURNS integer
 LANGUAGE sql
 IMMUTABLE
AS $function$
    SELECT GREATEST(1, floor(sqrt(GREATEST(p_xp, 0)::numeric / 50.0))::int + 1);
$function$;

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
                                              o.idx = 1)
                    ) ORDER BY o.idx)
                    FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
                ),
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

CREATE OR REPLACE FUNCTION public.obtener_test_por_titulo(p_oposicion_id uuid, p_titulo text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
DECLARE v_test uuid;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM oposiciones WHERE id = p_oposicion_id) THEN
        RAISE EXCEPTION 'oposicion_no_encontrada';
    END IF;
    IF NOT puedo_ver_oposicion(p_oposicion_id) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    v_test := _test_de_oposicion_por_titulo(p_oposicion_id, p_titulo);
    IF v_test IS NULL THEN RETURN NULL; END IF;
    RETURN obtener_test(v_test);
END $function$;

CREATE OR REPLACE FUNCTION public.oposicion_de_carpeta(p_ruta text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT COALESCE(jsonb_build_object('id', o.id, 'nombre', o.nombre), 'null'::jsonb)
    FROM carpeta_oposiciones co
    LEFT JOIN oposiciones o ON o.id = co.oposicion_id
    WHERE co.ruta = p_ruta
    LIMIT 1;
$function$;

CREATE OR REPLACE FUNCTION public.oposiciones_de_carpeta(p_ruta text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT COALESCE(jsonb_agg(jsonb_build_object('id', o.id, 'nombre', o.nombre)
                              ORDER BY o.nombre), '[]'::jsonb)
    FROM carpeta_oposiciones co
    JOIN oposiciones o ON o.id = co.oposicion_id
    WHERE co.ruta = p_ruta;
$function$;

CREATE OR REPLACE FUNCTION public.oposiciones_de_test(p_test_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT COALESCE(jsonb_agg(jsonb_build_object('id', o.id, 'nombre', o.nombre)
                              ORDER BY o.nombre), '[]'::jsonb)
    FROM test_oposiciones tox
    JOIN oposiciones o ON o.id = tox.oposicion_id
    WHERE tox.test_id = p_test_id;
$function$;

CREATE OR REPLACE FUNCTION public.oposiciones_de_usuario(p_usuario_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
BEGIN
    IF NOT es_admin() THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    RETURN COALESCE((
        SELECT jsonb_agg(jsonb_build_object('id', o.id, 'nombre', o.nombre) ORDER BY o.nombre)
        FROM usuario_oposiciones uo
        JOIN oposiciones o ON o.id = uo.oposicion_id
        WHERE uo.usuario_id = p_usuario_id
    ), '[]'::jsonb);
END $function$;

CREATE OR REPLACE FUNCTION public.oposiciones_publicas()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
BEGIN
    IF jwt_usuario_id() IS NULL THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    RETURN COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
            'id',          o.id,
            'nombre',      o.nombre,
            'descripcion', o.descripcion
        ) ORDER BY o.nombre)
        FROM oposiciones o
        WHERE o.activa
    ), '[]'::jsonb);
END $function$;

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
                    'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1)
                ) ORDER BY o.idx)
                FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
            ),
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
                    'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1)
                ) ORDER BY o.idx)
                FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
            ),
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
                    'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1)
                ) ORDER BY o.idx)
                FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
            ),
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

CREATE OR REPLACE FUNCTION public.puede_ver_teoria()
 RETURNS boolean
 LANGUAGE sql
 STABLE
AS $function$
    SELECT tiene_permiso('teoria.acceder') OR es_admin();
$function$;

CREATE OR REPLACE FUNCTION public.puedo_ver_oposicion(p_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT es_admin() OR tiene_permiso('test.crear') OR EXISTS (
        SELECT 1 FROM usuario_oposiciones
         WHERE usuario_id = jwt_usuario_id() AND oposicion_id = p_id
    );
$function$;

CREATE OR REPLACE FUNCTION public.push_candidatos_inactividad()
 RETURNS TABLE(o_usuario_id uuid, o_dias integer)
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_cfg jsonb := push_config_worker();
    v_h   int   := (v_cfg->>'inactividad_horas')::int;
    v_cd  int   := (v_cfg->>'inactividad_cooldown_h')::int;
    v_tz  text  := v_cfg->>'tz';
    v_hoy date  := (now() AT TIME ZONE v_tz)::date;
BEGIN
    RETURN QUERY
    SELECT g.usuario_id,
           (v_hoy - g.ultimo_dia_activo)::int
      FROM usuario_gamificacion g
     WHERE g.ultimo_dia_activo IS NOT NULL
       AND (v_hoy - g.ultimo_dia_activo) * 24 >= v_h
       AND EXISTS (
           SELECT 1 FROM push_suscripciones s
            WHERE s.usuario_id = g.usuario_id AND s.activa
       )
       AND NOT EXISTS (
           SELECT 1 FROM push_envios e
            WHERE e.usuario_id = g.usuario_id
              AND e.tipo = 'inactividad'
              AND e.enviado_en > now() - make_interval(hours => v_cd)
       );
END $function$;

CREATE OR REPLACE FUNCTION public.push_candidatos_repaso()
 RETURNS TABLE(o_usuario_id uuid, o_vencidas integer)
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_cfg jsonb := push_config_worker();
    v_int int   := (v_cfg->>'intervalo_repaso_horas')::int;
    v_min int   := (v_cfg->>'min_vencidas')::int;
BEGIN
    RETURN QUERY
    WITH ritmos AS (
        SELECT r.usuario_id AS uid, r.pregunta_id, r.caja, r.ultima_en,
               ritmo_repaso_usuario(r.usuario_id) AS ritmo
          FROM repasos r
    ),
    vencidas AS (
        SELECT r.uid, count(*) AS n
          FROM ritmos r
         WHERE r.ultima_en + intervalo_repaso(r.caja, r.ritmo) <= now()
         GROUP BY r.uid
    )
    SELECT v.uid, v.n::int
      FROM vencidas v
     WHERE v.n >= v_min
       AND EXISTS (
           SELECT 1 FROM push_suscripciones s
            WHERE s.usuario_id = v.uid AND s.activa
       )
       AND NOT EXISTS (
           SELECT 1 FROM push_envios e
            WHERE e.usuario_id = v.uid
              AND e.tipo = 'repaso'
              AND e.enviado_en > now() - make_interval(hours => v_int)
       );
END $function$;

CREATE OR REPLACE FUNCTION public.push_config_publica()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'vapid_public_key', COALESCE(
            (SELECT valor->>'valor' FROM config WHERE clave='push_vapid_public'),
            ''
        ),
        'ventana_ini', COALESCE(
            (SELECT (valor->>'valor')::int FROM config WHERE clave='push_ventana_ini'), 9),
        'ventana_fin', COALESCE(
            (SELECT (valor->>'valor')::int FROM config WHERE clave='push_ventana_fin'), 22),
        'intervalo_repaso_horas', COALESCE(
            (SELECT (valor->>'valor')::int FROM config WHERE clave='push_intervalo_repaso_horas'), 5)
    );
$function$;

CREATE OR REPLACE FUNCTION public.push_config_worker()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
    SELECT jsonb_build_object(
        'ventana_ini',            COALESCE((SELECT (valor->>'valor')::int FROM config WHERE clave='push_ventana_ini'), 9),
        'ventana_fin',            COALESCE((SELECT (valor->>'valor')::int FROM config WHERE clave='push_ventana_fin'), 22),
        'intervalo_repaso_horas', COALESCE((SELECT (valor->>'valor')::int FROM config WHERE clave='push_intervalo_repaso_horas'), 5),
        'inactividad_horas',      COALESCE((SELECT (valor->>'valor')::int FROM config WHERE clave='push_inactividad_horas'), 24),
        'inactividad_cooldown_h', COALESCE((SELECT (valor->>'valor')::int FROM config WHERE clave='push_inactividad_cooldown_horas'), 48),
        'tz',                     COALESCE((SELECT valor->>'valor' FROM config WHERE clave='push_tz'), 'Europe/Madrid'),
        'min_vencidas',           COALESCE((SELECT (valor->>'valor')::int FROM config WHERE clave='push_min_vencidas'), 5)
    );
$function$;

CREATE OR REPLACE FUNCTION public.push_marcar_envio(p_usuario_id uuid, p_tipo text, p_payload jsonb)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
BEGIN
    INSERT INTO push_envios(usuario_id, tipo, enviado_en, payload)
    VALUES (p_usuario_id, p_tipo, now(), p_payload)
    ON CONFLICT (usuario_id, tipo) DO UPDATE
        SET enviado_en = now(),
            payload    = EXCLUDED.payload;

    UPDATE push_suscripciones
       SET ultima_ok_en = now(),
           activa       = true,
           ultimo_error = NULL
     WHERE usuario_id = p_usuario_id AND activa;
END $function$;

CREATE OR REPLACE FUNCTION public.push_marcar_error(p_endpoint text, p_motivo text)
 RETURNS void
 LANGUAGE plpgsql
AS $function$
BEGIN
    -- 404/410 significa que el navegador ha desregistrado esa suscripción:
    -- la marcamos inactiva para no volver a intentar.
    UPDATE push_suscripciones
       SET activa       = false,
           ultimo_error = p_motivo
     WHERE endpoint = p_endpoint;
END $function$;

CREATE OR REPLACE FUNCTION public.push_suscripciones_de(p_usuario_id uuid)
 RETURNS TABLE(endpoint text, p256dh text, auth text)
 LANGUAGE sql
 STABLE
AS $function$
    SELECT endpoint, p256dh, auth
      FROM push_suscripciones
     WHERE usuario_id = p_usuario_id AND activa;
$function$;

CREATE OR REPLACE FUNCTION public.quitar_rol(p_usuario_id uuid, p_rol_id text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT es_admin() THEN RAISE EXCEPTION 'permiso_denegado'; END IF;
    -- Evitar quedarse sin ningún admin (último admin no se puede quitar).
    IF p_rol_id = 'admin' AND (
        SELECT count(*) FROM usuario_roles WHERE rol_id = 'admin'
    ) <= 1 THEN
        RAISE EXCEPTION 'no_se_puede_quitar_el_ultimo_admin';
    END IF;
    DELETE FROM usuario_roles
    WHERE usuario_id = p_usuario_id AND rol_id = p_rol_id;
END $function$;

CREATE OR REPLACE FUNCTION public.quitar_test_de_oposicion(p_test_id uuid, p_oposicion_id uuid, p_borrar_si_huerfano boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_borrado jsonb;
BEGIN
    IF NOT _puede_editar_tests() THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    DELETE FROM test_oposiciones WHERE test_id = p_test_id AND oposicion_id = p_oposicion_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'test_no_esta_en_la_oposicion';
    END IF;
    IF p_borrar_si_huerfano AND NOT EXISTS (SELECT 1 FROM test_oposiciones WHERE test_id = p_test_id) THEN
        IF NOT (es_admin() OR tiene_permiso('test.borrar')) THEN RAISE EXCEPTION 'no_autorizado'; END IF;
        v_borrado := borrar_test_y_preguntas(p_test_id, true);
    END IF;
    RETURN jsonb_build_object('test_id', p_test_id, 'oposicion_id', p_oposicion_id,
                              'borrado', v_borrado IS NOT NULL, 'detalle', v_borrado);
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

    SELECT
        count(*) FILTER (WHERE r.correcta),
        count(*) FILTER (WHERE NOT r.correcta)
      INTO v_corr, v_wrong
      FROM respuestas r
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
                    'isCorrect', COALESCE((o.opt->>'correcta')::boolean, o.idx = 1)
                ) ORDER BY o.idx)
                FROM jsonb_array_elements(p.opciones) WITH ORDINALITY o(opt, idx)
            ),
            'explicacion', p.explicacion,
            'etiquetas', p.etiquetas
        ) ORDER BY pe.ord
    ), '[]'::jsonb)
    INTO v_pend
    FROM pendientes pe
    JOIN preguntas p ON p.id = pe.qid;

    v_tot_efectivo := COALESCE(jsonb_array_length(v_pend), 0) + v_corr + v_wrong;

    RETURN jsonb_build_object(
        'attempt_id',     v_int.id,
        'attempt_type',   v_int.tipo,
        'quiz_id',        v_int.test_id,
        'nombre',         v_int.nombre,
        'questions',      v_pend,
        'correct',        v_corr,
        'wrong',          v_wrong,
        'respondidas',    v_corr + v_wrong,
        'total_efectivo', v_tot_efectivo
    );
END $function$;

CREATE OR REPLACE FUNCTION public.reclasificar_pregunta(p_id uuid, k integer DEFAULT 5, umbral real DEFAULT 0.55, p_knn_k integer DEFAULT 5, p_knn_umbral real DEFAULT 0.70, p_knn_min integer DEFAULT 1)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_emun       text;
    v_emb        vector(1024);
    v_test_tit   text;
    v_bloqueadas text[];
    v_n          int;
BEGIN
    SELECT p.enunciado, p.embedding, p.etiquetas_bloqueadas,
           (SELECT t.titulo FROM test_preguntas tp
              JOIN tests t ON t.id = tp.test_id
             WHERE tp.pregunta_id = p.id
             ORDER BY t.creado_en LIMIT 1)
      INTO v_emun, v_emb, v_bloqueadas, v_test_tit
      FROM preguntas p WHERE p.id = p_id;

    IF v_emun IS NULL THEN RETURN 0; END IF;

    SELECT array_agg(DISTINCT b) INTO v_bloqueadas FROM (
        SELECT unnest(COALESCE(v_bloqueadas, '{}'::text[])) AS b
        UNION
        SELECT unnest(COALESCE(t.etiquetas_bloqueadas, '{}'::text[])) AS b
          FROM test_preguntas tp JOIN tests t ON t.id = tp.test_id
         WHERE tp.pregunta_id = p_id
    ) x WHERE b IS NOT NULL;
    v_bloqueadas := COALESCE(v_bloqueadas, '{}'::text[]);

    WITH
    cat AS (
        SELECT c.nombre FROM catalogo_etiquetas c
        WHERE
            (v_emb IS NOT NULL AND c.embedding IS NOT NULL
             AND 1 - (c.embedding <=> v_emb) > umbral)
            OR EXISTS (
                SELECT 1 FROM unnest(c.palabras_clave) kw
                WHERE v_emun ILIKE '%' || kw || '%'
            )
            OR v_emun ILIKE '%' || c.nombre || '%'
            OR (
                v_test_tit IS NOT NULL AND (
                    v_test_tit ILIKE '%' || c.nombre || '%'
                    OR EXISTS (
                        SELECT 1 FROM unnest(c.palabras_clave) kw
                        WHERE v_test_tit ILIKE '%' || kw || '%'
                    )
                )
            )
    ),
    vecinas AS (
        SELECT id, etiquetas, etiquetas_manuales, etiquetas_bloqueadas,
               1 - (embedding <=> v_emb) AS sim
          FROM preguntas
         WHERE v_emb IS NOT NULL
           AND embedding IS NOT NULL
           AND id <> p_id
           AND cardinality(etiquetas) > 0
         ORDER BY embedding <=> v_emb
         LIMIT GREATEST(p_knn_k, 1)
    ),
    votos_knn AS (
        SELECT v.e AS nombre,
               SUM(v.peso) AS peso
          FROM (
            SELECT unnest(etiquetas)          AS e,  1 AS peso FROM vecinas WHERE sim >= p_knn_umbral
            UNION ALL
            SELECT unnest(etiquetas_manuales) AS e,  2 AS peso FROM vecinas WHERE sim >= p_knn_umbral
            UNION ALL
            SELECT unnest(etiquetas_bloqueadas) AS e, -3 AS peso FROM vecinas WHERE sim >= p_knn_umbral
          ) v
         GROUP BY v.e
    ),
    knn AS (
        SELECT nombre FROM votos_knn
         WHERE peso >= GREATEST(p_knn_min, 1)
    ),
    candidatas AS (
        SELECT nombre FROM cat
        UNION
        SELECT nombre FROM knn
    )
    UPDATE preguntas
       SET etiquetas = ARRAY(
               SELECT DISTINCT e
                 FROM unnest(etiquetas || ARRAY(SELECT nombre FROM candidatas)) AS e
                WHERE e <> ALL(v_bloqueadas)
           ),
           actualizado_en = now()
     WHERE id = p_id;

    GET DIAGNOSTICS v_n = ROW_COUNT;
    RETURN v_n;
END $function$;

CREATE OR REPLACE FUNCTION public.reclasificar_todas()
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE v_n int := 0; v_id uuid;
BEGIN
    IF NOT (tiene_permiso('etiqueta.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;
    FOR v_id IN SELECT id FROM preguntas WHERE embedding IS NOT NULL LOOP
        PERFORM reclasificar_pregunta(v_id);
        v_n := v_n + 1;
    END LOOP;
    RETURN v_n;
END $function$;

CREATE OR REPLACE FUNCTION public.reclasificar_todo()
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_tests_n      int := 0;
    v_preguntas_n  int := 0;
    v_id           uuid;
BEGIN
    IF NOT (tiene_permiso('etiqueta.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    -- 1) Clasifica tests (también propaga a sus preguntas)
    FOR v_id IN SELECT id FROM tests LOOP
        PERFORM clasificar_test(v_id);
        v_tests_n := v_tests_n + 1;
    END LOOP;

    -- 2) Re-clasifica preguntas (vector + palabras clave + transitivo)
    FOR v_id IN SELECT id FROM preguntas LOOP
        PERFORM reclasificar_pregunta(v_id);
        v_preguntas_n := v_preguntas_n + 1;
    END LOOP;

    RETURN jsonb_build_object(
        'tests_procesados',     v_tests_n,
        'preguntas_procesadas', v_preguntas_n
    );
END $function$;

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
        v_hash := _hash_pregunta(v_preg->>'pregunta', v_preg->'opciones');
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
                       explicacion = v_preg->>'explicacion',
                       etiquetas = (SELECT ARRAY(SELECT DISTINCT unnest(etiquetas || v_etiq))),
                       actualizado_en = now()
                 WHERE id = v_pid;
                n_corregidas := n_corregidas + 1;
            ELSE
                INSERT INTO preguntas(enunciado, opciones, explicacion, etiquetas, autor_id)
                VALUES (v_preg->>'pregunta', v_preg->'opciones', v_preg->>'explicacion',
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

CREATE OR REPLACE FUNCTION public.registrar_respuesta(p_intento_id uuid, p_pregunta_id uuid, p_texto text, p_correcta boolean, p_adelantada boolean DEFAULT false)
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
BEGIN
    INSERT INTO respuestas(intento_id, pregunta_id, opcion_elegida, correcta)
    VALUES (p_intento_id, p_pregunta_id, p_texto, p_correcta);

    SELECT true INTO v_era_fallo
      FROM marcadores
     WHERE usuario_id = v_uid AND tipo = 'fallo' AND pregunta_id = p_pregunta_id;
    v_era_fallo := COALESCE(v_era_fallo, false);

    SELECT caja INTO v_caja_prev
      FROM repasos WHERE usuario_id = v_uid AND pregunta_id = p_pregunta_id;
    v_es_repaso := v_caja_prev IS NOT NULL;

    IF NOT p_correcta THEN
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

    IF p_correcta AND p_adelantada THEN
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

    v_logros := _gamif_on_respuesta(
        v_uid, p_pregunta_id, p_correcta, p_adelantada,
        v_es_repaso, v_caja_prev, v_caja_new, v_era_fallo
    );

    RETURN jsonb_build_object('logros_desbloqueados', COALESCE(v_logros, '[]'::jsonb));
END $function$;

CREATE OR REPLACE FUNCTION public.registrar_web(p_username text, p_password text, p_email text DEFAULT NULL::text, p_chat_id text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_id uuid;
BEGIN
    v_id := registrarse(p_username, p_password, p_email);
    IF p_chat_id IS NOT NULL AND p_chat_id <> '' THEN
        UPDATE usuarios SET chat_id = p_chat_id WHERE id = v_id;
    END IF;
    RETURN login_web(p_username, p_password);
END $function$;

CREATE OR REPLACE FUNCTION public.registrarse(p_username text, p_password text, p_email text DEFAULT NULL::text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE v_id uuid;
BEGIN
    IF length(p_username) < 3 OR length(p_password) < 6 THEN
        RAISE EXCEPTION 'datos_invalidos';
    END IF;
    INSERT INTO usuarios(username, email, password_hash)
    VALUES (p_username, p_email, crypt(p_password, gen_salt('bf', 12)))
    RETURNING id INTO v_id;
    INSERT INTO usuario_roles(usuario_id, rol_id) VALUES (v_id, 'tests');
    RETURN v_id;
END $function$;

CREATE OR REPLACE FUNCTION public.renombrar_ruta_vistas(p_origen text, p_destino text)
 RETURNS integer
 LANGUAGE plpgsql
AS $function$
DECLARE v_n int;
BEGIN
    IF NOT (tiene_permiso('teoria.gestionar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;
    UPDATE ficheros_vistas SET ruta = p_destino WHERE ruta = p_origen;
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n = 0 THEN
        UPDATE ficheros_vistas
           SET ruta = p_destino || substring(ruta from length(p_origen) + 1)
         WHERE ruta LIKE p_origen || '/%';
        GET DIAGNOSTICS v_n = ROW_COUNT;
    END IF;
    RETURN v_n;
END $function$;

CREATE OR REPLACE FUNCTION public.resetear_contrasena(p_usuario_id uuid, p_nueva_pass text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT es_admin() THEN RAISE EXCEPTION 'permiso_denegado'; END IF;
    IF length(p_nueva_pass) < 6 THEN
        RAISE EXCEPTION 'contrasena_muy_corta';
    END IF;
    UPDATE usuarios
       SET password_hash = crypt(p_nueva_pass, gen_salt('bf', 12))
     WHERE id = p_usuario_id;
END $function$;

CREATE OR REPLACE FUNCTION public.resetear_mis_repasos(p_test_id uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE
    v_uid    uuid := jwt_usuario_id();
    v_n      int;
    v_fallos int;
BEGIN
    IF v_uid IS NULL THEN RAISE EXCEPTION 'no_autenticado'; END IF;

    IF p_test_id IS NULL THEN
        DELETE FROM repasos WHERE usuario_id = v_uid;
        GET DIAGNOSTICS v_n = ROW_COUNT;

        DELETE FROM marcadores
         WHERE usuario_id = v_uid AND tipo = 'fallo';
        GET DIAGNOSTICS v_fallos = ROW_COUNT;
    ELSE
        DELETE FROM repasos
         WHERE usuario_id = v_uid
           AND pregunta_id IN (
               SELECT pregunta_id FROM test_preguntas WHERE test_id = p_test_id
           );
        GET DIAGNOSTICS v_n = ROW_COUNT;

        DELETE FROM marcadores
         WHERE usuario_id = v_uid
           AND tipo = 'fallo'
           AND pregunta_id IN (
               SELECT pregunta_id FROM test_preguntas WHERE test_id = p_test_id
           );
        GET DIAGNOSTICS v_fallos = ROW_COUNT;
    END IF;

    RETURN jsonb_build_object('borradas', v_n, 'fallos_borrados', v_fallos);
END $function$;

CREATE OR REPLACE FUNCTION public.resumen_repaso_global()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_uid   uuid := jwt_usuario_id();
    v_ritmo text := ritmo_repaso_usuario(v_uid);
BEGIN
    RETURN (
        WITH q AS (
            SELECT r.caja,
                   r.ultima_en + intervalo_repaso(r.caja, v_ritmo) AS proximo_repaso
            FROM repasos r
            WHERE r.usuario_id = v_uid
              AND EXISTS (
                SELECT 1 FROM test_preguntas tp
                JOIN intentos i ON i.test_id = tp.test_id
                WHERE tp.pregunta_id = r.pregunta_id
                  AND i.usuario_id = r.usuario_id
              )
        )
        SELECT jsonb_build_object(
            'total_repasos', (SELECT count(*) FROM q),
            'vencidas',      (SELECT count(*) FROM q WHERE proximo_repaso <= now()),
            'dominadas',     (SELECT count(*) FROM q WHERE caja = 7),
            'siguiente',     (SELECT min(proximo_repaso) FROM q
                               WHERE proximo_repaso > now())
        )
    );
END $function$;

CREATE OR REPLACE FUNCTION public.resumen_repaso_test(p_test_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
AS $function$
DECLARE
    v_uid   uuid := jwt_usuario_id();
    v_ritmo text := ritmo_repaso_usuario(v_uid);
BEGIN
    RETURN (
        WITH q AS (
            SELECT r.caja,
                   r.ultima_en + intervalo_repaso(r.caja, v_ritmo) AS proximo_repaso
            FROM repasos r
            JOIN test_preguntas tp ON tp.pregunta_id = r.pregunta_id
            WHERE tp.test_id = p_test_id
              AND r.usuario_id = v_uid
        )
        SELECT jsonb_build_object(
            'total_repasos',  (SELECT count(*) FROM q),
            'vencidas',       (SELECT count(*) FROM q WHERE proximo_repaso <= now()),
            'dominadas',      (SELECT count(*) FROM q WHERE caja = 7),
            'siguiente',      (SELECT min(proximo_repaso) FROM q
                                WHERE proximo_repaso > now()),
            'test_realizado', EXISTS (
                SELECT 1 FROM intentos
                WHERE usuario_id = v_uid AND test_id = p_test_id
            )
        )
    );
END $function$;

CREATE OR REPLACE FUNCTION public.ritmo_repaso_usuario(p_usuario_id uuid)
 RETURNS text
 LANGUAGE sql
 STABLE
AS $function$
    SELECT COALESCE(
        (SELECT ritmo_repaso FROM preferencias_usuario WHERE usuario_id = p_usuario_id),
        'normal'
    );
$function$;

CREATE OR REPLACE FUNCTION public.set_carpeta_oposicion(p_ruta text, p_oposicion_id uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF p_oposicion_id IS NULL THEN
        PERFORM set_carpeta_oposiciones(p_ruta, '{}'::uuid[]);
    ELSE
        PERFORM set_carpeta_oposiciones(p_ruta, ARRAY[p_oposicion_id]);
    END IF;
END $function$;

CREATE OR REPLACE FUNCTION public.set_carpeta_oposiciones(p_ruta text, p_oposicion_ids uuid[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    IF p_ruta IS NULL OR btrim(p_ruta) = '' OR p_ruta = '/' THEN
        RAISE EXCEPTION 'ruta_invalida';
    END IF;
    DELETE FROM carpeta_oposiciones WHERE ruta = p_ruta;
    IF p_oposicion_ids IS NOT NULL AND array_length(p_oposicion_ids, 1) > 0 THEN
        INSERT INTO carpeta_oposiciones(ruta, oposicion_id)
        SELECT p_ruta, oid
        FROM UNNEST(p_oposicion_ids) oid
        ON CONFLICT DO NOTHING;
    END IF;
END $function$;

CREATE OR REPLACE FUNCTION public.set_etiquetas_pregunta(p_id uuid, p_etiquetas text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_prev      text[];
    v_manuales  text[];
    v_bloq      text[];
    v_nuevas    text[];
    v_anadidas  text[];
    v_quitadas  text[];
BEGIN
    IF NOT (tiene_permiso('pregunta.editar') OR es_admin()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    SELECT etiquetas, etiquetas_manuales, etiquetas_bloqueadas
      INTO v_prev, v_manuales, v_bloq
      FROM preguntas WHERE id = p_id;
    IF v_prev IS NULL THEN RAISE EXCEPTION 'pregunta_no_existe'; END IF;

    v_nuevas := ARRAY(
        SELECT DISTINCT lower(btrim(e))
          FROM unnest(COALESCE(p_etiquetas, '{}'::text[])) e
         WHERE btrim(e) <> ''
    );

    v_anadidas := ARRAY(
        SELECT e FROM unnest(v_nuevas) e
         WHERE e <> ALL(COALESCE(v_prev, '{}'::text[]))
    );
    v_quitadas := ARRAY(
        SELECT e FROM unnest(COALESCE(v_prev, '{}'::text[])) e
         WHERE e <> ALL(v_nuevas)
    );

    UPDATE preguntas
       SET etiquetas            = v_nuevas,
           etiquetas_manuales   = ARRAY(
               SELECT DISTINCT e
                 FROM unnest(COALESCE(v_manuales, '{}'::text[]) || v_anadidas) e
                WHERE e = ANY(v_nuevas)
           ),
           etiquetas_bloqueadas = ARRAY(
               SELECT DISTINCT e
                 FROM unnest(COALESCE(v_bloq, '{}'::text[]) || v_quitadas) e
                WHERE e <> ALL(v_nuevas)
           ),
           actualizado_en       = now()
     WHERE id = p_id;

    RETURN jsonb_build_object(
        'id',                 p_id,
        'etiquetas',          v_nuevas,
        'etiquetas_anadidas', v_anadidas,
        'etiquetas_quitadas', v_quitadas
    );
END $function$;

CREATE OR REPLACE FUNCTION public.set_etiquetas_test(p_test_id uuid, p_etiquetas text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
    v_prev      text[];
    v_manuales  text[];
    v_bloq      text[];
    v_autor     uuid;
    v_nuevas    text[];
    v_anadidas  text[];
    v_quitadas  text[];
BEGIN
    SELECT etiquetas, etiquetas_manuales, etiquetas_bloqueadas, autor_id
      INTO v_prev, v_manuales, v_bloq, v_autor
      FROM tests WHERE id = p_test_id;
    IF v_prev IS NULL THEN RAISE EXCEPTION 'test_no_existe'; END IF;

    IF NOT (tiene_permiso('test.editar')
            OR es_admin()
            OR v_autor = jwt_usuario_id()) THEN
        RAISE EXCEPTION 'permiso_denegado';
    END IF;

    v_nuevas := ARRAY(
        SELECT DISTINCT lower(btrim(e))
          FROM unnest(COALESCE(p_etiquetas, '{}'::text[])) e
         WHERE btrim(e) <> ''
    );

    v_anadidas := ARRAY(
        SELECT e FROM unnest(v_nuevas) e
         WHERE e <> ALL(COALESCE(v_prev, '{}'::text[]))
    );
    v_quitadas := ARRAY(
        SELECT e FROM unnest(COALESCE(v_prev, '{}'::text[])) e
         WHERE e <> ALL(v_nuevas)
    );

    UPDATE tests
       SET etiquetas            = v_nuevas,
           etiquetas_manuales   = ARRAY(
               SELECT DISTINCT e
                 FROM unnest(COALESCE(v_manuales, '{}'::text[]) || v_anadidas) e
                WHERE e = ANY(v_nuevas)
           ),
           etiquetas_bloqueadas = ARRAY(
               SELECT DISTINCT e
                 FROM unnest(COALESCE(v_bloq, '{}'::text[]) || v_quitadas) e
                WHERE e <> ALL(v_nuevas)
           )
     WHERE id = p_test_id;

    IF cardinality(v_anadidas) > 0 THEN
        UPDATE preguntas
           SET etiquetas = ARRAY(
                   SELECT DISTINCT e
                     FROM unnest(etiquetas || v_anadidas) e
                    WHERE e <> ALL(COALESCE(etiquetas_bloqueadas, '{}'::text[]))
               ),
               actualizado_en = now()
         WHERE id IN (SELECT pregunta_id FROM test_preguntas WHERE test_id = p_test_id);
    END IF;

    IF cardinality(v_quitadas) > 0 THEN
        UPDATE preguntas
           SET etiquetas = ARRAY(
                   SELECT e FROM unnest(etiquetas) e
                    WHERE e <> ALL(v_quitadas)
                       OR e = ANY(COALESCE(etiquetas_manuales, '{}'::text[]))
               ),
               etiquetas_bloqueadas = ARRAY(
                   SELECT DISTINCT e
                     FROM unnest(
                         COALESCE(etiquetas_bloqueadas, '{}'::text[]) || v_quitadas
                     ) e
                    WHERE e <> ALL(COALESCE(etiquetas_manuales, '{}'::text[]))
               ),
               actualizado_en = now()
         WHERE id IN (SELECT pregunta_id FROM test_preguntas WHERE test_id = p_test_id);
    END IF;

    RETURN jsonb_build_object(
        'test_id',            p_test_id,
        'etiquetas',          v_nuevas,
        'etiquetas_anadidas', v_anadidas,
        'etiquetas_quitadas', v_quitadas
    );
END $function$;

CREATE OR REPLACE FUNCTION public.set_oposicion_tests(p_oposicion_id uuid, p_test_ids uuid[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    DELETE FROM test_oposiciones WHERE oposicion_id = p_oposicion_id;
    INSERT INTO test_oposiciones(test_id, oposicion_id)
    SELECT tid, p_oposicion_id
    FROM UNNEST(COALESCE(p_test_ids, '{}'::uuid[])) tid
    ON CONFLICT DO NOTHING;
END $function$;

CREATE OR REPLACE FUNCTION public.set_ritmo_repaso(p_ritmo text)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
BEGIN
    IF p_ritmo NOT IN ('intensivo','normal','relajado') THEN
        RAISE EXCEPTION 'ritmo_invalido';
    END IF;
    INSERT INTO preferencias_usuario(usuario_id, ritmo_repaso, actualizado_en)
    VALUES (jwt_usuario_id(), p_ritmo, now())
    ON CONFLICT (usuario_id) DO UPDATE
        SET ritmo_repaso   = EXCLUDED.ritmo_repaso,
            actualizado_en = now();
    RETURN jsonb_build_object('ritmo', p_ritmo);
END $function$;

CREATE OR REPLACE FUNCTION public.set_test_oposiciones(p_test_id uuid, p_oposicion_ids uuid[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    DELETE FROM test_oposiciones WHERE test_id = p_test_id;
    INSERT INTO test_oposiciones(test_id, oposicion_id)
    SELECT p_test_id, oid
    FROM UNNEST(COALESCE(p_oposicion_ids, '{}'::uuid[])) oid
    ON CONFLICT DO NOTHING;
END $function$;

CREATE OR REPLACE FUNCTION public.set_usuario_activo(p_usuario_id uuid, p_activo boolean)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT es_admin() THEN RAISE EXCEPTION 'permiso_denegado'; END IF;
    UPDATE usuarios SET activo = p_activo WHERE id = p_usuario_id;
END $function$;

CREATE OR REPLACE FUNCTION public.set_usuario_oposiciones(p_usuario_id uuid, p_oposicion_ids uuid[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
BEGIN
    IF NOT es_admin() THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    DELETE FROM usuario_oposiciones WHERE usuario_id = p_usuario_id;
    INSERT INTO usuario_oposiciones(usuario_id, oposicion_id)
    SELECT p_usuario_id, oid
    FROM UNNEST(COALESCE(p_oposicion_ids, '{}'::uuid[])) oid
    ON CONFLICT DO NOTHING;
END $function$;

CREATE OR REPLACE FUNCTION public.sincronizar_test_en_oposicion(p_oposicion_id uuid, p_titulo text, p_descripcion text, p_preguntas jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
AS $function$
DECLARE
    v_test uuid;
    v_res  jsonb;
    v_desc_antes text;
BEGIN
    IF NOT _puede_editar_tests() THEN RAISE EXCEPTION 'no_autorizado'; END IF;
    IF btrim(COALESCE(p_titulo, '')) = '' THEN RAISE EXCEPTION 'titulo_obligatorio'; END IF;
    IF NOT EXISTS (SELECT 1 FROM oposiciones WHERE id = p_oposicion_id) THEN
        RAISE EXCEPTION 'oposicion_no_encontrada'
            USING HINT = 'Lista las oposiciones con /rpc/listar_oposiciones_admin.';
    END IF;

    v_test := _test_de_oposicion_por_titulo(p_oposicion_id, p_titulo);
    IF v_test IS NULL THEN
        -- Las preguntas se crean con el mismo criterio que al reemplazar:
        -- un test vacío y después sus preguntas.
        PERFORM _normalizar_preguntas(p_preguntas);
        INSERT INTO tests(titulo, descripcion, autor_id)
        VALUES (btrim(p_titulo), NULLIF(btrim(COALESCE(p_descripcion, '')), ''), jwt_usuario_id())
        RETURNING id INTO v_test;
        INSERT INTO test_oposiciones(test_id, oposicion_id) VALUES (v_test, p_oposicion_id);
        v_res := reemplazar_preguntas_test(v_test, p_preguntas, true);
        RETURN v_res || jsonb_build_object('accion', 'CREADO', 'titulo', btrim(p_titulo));
    END IF;

    SELECT descripcion INTO v_desc_antes FROM tests WHERE id = v_test;
    v_res := reemplazar_preguntas_test(v_test, p_preguntas, true);
    IF p_descripcion IS NOT NULL
       AND NULLIF(btrim(p_descripcion), '') IS DISTINCT FROM v_desc_antes THEN
        PERFORM editar_test(v_test, NULL, p_descripcion);
        v_res := v_res || jsonb_build_object('sin_cambios', false);
    END IF;
    RETURN v_res || jsonb_build_object(
        'accion', CASE WHEN (v_res->>'sin_cambios')::boolean THEN 'SIN_CAMBIOS' ELSE 'ACTUALIZADO' END,
        'titulo', (SELECT titulo FROM tests WHERE id = v_test));
END $function$;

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
    FOR v_preg IN SELECT * FROM jsonb_array_elements(v_preguntas) LOOP
        v_idx := v_idx + 1;

        IF jsonb_typeof(v_preg) <> 'object'
           OR btrim(COALESCE(v_preg->>'pregunta', '')) = '' THEN
            RAISE EXCEPTION 'pregunta_invalida'
                USING DETAIL = 'Pregunta ' || v_idx || ': falta el campo "pregunta".';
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

CREATE OR REPLACE FUNCTION public.tests_de_oposicion(p_oposicion_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT COALESCE(jsonb_agg(test_id), '[]'::jsonb)
    FROM test_oposiciones WHERE oposicion_id = p_oposicion_id;
$function$;

CREATE OR REPLACE FUNCTION public.tests_repetidos_de_oposicion(p_oposicion_id uuid, p_umbral numeric DEFAULT 0.5)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
AS $function$
BEGIN
    IF NOT (es_admin() OR tiene_permiso('test.crear')) THEN
        RAISE EXCEPTION 'no_autorizado';
    END IF;
    RETURN COALESCE((
        WITH enun AS (
            SELECT DISTINCT tox.test_id, lower(btrim(p.enunciado)) AS e
              FROM test_oposiciones tox
              JOIN test_preguntas tp ON tp.test_id = tox.test_id
              JOIN preguntas p ON p.id = tp.pregunta_id
             WHERE tox.oposicion_id = p_oposicion_id
        ), tam AS (
            SELECT test_id, count(*) AS n FROM enun GROUP BY test_id
        ), pares AS (
            SELECT a.test_id AS a, b.test_id AS b, count(*) AS comunes
              FROM enun a JOIN enun b ON a.e = b.e AND a.test_id < b.test_id
             GROUP BY a.test_id, b.test_id
        )
        SELECT jsonb_agg(jsonb_build_object(
                   'test_a',     ta.titulo,  'id_a', pa.a, 'preguntas_a', na.n,
                   'test_b',     tb.titulo,  'id_b', pa.b, 'preguntas_b', nb.n,
                   'comunes',    pa.comunes,
                   'proporcion', round(pa.comunes::numeric / LEAST(na.n, nb.n), 3)
               ) ORDER BY pa.comunes::numeric / LEAST(na.n, nb.n) DESC)
          FROM pares pa
          JOIN tam na ON na.test_id = pa.a
          JOIN tam nb ON nb.test_id = pa.b
          JOIN tests ta ON ta.id = pa.a
          JOIN tests tb ON tb.id = pa.b
         WHERE pa.comunes::numeric / LEAST(na.n, nb.n) >= COALESCE(p_umbral, 0.5)
    ), '[]'::jsonb);
END $function$;

CREATE OR REPLACE FUNCTION public.tiene_permiso(p text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
AS $function$
    SELECT EXISTS (
        SELECT 1 FROM rol_permisos
        WHERE permiso_id = p AND rol_id = ANY (jwt_roles())
    );
$function$;

CREATE OR REPLACE FUNCTION public.toggle_favorita_pregunta(p_pregunta_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE v_existe boolean;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM marcadores
        WHERE usuario_id = jwt_usuario_id()
          AND tipo = 'favorita'
          AND pregunta_id = p_pregunta_id
    ) INTO v_existe;

    IF v_existe THEN
        DELETE FROM marcadores
        WHERE usuario_id = jwt_usuario_id()
          AND tipo = 'favorita'
          AND pregunta_id = p_pregunta_id;
        RETURN jsonb_build_object('favorito', false);
    ELSE
        INSERT INTO marcadores(usuario_id, tipo, pregunta_id)
        VALUES (jwt_usuario_id(), 'favorita', p_pregunta_id);
        RETURN jsonb_build_object('favorito', true);
    END IF;
END $function$;

CREATE OR REPLACE FUNCTION public.toggle_favorita_test(p_test_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
DECLARE v_existe boolean;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM marcadores
        WHERE usuario_id = jwt_usuario_id()
          AND tipo = 'test_favorito'
          AND test_id = p_test_id
    ) INTO v_existe;

    IF v_existe THEN
        DELETE FROM marcadores
        WHERE usuario_id = jwt_usuario_id()
          AND tipo = 'test_favorito'
          AND test_id = p_test_id;
        RETURN jsonb_build_object('favorito', false);
    ELSE
        INSERT INTO marcadores(usuario_id, tipo, test_id)
        VALUES (jwt_usuario_id(), 'test_favorito', p_test_id);
        RETURN jsonb_build_object('favorito', true);
    END IF;
END $function$;

CREATE OR REPLACE FUNCTION public.url_b64(data bytea)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
    -- base64 URL-safe sin padding: '+' → '-', '/' → '_', '=' y '\n' fuera.
    SELECT translate(encode(data, 'base64'), E'+/=\n', '-_');
$function$;

CREATE OR REPLACE FUNCTION public.xp_para_nivel(p_nivel integer)
 RETURNS integer
 LANGUAGE sql
 IMMUTABLE
AS $function$
    SELECT (GREATEST(p_nivel, 1) - 1) * (GREATEST(p_nivel, 1) - 1) * 50;
$function$;

GRANT EXECUTE ON FUNCTION public._gamif_actualizar_racha(p_uid uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_bump_logro(p_uid uuid, p_codigo text, p_progreso_nuevo integer) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_bump_reto(p_uid uuid, p_codigo text, p_delta integer) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_bump_reto_distintos(p_uid uuid, p_codigo text, p_item text) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_desglose_test(p_intento_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_desglose_test(p_intento_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public._gamif_on_fichero_visto(p_uid uuid, p_ruta text) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_on_respuesta(p_uid uuid, p_pregunta_id uuid, p_correcta boolean, p_adelantada boolean, p_es_repaso boolean, p_caja_prev integer, p_caja_new integer, p_era_fallo boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_on_test_finalizado(p_uid uuid, p_test_id uuid, p_tipo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_periodo_inicio(p_periodo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_push_logro(p_acc jsonb, p_row jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public._gamif_sumar_xp(p_uid uuid, p_xp integer) TO aprentix;
GRANT EXECUTE ON FUNCTION public._hash_pregunta(p_enunciado text, p_opciones jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public._hash_pregunta(p_enunciado text, p_opciones jsonb) TO web_user;
GRANT EXECUTE ON FUNCTION public._normalizar_opciones(p_opciones jsonb, p_idx integer) TO aprentix;
GRANT EXECUTE ON FUNCTION public._normalizar_opciones(p_opciones jsonb, p_idx integer) TO web_user;
GRANT EXECUTE ON FUNCTION public._normalizar_preguntas(p_preguntas jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public._normalizar_preguntas(p_preguntas jsonb) TO web_user;
GRANT EXECUTE ON FUNCTION public._puede_editar_tests() TO aprentix;
GRANT EXECUTE ON FUNCTION public._puede_editar_tests() TO web_user;
GRANT EXECUTE ON FUNCTION public._puede_ver_test(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public._puede_ver_test(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public._push_en_ventana() TO aprentix;
GRANT EXECUTE ON FUNCTION public._test_de_oposicion_por_titulo(p_oposicion_id uuid, p_titulo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public._test_de_oposicion_por_titulo(p_oposicion_id uuid, p_titulo text) TO web_user;
GRANT EXECUTE ON FUNCTION public.asignar_rol(p_usuario_id uuid, p_rol_id text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.asignar_rol(p_usuario_id uuid, p_rol_id text) TO web_user;
GRANT EXECUTE ON FUNCTION public.asignar_tests_a_oposiciones(p_test_ids uuid[], p_oposicion_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.asignar_tests_a_oposiciones(p_test_ids uuid[], p_oposicion_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.borrar_etiqueta(p_nombre text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.borrar_etiqueta(p_nombre text) TO web_user;
GRANT EXECUTE ON FUNCTION public.borrar_oposicion(p_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.borrar_oposicion(p_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.borrar_pregunta(p_pregunta_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.borrar_pregunta(p_pregunta_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.borrar_push_suscripcion(p_endpoint text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.borrar_push_suscripcion(p_endpoint text) TO web_user;
GRANT EXECUTE ON FUNCTION public.borrar_ruta_vistas(p_ruta text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.borrar_ruta_vistas(p_ruta text) TO web_user;
GRANT EXECUTE ON FUNCTION public.borrar_test_y_preguntas(p_test_id uuid, p_borrar_preguntas boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public.borrar_test_y_preguntas(p_test_id uuid, p_borrar_preguntas boolean) TO web_user;
GRANT EXECUTE ON FUNCTION public.buscar_preguntas(p_q text, p_lim integer, p_etiqueta text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.buscar_preguntas(p_q text, p_lim integer, p_etiqueta text) TO web_user;
GRANT EXECUTE ON FUNCTION public.buscar_preguntas_multi(p_q text, p_lim integer, p_etiquetas text[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.buscar_preguntas_multi(p_q text, p_lim integer, p_etiquetas text[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.canjear_codigo_telegram(p_codigo text, p_chat_id text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.canjear_codigo_telegram(p_codigo text, p_chat_id text) TO web_anon;
GRANT EXECUTE ON FUNCTION public.canjear_codigo_telegram(p_codigo text, p_chat_id text) TO web_user;
GRANT EXECUTE ON FUNCTION public.clasificar_test(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.clasificar_test(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.crear_etiqueta(p_nombre text, p_descripcion text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.crear_etiqueta(p_nombre text, p_descripcion text, p_palabras_clave text[], p_padre text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.crear_etiqueta(p_nombre text, p_descripcion text) TO web_user;
GRANT EXECUTE ON FUNCTION public.crear_etiqueta(p_nombre text, p_descripcion text, p_palabras_clave text[], p_padre text) TO web_user;
GRANT EXECUTE ON FUNCTION public.crear_mega_test(p_titulo text, p_test_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.crear_mega_test(p_titulo text, p_test_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.crear_oposicion(p_nombre text, p_descripcion text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.crear_oposicion(p_nombre text, p_descripcion text) TO web_user;
GRANT EXECUTE ON FUNCTION public.crear_simulacro(p_titulo text, p_test_id uuid, p_nota_corte numeric, p_escala_maxima numeric) TO aprentix;
GRANT EXECUTE ON FUNCTION public.crear_simulacro(p_titulo text, p_test_id uuid, p_nota_corte numeric, p_escala_maxima numeric) TO web_user;
GRANT EXECUTE ON FUNCTION public.crear_test_tematico_multi(p_etiquetas text[], p_n integer, p_titulo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.crear_test_tematico_multi(p_etiquetas text[], p_n integer, p_titulo text) TO web_user;
GRANT EXECUTE ON FUNCTION public.descargar_test(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.descargar_test(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.descargar_todos_los_tests() TO aprentix;
GRANT EXECUTE ON FUNCTION public.descargar_todos_los_tests() TO web_user;
GRANT EXECUTE ON FUNCTION public.descartar_intento(p_intento_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.descartar_intento(p_intento_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.editar_oposicion(p_id uuid, p_nombre text, p_descripcion text, p_activa boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public.editar_oposicion(p_id uuid, p_nombre text, p_descripcion text, p_activa boolean) TO web_user;
GRANT EXECUTE ON FUNCTION public.editar_pregunta(p_pregunta_id uuid, p_enunciado text, p_opciones jsonb, p_explicacion text, p_etiquetas text[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.editar_pregunta(p_pregunta_id uuid, p_enunciado text, p_opciones jsonb, p_explicacion text, p_etiquetas text[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.editar_test(p_test_id uuid, p_titulo text, p_descripcion text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.editar_test(p_test_id uuid, p_titulo text, p_descripcion text) TO web_user;
GRANT EXECUTE ON FUNCTION public.elegir_mis_oposiciones(p_oposicion_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.elegir_mis_oposiciones(p_oposicion_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.encolar_embedding_etiqueta() TO aprentix;
GRANT EXECUTE ON FUNCTION public.encolar_embedding_pregunta() TO aprentix;
GRANT EXECUTE ON FUNCTION public.encolar_revectorizado_total() TO aprentix;
GRANT EXECUTE ON FUNCTION public.encolar_revectorizado_total() TO web_user;
GRANT EXECUTE ON FUNCTION public.es_admin() TO aprentix;
GRANT EXECUTE ON FUNCTION public.estado_embeddings() TO aprentix;
GRANT EXECUTE ON FUNCTION public.estado_embeddings() TO web_user;
GRANT EXECUTE ON FUNCTION public.etiqueta_y_descendientes(p_nombre text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.etiqueta_y_descendientes(p_nombre text) TO web_anon;
GRANT EXECUTE ON FUNCTION public.etiqueta_y_descendientes(p_nombre text) TO web_user;
GRANT EXECUTE ON FUNCTION public.finalizar_intento(p_intento_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.finalizar_intento(p_intento_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.firmar_jwt(payload jsonb, secret text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.generar_codigo_telegram() TO aprentix;
GRANT EXECUTE ON FUNCTION public.generar_codigo_telegram() TO web_user;
GRANT EXECUTE ON FUNCTION public.generar_test_tematico(p_etiqueta text, p_n integer) TO aprentix;
GRANT EXECUTE ON FUNCTION public.generar_test_tematico(p_etiqueta text, p_n integer) TO web_user;
GRANT EXECUTE ON FUNCTION public.guardar_push_suscripcion(p_endpoint text, p_p256dh text, p_auth text, p_ua text, p_tz text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.guardar_push_suscripcion(p_endpoint text, p_p256dh text, p_auth text, p_ua text, p_tz text) TO web_user;
GRANT EXECUTE ON FUNCTION public.hoy_madrid() TO aprentix;
GRANT EXECUTE ON FUNCTION public.hoy_madrid() TO web_anon;
GRANT EXECUTE ON FUNCTION public.hoy_madrid() TO web_user;
GRANT EXECUTE ON FUNCTION public.importar_etiquetas(p_json jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public.importar_etiquetas(p_json jsonb) TO web_user;
GRANT EXECUTE ON FUNCTION public.importar_test(p_titulo text, p_json jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public.importar_test(p_titulo text, p_json jsonb) TO web_user;
GRANT EXECUTE ON FUNCTION public.importar_test_normalizado(p_titulo text, p_descripcion text, p_preguntas jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public.importar_test_normalizado(p_titulo text, p_descripcion text, p_preguntas jsonb) TO web_user;
GRANT EXECUTE ON FUNCTION public.iniciar_intento(p_test_id uuid, p_tipo text, p_nombre text, p_question_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.iniciar_intento(p_test_id uuid, p_tipo text, p_nombre text, p_question_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.iniciar_sesion(p_username text, p_password text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.iniciar_sesion(p_username text, p_password text) TO web_anon;
GRANT EXECUTE ON FUNCTION public.intento_pendiente(p_tipo text, p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.intento_pendiente(p_tipo text, p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.intervalo_repaso(p_caja integer, p_ritmo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.intervalo_repaso(p_caja integer, p_ritmo text) TO web_user;
GRANT EXECUTE ON FUNCTION public.jwt_roles() TO aprentix;
GRANT EXECUTE ON FUNCTION public.jwt_usuario_id() TO aprentix;
GRANT EXECUTE ON FUNCTION public.leer_config() TO aprentix;
GRANT EXECUTE ON FUNCTION public.leer_config() TO web_anon;
GRANT EXECUTE ON FUNCTION public.leer_config() TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_carpeta_oposiciones() TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_carpeta_oposiciones() TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_etiquetas(p_oposicion_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_etiquetas(p_oposicion_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_oposiciones_admin() TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_oposiciones_admin() TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_roles() TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_roles() TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_simulacros() TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_simulacros() TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_tests(p_solo_favoritos boolean, p_page integer, p_size integer, p_etiqueta text, p_solo_pendientes boolean, p_orden text, p_oposicion_id uuid, p_busqueda text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_tests(p_solo_favoritos boolean, p_page integer, p_size integer, p_etiqueta text, p_solo_pendientes boolean, p_orden text, p_oposicion_id uuid, p_busqueda text) TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_tests_de_oposicion(p_oposicion_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_tests_de_oposicion(p_oposicion_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_tests_min() TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_tests_min() TO web_user;
GRANT EXECUTE ON FUNCTION public.listar_usuarios() TO aprentix;
GRANT EXECUTE ON FUNCTION public.listar_usuarios() TO web_user;
GRANT EXECUTE ON FUNCTION public.login_web(p_username text, p_password text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.login_web(p_username text, p_password text) TO web_anon;
GRANT EXECUTE ON FUNCTION public.marcar_fichero_no_visto(p_ruta text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.marcar_fichero_no_visto(p_ruta text) TO web_user;
GRANT EXECUTE ON FUNCTION public.marcar_fichero_visto(p_ruta text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.marcar_fichero_visto(p_ruta text) TO web_user;
GRANT EXECUTE ON FUNCTION public.mi_diagnostico_push() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mi_diagnostico_push() TO web_user;
GRANT EXECUTE ON FUNCTION public.mi_gamificacion() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mi_gamificacion() TO web_user;
GRANT EXECUTE ON FUNCTION public.mi_progreso() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mi_progreso() TO web_user;
GRANT EXECUTE ON FUNCTION public.mi_progreso_detallado() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mi_progreso_detallado() TO web_user;
GRANT EXECUTE ON FUNCTION public.mi_ritmo_repaso() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mi_ritmo_repaso() TO web_user;
GRANT EXECUTE ON FUNCTION public.mi_sesion() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mi_sesion() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_fallos() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_fallos() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_favoritas() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_favoritas() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_favoritas_agrupadas() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_favoritas_agrupadas() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_favoritas_ids() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_favoritas_ids() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_ficheros_vistos(p_prefijo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_ficheros_vistos(p_prefijo text) TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_logros() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_logros() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_oposiciones() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_oposiciones() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_oposiciones_ids() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_oposiciones_ids() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_push_suscripciones() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_push_suscripciones() TO web_user;
GRANT EXECUTE ON FUNCTION public.mis_retos_activos() TO aprentix;
GRANT EXECUTE ON FUNCTION public.mis_retos_activos() TO web_user;
GRANT EXECUTE ON FUNCTION public.nivel_de_xp(p_xp integer) TO aprentix;
GRANT EXECUTE ON FUNCTION public.nivel_de_xp(p_xp integer) TO web_anon;
GRANT EXECUTE ON FUNCTION public.nivel_de_xp(p_xp integer) TO web_user;
GRANT EXECUTE ON FUNCTION public.obtener_preguntas_test(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.obtener_preguntas_test(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.obtener_test(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.obtener_test(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.obtener_test_por_titulo(p_oposicion_id uuid, p_titulo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.obtener_test_por_titulo(p_oposicion_id uuid, p_titulo text) TO web_user;
GRANT EXECUTE ON FUNCTION public.oposicion_de_carpeta(p_ruta text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.oposicion_de_carpeta(p_ruta text) TO web_user;
GRANT EXECUTE ON FUNCTION public.oposiciones_de_carpeta(p_ruta text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.oposiciones_de_carpeta(p_ruta text) TO web_user;
GRANT EXECUTE ON FUNCTION public.oposiciones_de_test(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.oposiciones_de_test(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.oposiciones_de_usuario(p_usuario_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.oposiciones_de_usuario(p_usuario_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.oposiciones_publicas() TO aprentix;
GRANT EXECUTE ON FUNCTION public.oposiciones_publicas() TO web_user;
GRANT EXECUTE ON FUNCTION public.preguntas_de_tests(p_test_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.preguntas_de_tests(p_test_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.preguntas_repaso_global(p_n integer, p_adelantar boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public.preguntas_repaso_global(p_n integer, p_adelantar boolean) TO web_user;
GRANT EXECUTE ON FUNCTION public.preguntas_repaso_test(p_test_id uuid, p_n integer, p_adelantar boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public.preguntas_repaso_test(p_test_id uuid, p_n integer, p_adelantar boolean) TO web_user;
GRANT EXECUTE ON FUNCTION public.puede_ver_teoria() TO aprentix;
GRANT EXECUTE ON FUNCTION public.puede_ver_teoria() TO web_user;
GRANT EXECUTE ON FUNCTION public.puedo_ver_oposicion(p_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.puedo_ver_oposicion(p_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.push_candidatos_inactividad() TO aprentix;
GRANT EXECUTE ON FUNCTION public.push_candidatos_repaso() TO aprentix;
GRANT EXECUTE ON FUNCTION public.push_config_publica() TO aprentix;
GRANT EXECUTE ON FUNCTION public.push_config_publica() TO web_anon;
GRANT EXECUTE ON FUNCTION public.push_config_publica() TO web_user;
GRANT EXECUTE ON FUNCTION public.push_config_worker() TO aprentix;
GRANT EXECUTE ON FUNCTION public.push_marcar_envio(p_usuario_id uuid, p_tipo text, p_payload jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public.push_marcar_error(p_endpoint text, p_motivo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.push_suscripciones_de(p_usuario_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.quitar_rol(p_usuario_id uuid, p_rol_id text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.quitar_rol(p_usuario_id uuid, p_rol_id text) TO web_user;
GRANT EXECUTE ON FUNCTION public.quitar_test_de_oposicion(p_test_id uuid, p_oposicion_id uuid, p_borrar_si_huerfano boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public.quitar_test_de_oposicion(p_test_id uuid, p_oposicion_id uuid, p_borrar_si_huerfano boolean) TO web_user;
GRANT EXECUTE ON FUNCTION public.reanudar_intento(p_intento_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.reanudar_intento(p_intento_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.reclasificar_pregunta(p_id uuid, k integer, umbral real, p_knn_k integer, p_knn_umbral real, p_knn_min integer) TO aprentix;
GRANT EXECUTE ON FUNCTION public.reclasificar_pregunta(p_id uuid, k integer, umbral real, p_knn_k integer, p_knn_umbral real, p_knn_min integer) TO web_user;
GRANT EXECUTE ON FUNCTION public.reclasificar_todas() TO aprentix;
GRANT EXECUTE ON FUNCTION public.reclasificar_todas() TO web_user;
GRANT EXECUTE ON FUNCTION public.reclasificar_todo() TO aprentix;
GRANT EXECUTE ON FUNCTION public.reclasificar_todo() TO web_user;
GRANT EXECUTE ON FUNCTION public.reemplazar_preguntas_test(p_test_id uuid, p_preguntas jsonb, p_borrar_huerfanas boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public.reemplazar_preguntas_test(p_test_id uuid, p_preguntas jsonb, p_borrar_huerfanas boolean) TO web_user;
GRANT EXECUTE ON FUNCTION public.registrar_respuesta(p_intento_id uuid, p_pregunta_id uuid, p_texto text, p_correcta boolean, p_adelantada boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public.registrar_respuesta(p_intento_id uuid, p_pregunta_id uuid, p_texto text, p_correcta boolean, p_adelantada boolean) TO web_user;
GRANT EXECUTE ON FUNCTION public.registrar_web(p_username text, p_password text, p_email text, p_chat_id text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.registrar_web(p_username text, p_password text, p_email text, p_chat_id text) TO web_anon;
GRANT EXECUTE ON FUNCTION public.registrarse(p_username text, p_password text, p_email text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.registrarse(p_username text, p_password text, p_email text) TO web_anon;
GRANT EXECUTE ON FUNCTION public.renombrar_ruta_vistas(p_origen text, p_destino text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.renombrar_ruta_vistas(p_origen text, p_destino text) TO web_user;
GRANT EXECUTE ON FUNCTION public.resetear_contrasena(p_usuario_id uuid, p_nueva_pass text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.resetear_contrasena(p_usuario_id uuid, p_nueva_pass text) TO web_user;
GRANT EXECUTE ON FUNCTION public.resetear_mis_repasos(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.resetear_mis_repasos(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.resumen_repaso_global() TO aprentix;
GRANT EXECUTE ON FUNCTION public.resumen_repaso_global() TO web_user;
GRANT EXECUTE ON FUNCTION public.resumen_repaso_test(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.resumen_repaso_test(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.ritmo_repaso_usuario(p_usuario_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.ritmo_repaso_usuario(p_usuario_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_carpeta_oposicion(p_ruta text, p_oposicion_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_carpeta_oposicion(p_ruta text, p_oposicion_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_carpeta_oposiciones(p_ruta text, p_oposicion_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_carpeta_oposiciones(p_ruta text, p_oposicion_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_etiquetas_pregunta(p_id uuid, p_etiquetas text[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_etiquetas_pregunta(p_id uuid, p_etiquetas text[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_etiquetas_test(p_test_id uuid, p_etiquetas text[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_etiquetas_test(p_test_id uuid, p_etiquetas text[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_oposicion_tests(p_oposicion_id uuid, p_test_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_oposicion_tests(p_oposicion_id uuid, p_test_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_ritmo_repaso(p_ritmo text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_ritmo_repaso(p_ritmo text) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_test_oposiciones(p_test_id uuid, p_oposicion_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_test_oposiciones(p_test_id uuid, p_oposicion_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_usuario_activo(p_usuario_id uuid, p_activo boolean) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_usuario_activo(p_usuario_id uuid, p_activo boolean) TO web_user;
GRANT EXECUTE ON FUNCTION public.set_usuario_oposiciones(p_usuario_id uuid, p_oposicion_ids uuid[]) TO aprentix;
GRANT EXECUTE ON FUNCTION public.set_usuario_oposiciones(p_usuario_id uuid, p_oposicion_ids uuid[]) TO web_user;
GRANT EXECUTE ON FUNCTION public.sincronizar_test_en_oposicion(p_oposicion_id uuid, p_titulo text, p_descripcion text, p_preguntas jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public.sincronizar_test_en_oposicion(p_oposicion_id uuid, p_titulo text, p_descripcion text, p_preguntas jsonb) TO web_user;
GRANT EXECUTE ON FUNCTION public.subir_test_a_oposicion(p_oposicion_id uuid, p_titulo text, p_descripcion text, p_preguntas jsonb) TO aprentix;
GRANT EXECUTE ON FUNCTION public.subir_test_a_oposicion(p_oposicion_id uuid, p_titulo text, p_descripcion text, p_preguntas jsonb) TO web_user;
GRANT EXECUTE ON FUNCTION public.tests_de_oposicion(p_oposicion_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.tests_de_oposicion(p_oposicion_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.tests_repetidos_de_oposicion(p_oposicion_id uuid, p_umbral numeric) TO aprentix;
GRANT EXECUTE ON FUNCTION public.tests_repetidos_de_oposicion(p_oposicion_id uuid, p_umbral numeric) TO web_user;
GRANT EXECUTE ON FUNCTION public.tiene_permiso(p text) TO aprentix;
GRANT EXECUTE ON FUNCTION public.toggle_favorita_pregunta(p_pregunta_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.toggle_favorita_pregunta(p_pregunta_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.toggle_favorita_test(p_test_id uuid) TO aprentix;
GRANT EXECUTE ON FUNCTION public.toggle_favorita_test(p_test_id uuid) TO web_user;
GRANT EXECUTE ON FUNCTION public.url_b64(data bytea) TO aprentix;
GRANT EXECUTE ON FUNCTION public.xp_para_nivel(p_nivel integer) TO aprentix;
GRANT EXECUTE ON FUNCTION public.xp_para_nivel(p_nivel integer) TO web_anon;
GRANT EXECUTE ON FUNCTION public.xp_para_nivel(p_nivel integer) TO web_user;
