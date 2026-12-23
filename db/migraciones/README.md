# Migraciones manuales

El proyecto **no** ejecuta esta carpeta automáticamente. La fuente de
verdad del esquema para BBDD **nuevas** es `db/init/01_esquema.sql`; se
corre solo cuando Postgres arranca sobre un `PGDATA` vacío.

Cuando cambia el esquema y ya hay una BBDD viva en producción, el
delta correspondiente vive aquí como fichero SQL con fecha en el
nombre. Aplícalo a mano (una sola vez) desde pgAdmin → Query Tool.

Todos los ficheros son idempotentes: pueden ejecutarse varias veces
sin efectos duplicados.

## Ficheros

| Fecha       | Fichero                                    | Qué añade |
|-------------|--------------------------------------------|-----------|
| 2026-07-02  | `2026-07-02_teoria_y_reset_repasos.sql`    | Rol `teoria`, permisos, tabla `ficheros_vistas`, RPCs de vistas y `resetear_mis_repasos`. |
| 2026-07-03  | `2026-07-03_gamificacion.sql`              | Tablas de retos/logros/XP, motor de gamificación con hooks en `registrar_respuesta`, `finalizar_intento` y `marcar_fichero_visto`. Seed de 18 retos y 9 logros. |
| 2026-07-03  | `2026-07-03_push_notificaciones.sql`       | Tablas `push_suscripciones` y `push_envios`, RPCs de suscripción y helpers para el worker `notificador`. Semilla de config con la ventana horaria y los cooldowns. |
| 2026-07-03  | `2026-07-03_logros_notificaciones.sql`     | `registrar_respuesta`, `finalizar_intento` y `marcar_fichero_visto` pasan a devolver `jsonb` con `logros_desbloqueados`. El motor de gamificación (`_gamif_bump_logro`, `_gamif_actualizar_racha`, los `on_*`) acumula los logros recién obtenidos para que el frontend pinte una tarjeta de notificación por logro. |
| 2026-07-04  | `2026-07-04_diagnostico_push.sql`          | RPC `mi_diagnostico_push()` que devuelve las cuatro condiciones del worker (suscripciones activas, ventana horaria, umbral de vencidas, cooldown) para autoservicio desde la SPA. |
| 2026-07-05  | `2026-07-05_notif_retos.sql`               | `_gamif_bump_reto` y `_gamif_bump_reto_distintos` devuelven jsonb con los datos del reto recién completado. Los `_gamif_on_*` acumulan tanto retos (`tipo:'reto'`, coral) como logros (`tipo:'logro'`, verde) en el mismo array. |
| 2026-07-06d | `2026-07-06d_teoria_multi_oposicion.sql`   | `carpeta_oposiciones` pasa a PK compuesta (ruta, oposicion_id) → una carpeta de teoría puede pertenecer a varias oposiciones. Nueva RPC `set_carpeta_oposiciones(text, uuid[])`; `listar_carpeta_oposiciones` agrega por ruta. `listar_tests` pasa a filtro estricto por `p_oposicion_id` (los tests globales dejan de aparecer al seleccionar una oposición). Corrige `mis_oposiciones_ids` que aún referenciaba las tablas de perfiles eliminadas. |
| 2026-07-07c | `2026-07-07c_etiquetas_manuales_bloqueadas.sql` | Nuevas columnas `etiquetas_manuales` y `etiquetas_bloqueadas` en `preguntas` y `tests`. El auto-tagger (`reclasificar_pregunta`, `clasificar_test`) ya no reintroduce etiquetas que un usuario ha quitado, y las etiquetas manuales de las vecinas cuentan como doble voto en el kNN. Nuevas RPCs `set_etiquetas_pregunta(uuid, text[])` y `set_etiquetas_test(uuid, text[])` para editar etiquetas desde la SPA calculando el diff. Nueva RPC `importar_etiquetas(jsonb)` que hace upsert en lote desde un array JSON con `{nombre, descripcion, palabras_clave, padre}`, ordenando por jerarquía para que padre e hijas puedan ir en la misma llamada. |
| 2026-07-09  | `2026-07-09_leitner_a_repaso.sql`         | Renombra en `retos_catalogo` y `logros_catalogo` los literales que mencionaban "caja Leitner" o "caja 7" por textos con lenguaje de repaso. Solo cambia descripciones visibles al usuario; la mecánica interna no varía. |
| 2026-07-10  | `2026-07-10_rol_tests.sql`                | Sustituye el rol funcional `alumno` por `tests`. Todos los usuarios con `alumno` pasan a `tests` con el mismo permiso (`test.realizar`). Actualiza `registrarse()` para asignar `tests` por defecto y elimina `alumno` del catálogo. Combinado con los cambios de frontend, el rol `tests` fuerza a elegir una oposición concreta antes de listar tests (sin opción "Todas mis oposiciones"). |
| 2026-07-10b | `2026-07-10b_tests_por_oposicion.sql`     | Amplía la RLS `test_lectura` y el WHERE de `listar_tests` para que los usuarios (`tests`/`teoria`) vean los tests no marcados como públicos siempre que estén asignados a una de sus oposiciones. Antes solo aparecían los `publico=true`, y a los usuarios del rol `tests` les salía la lista vacía aunque el admin les hubiese asignado la oposición. |
| 2026-07-10c | `2026-07-10c_asignar_tests_bulk.sql`      | Nueva RPC `asignar_tests_a_oposiciones(uuid[], uuid[])`: enlaza N tests con M oposiciones en una llamada sin borrar los pares existentes (`INSERT ON CONFLICT DO NOTHING`). Devuelve cuántas asignaciones eran nuevas. Habilita el modal de asignación masiva del panel de Oposiciones y el atajo "Todas / Ninguna" en "Oposiciones del test", útil sobre todo para tests recién subidos que aún no están enlazados a ninguna oposición. |
| 2026-10-08  | `2026-10-08_api_tests_oposicion.sql`      | Nuevas RPCs `subir_test_a_oposicion(uuid, text, text, jsonb)` (valida el JSON, crea el test y lo enlaza a una oposición existente en una sola transacción) y `listar_tests_de_oposicion(uuid)`. Ver `db/API_TESTS_OPOSICION.md`. |
| 2026-10-08b | `2026-10-08b_reset_borra_fallos.sql`      | `resetear_mis_repasos` (botón «Resetear mi repaso» de Configuración) borra también los fallos del usuario (`marcadores` tipo `fallo`). Devuelve `{borradas, fallos_borrados}`. |
| 2026-10-10  | `2026-10-10_api_editar_tests.sql`         | `preguntas.hash_contenido` pasa a cubrir enunciado + opciones (una pregunta corregida con el mismo enunciado ya no hereda las opciones viejas). RPCs nuevas para consultar y editar: `obtener_test`, `obtener_test_por_titulo`, `editar_test`, `reemplazar_preguntas_test`, `sincronizar_test_en_oposicion`, `quitar_test_de_oposicion`, `editar_pregunta` y `tests_repetidos_de_oposicion`. Ver `db/API_TESTS_OPOSICION.md`. |

| 2026-10-15 | `2026-10-15_busqueda_tests.sql` | Añade `p_busqueda` a `listar_tests`: filtra por título antes de contar y paginar, respetando oposición y permisos. Aplicar antes de desplegar la web; las llamadas existentes siguen funcionando sin el parámetro. |
| 2026-10-18 | `2026-10-18_borrar_pregunta.sql` | Nueva RPC `borrar_pregunta(uuid)`: elimina la pregunta de todos los tests y de fallos, favoritas, respuestas y repasos (cascada). Exige admin o `pregunta.borrar`. Habilita el botón 🗑️ del quiz. |
| 2026-12-23  | `2026-12-23_formatos_tarjeta_hueco.sql`    | Tarjetas y huecos. Añade `preguntas.formato` (`opciones`, `tarjeta` o `hueco`), `respuestas.parcial` («a medias») y el formato en el hash de contenido, sin cambiar el de las preguntas existentes. La validación y las altas tienen en cuenta el formato, y las preguntas que recibe la app traen `formato` y `alternativas`. `registrar_respuesta` gana `p_parcial` (la caja de repaso no cambia), y las tarjetas y los huecos no dan XP ni cuentan en la nota. Los temáticos y los simulacros solo usan preguntas de opciones. Se escribió sobre las funciones vivas (`db/vivo/`). Vuelta atrás: `…_rollback.sql`. Pruebas: `scripts/test_sql.sh`. |
| 2026-12-23b | `2026-12-23b_indice_enunciado_hash.sql`  | `preguntas_enunciado_norm_idx` pasa de btree a hash: un btree no admite filas de más de 2704 bytes y los ejercicios de supuesto llevan el escenario del examen en el enunciado. Solo se usa en búsquedas por igualdad. Pruebas: `scripts/test_sql.sh` (`db/tests/test_enunciado_largo.sql`). |
| 2026-12-23c | `2026-12-23c_rendimiento_listas.sql`      | Lista de tests más rápida. Las políticas RLS envuelven `jwt_usuario_id()`, `es_admin()`, `jwt_roles()` y `tiene_permiso('…')` en `(SELECT …)`, que se evalúan una vez por consulta y no fila a fila; la migración las reescribe todas a partir de su texto en `pg_policies` (con `lock_timeout` de 5 s: si falla por bloqueo, se repite). `listar_etiquetas` cuenta preguntas y tests en una pasada (antes, una por etiqueta), con el mismo resultado. Índice `intentos (usuario_id, test_id)` para el filtro «pendientes». En la réplica con el volumen de producción: etiquetas de 1,2 s a 30 ms y «pendientes» de 440 ms a 4 ms. Pruebas: `scripts/test_sql.sh` (`db/tests/test_rendimiento.sql`, con las políticas de `db/tests/politicas_rls.sql`). |

## Al aplicar cada delta

1. Backup previo (por si algo sale mal):
   ```bash
   docker compose -f deploy/core/docker-compose.yml exec db \
       pg_dump -Fc -U aprentix -d aprentix \
       > db/backups/aprentix_$(date +%F).dump
   ```
2. pgAdmin → conecta al servidor `aprentix` → Query Tool → abre el
   fichero y pulsa Execute (F5).
3. Revisa los `NOTICE` al final: el script imprime un pequeño resumen
   con los objetos creados.
4. El script hace `NOTIFY pgrst, 'reload schema'` al final; PostgREST
   recarga su esquema sin necesidad de reiniciar el contenedor.
