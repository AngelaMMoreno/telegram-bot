-- Políticas RLS de producción, una muestra (db/init/01_esquema.sql y 2026-07-10b), que el volcado de db/vivo
-- no recoge. scripts/test_sql.sh las crea en la réplica antes de probar 2026-12-23c.
ALTER TABLE tests               ENABLE ROW LEVEL SECURITY;
ALTER TABLE preguntas           ENABLE ROW LEVEL SECURITY;
ALTER TABLE intentos            ENABLE ROW LEVEL SECURITY;
ALTER TABLE test_preguntas      ENABLE ROW LEVEL SECURITY;
ALTER TABLE test_oposiciones    ENABLE ROW LEVEL SECURITY;
ALTER TABLE usuario_oposiciones ENABLE ROW LEVEL SECURITY;
ALTER TABLE marcadores          ENABLE ROW LEVEL SECURITY;
ALTER TABLE catalogo_etiquetas  ENABLE ROW LEVEL SECURITY;
ALTER TABLE respuestas          ENABLE ROW LEVEL SECURITY;
ALTER TABLE repasos             ENABLE ROW LEVEL SECURITY;
CREATE POLICY preg_lectura ON preguntas FOR SELECT USING (jwt_usuario_id() IS NOT NULL);
CREATE POLICY tp_lectura   ON test_preguntas FOR SELECT USING (jwt_usuario_id() IS NOT NULL);
CREATE POLICY etiq_lectura ON catalogo_etiquetas FOR SELECT USING (true);
CREATE POLICY etiq_escritura ON catalogo_etiquetas FOR ALL
    USING (tiene_permiso('etiqueta.gestionar'))
    WITH CHECK (tiene_permiso('etiqueta.gestionar'));
CREATE POLICY mis_respuestas ON respuestas
    USING (EXISTS (SELECT 1 FROM intentos i
                   WHERE i.id = respuestas.intento_id
                     AND (i.usuario_id = jwt_usuario_id() OR es_admin())))
    WITH CHECK (EXISTS (SELECT 1 FROM intentos i
                        WHERE i.id = respuestas.intento_id
                          AND i.usuario_id = jwt_usuario_id()));
CREATE POLICY repasos_propios ON repasos
    FOR ALL TO web_user
    USING (usuario_id = jwt_usuario_id())
    WITH CHECK (usuario_id = jwt_usuario_id());
CREATE POLICY mis_intentos ON intentos
    USING (usuario_id = jwt_usuario_id() OR es_admin())
    WITH CHECK (usuario_id = jwt_usuario_id() OR es_admin());
CREATE POLICY mis_marcadores ON marcadores
    USING (usuario_id = jwt_usuario_id() OR es_admin())
    WITH CHECK (usuario_id = jwt_usuario_id());
CREATE POLICY usuario_op_lectura ON usuario_oposiciones
    FOR SELECT TO web_user USING (usuario_id = jwt_usuario_id() OR es_admin());
CREATE POLICY test_oposiciones_lectura ON test_oposiciones
    FOR SELECT TO web_user USING (true);
CREATE POLICY test_lectura ON tests FOR SELECT
    USING (
        publico
        OR autor_id = jwt_usuario_id()
        OR es_admin()
        OR EXISTS (
            SELECT 1
            FROM   test_oposiciones    tox
            JOIN   usuario_oposiciones uo ON uo.oposicion_id = tox.oposicion_id
            WHERE  tox.test_id     = tests.id
              AND  uo.usuario_id   = jwt_usuario_id()
        )
    );
GRANT SELECT ON ALL TABLES IN SCHEMA public TO web_user;
-- Uso típico de jwt_roles() (= ANY de un array): la migración no debe envolverlo.
CREATE POLICY etiq_borrado_roles ON catalogo_etiquetas FOR DELETE USING ('admin' = ANY (jwt_roles()));
-- Una función cuyo nombre solo termina como es_admin(): tampoco se envuelve.
CREATE FUNCTION mi_es_admin() RETURNS boolean LANGUAGE sql STABLE AS 'SELECT false';
CREATE POLICY etiq_borrado_parecida ON catalogo_etiquetas FOR DELETE USING (mi_es_admin());
