# Tarjetas y huecos en Aprentix — diseño

Fecha: 2026-12-23 · Pedido por: Carlos (cccoboss12)

## 1. Intención

Carlos prepara el **segundo ejercicio del Ayuntamiento de Madrid, Técnico Medio TIC (A2)**: una
composición escrita de 2 h sobre uno o varios epígrafes de los temas 15-69, que luego se lee en
público y el tribunal puede preguntar hasta 15 minutos. Su material es el Word
`/home/ccobos/Documentos/Opo/Temas_15_a_69_por_grupos_v24.docx` (55 temas en 9 grupos, 27 bloques
reutilizables, un «Esquema» y dos preguntas «COMPRUEBA» por tema, piezas generales y cruces de
epígrafes). El Word ya propone el método «lee · tapa · di el esquema · comprueba».

Quiere estudiarlo **en Aprentix** (le encanta la app) con preguntas, pero **sin el test de 4
opciones**: en una composición no se reconoce la respuesta entre varias, hay que sacarla de memoria.
Usará la app **en móvil y en ordenador** por igual.

Elegido por Carlos: dos formatos nuevos de pregunta.

- **Tarjeta («piensa y destapa»)**: se ve la pregunta, se piensa o se dice en voz alta, se pulsa
  «Mostrar respuesta» y uno mismo se puntúa: *No la sabía* · *A medias* · *La sabía*.
- **Hueco**: una frase del temario con uno o varios datos quitados. Se puede **escribir** la
  respuesta (la app la comprueba sin tildes ni mayúsculas, con botón «La tenía bien» si la app se
  equivoca) **o destaparla** con un toque y puntuarse como en la tarjeta (pensado para el móvil).

Ambos alimentan el **repaso espaciado (Leitner) que ya existe**: lo que no se sabe vuelve antes.

## 2. Objetivos, no objetivos, anti-objetivos

**Objetivos**
- Tarjetas y huecos usables con comodidad en móvil (toques) y ordenador (teclado).
- Que se integren con lo que ya hay: tests por oposición, repaso, test de fallos, favoritos,
  etiquetas, script de subida idempotente.
- Contenido para los 55 temas del Word, organizado para el método del propio Word.

**No objetivos**
- Corregir respuestas largas con IA o evaluar redacción.
- Una sección o app aparte.
- Cambiar nada del test de opciones para quien no use los formatos nuevos.
- Telegram (no hay bot que envíe preguntas; el notificador solo cuenta pendientes).

**Anti-objetivos (sería un fracaso aunque funcione)**
- Romper o alterar los tests, simulacros, notas o el repaso de los demás usuarios (la app la usa
  más gente; AngelaMMoreno también trabaja en el repo — Carlos ha dado permiso para cambiarla).
- Huecos tan estrictos que una respuesta buena cuente como fallo (p. ej. «RD 311/2022» vs
  «311/2022»): siempre debe haber salida («La tenía bien»).
- Tarjetas con datos que no estén en el Word: el contenido se saca del Word, no se inventa.
- Tarjetas inabarcables (pedir de memoria un párrafo entero de 10 líneas). Una tarjeta = una cosa
  que se puede decir en ~30 s.

## 3. Enfoques considerados

1. **Nuevo tipo de pregunta dentro de los tests (ELEGIDO por Carlos).** Columna `formato` en
   `preguntas`; la pantalla del test cambia según el formato. Reutiliza repaso, fallos, favoritos,
   etiquetas, filtro por oposición y subida. Coste: tocar con cuidado todo lo que da por hecho que
   hay opciones (inventario en §5).
2. **Sección «Tarjetas» aparte con tablas propias.** Más aislada, pero obliga a rehacer repaso,
   fallos, etiquetas y oposiciones: el doble de trabajo para lo mismo.
3. **Fichas en la Teoría con la respuesta plegada (`<details>`).** Inmediato y sin código, pero la
   app no sabría qué se falla y no habría repaso: va contra lo que busca.

## 4. Modelo de datos

### 4.1 `preguntas.formato`
`formato text NOT NULL DEFAULT 'opciones' CHECK (formato IN ('opciones','tarjeta','hueco'))`.
Todas las preguntas existentes quedan en `'opciones'`.

### 4.2 Dónde va la respuesta (se reutiliza `opciones`, así no cambian tipos ni el embedding)
- **tarjeta**: `opciones = [{"texto": "<respuesta>", "correcta": true}]` (exactamente 1). La
  respuesta puede tener saltos de línea (listas cortas). `explicacion` opcional: ampliación y/o
  enlace «Consultar teoría».
- **hueco**: el `enunciado` lleva N marcas `____` (4 o más guiones bajos seguidos), N entre 1 y 3.
  `opciones` tiene N elementos, uno por hueco y en orden:
  `{"texto": "311/2022", "alternativas": ["RD 311/2022", "Real Decreto 311/2022"], "correcta": true}`.
  `texto` es la forma que se muestra al destapar; `alternativas` (opcional) son otras formas aceptadas.
- `correcta: true` en todos los elementos de los formatos nuevos, para que
  `embeddings/worker.py` (que embebe enunciado + opción correcta, o la primera) siga funcionando
  sin cambios.

### 4.3 Validación (`_normalizar_opciones` / `_normalizar_preguntas`, y su copia en
`subir_test_a_oposicion`, `importar_test_normalizado`, `scripts/importar_oposicion.py`)
- `opciones`: igual que hoy (≥2, ≥1 correcta).
- `tarjeta`: exactamente 1 elemento con `texto` no vacío.
- `hueco`: nº de marcas `____` del enunciado = nº de elementos (1-3), cada uno con `texto` no vacío.
- El campo `formato` del JSON de subida es opcional (por defecto `opciones`) y debe atravesar
  `_normalizar_preguntas` → `reemplazar_preguntas_test` / inserción.

### 4.4 Hash de deduplicación
`hash_contenido` y `_hash_pregunta` deben incluir el formato para que una tarjeta y un hueco con el
mismo texto no colisionen, **sin cambiar el hash de las preguntas existentes**: concatenar el
formato solo cuando no sea `'opciones'` (p. ej.
`md5(lower(btrim(enunciado)) || '|' || lower(opciones::text) || CASE WHEN formato='opciones' THEN '' ELSE '|'||formato END)`).
Las dos definiciones deben quedar idénticas (la columna generada se recrea como en
`db/migraciones/2026-10-10_api_editar_tests.sql:46-60`).

### 4.5 Resultado «a medias»
`respuestas` sigue con `correcta boolean`; se añade `respuestas.parcial boolean NOT NULL DEFAULT false`.
«A medias» se guarda como `correcta=false, parcial=true, opcion_elegida='A medias'`.

## 5. Backend (SQL)

**Aviso importante: el esquema del repo no coincide con producción.** En `01_esquema.sql`,
`registrar_respuesta` y `finalizar_intento` devuelven `void`, pero el frontend espera jsonb
(logros, XP, racha) — esas versiones venían de migraciones borradas en el commit `03fa409`
(`2026-07-03_logros_notificaciones.sql`, `2026-07-07_xp_por_test.sql`) y existe en prod
`_gamif_desglose_test`. **Antes de cualquier `CREATE OR REPLACE`, volcar las definiciones vivas**
(`pg_get_functiondef`) de las funciones a tocar y partir de ellas; de paso, sincronizar
`01_esquema.sql` con lo vivo.

### 5.1 `registrar_respuesta`
Añadir el resultado parcial. Al cambiar la firma hay que `DROP FUNCTION` de la antigua y volver a
hacer `GRANT` (ver línea ~3714). Propuesta: nuevo parámetro `p_parcial boolean DEFAULT false`.
- `p_parcial = true` (A medias): la caja **no cambia** (si no tenía fila, se crea en caja 1);
  `ultima_en = now()`; `aciertos` y `fallos` no cambian; el marcador `fallo` **no se toca** (ni se
  añade ni se quita). Se inserta la fila en `respuestas` con `parcial = true`.
- Gamificación: **las respuestas a tarjetas y huecos no pasan por `_gamif_on_respuesta`** (ni XP,
  ni rachas, ni retos), y el XP de fin de test (`finalizar_intento` / `_gamif_desglose_test`) solo
  cuenta preguntas de opciones. Lo ha autorizado Carlos («no incluyas esas preguntas para
  experiencia si es más fácil»). La gamificación de los tests de opciones no cambia.
- «La sabía» y «La tenía bien» = `p_correcta=true`; «No la sabía» y hueco fallado = `p_correcta=false`.
  La lógica actual de cajas (sube 1 / baja 2 y vence ya) no cambia.

### 5.2 Constructores de preguntas para el frontend
Añadir `"formato": p.formato` al JSON de cada pregunta en: `obtener_preguntas_test`,
`reanudar_intento`, `mis_fallos`, `mis_favoritas`, `mis_favoritas_agrupadas`,
`preguntas_de_tests`, `preguntas_repaso_test`, `preguntas_repaso_global`. Para huecos el array
`options` debe incluir también `alternativas` (además de `text`/`isCorrect`). Paso directo
(`opciones` crudo) en `descargar_test`, `obtener_test`, `editar_pregunta`: añadir `formato`.

### 5.3 Selectores
- `generar_test_tematico` y `crear_test_tematico_multi`: solo `formato = 'opciones'` (los
  temáticos aleatorios son tests de opciones para todos los usuarios).
- `crear_simulacro`: rechazar un test que contenga preguntas no `opciones` (los simulacros tienen
  nota de corte y penalización).
- `crear_mega_test`, fallos, favoritos y repaso (por test y global): admiten mezcla; la pantalla
  pinta cada pregunta según su formato.

### 5.4 Estadísticas
- `intentos.tipo` **no cambia** (es la clave de reanudación: `intento_pendiente`, `attempt_type`).
  Las estadísticas excluyen por formato de la pregunta: `mi_progreso` y `mi_progreso_detallado`
  solo cuentan respuestas a preguntas `formato='opciones'` (un intento sin ninguna no tiene nota).
  Así no se hunde la nota de test de nadie.
- `reanudar_intento` / `intento_pendiente`: contar `parcial` aparte (o al menos no romper).

### 5.5 Despliegue de BBDD
Migración idempotente nueva en `db/migraciones/2026-12-23_formatos_tarjeta_hueco.sql`, terminada
en `NOTIFY pgrst, 'reload schema'`; reflejarla en `01_esquema.sql`, `db/migraciones/README.md`,
`db/ESTADO_BBDD.md`, `db/API_TESTS_OPOSICION.md` y `db/PROMPT_AGENTE_SUBIDA_TESTS.md`.
Se aplica contra la BBDD viva desde pgAdmin (Query Tool) con `pg_dump` previo (DESPLIEGUE.md §8).

## 6. Frontend (`web/tests/app.js`, `web/tests/index.html`)

Una pregunta sin `formato` se trata como `'opciones'` (compatibilidad con cachés y respuestas
antiguas).

### 6.1 Flujo común
- `startQuiz` / `iniciarQuizDesdeReanudacion`: no barajar `options` en tarjetas ni huecos (en
  huecos el orden importa). Sí se barajan las preguntas, como hoy.
- Temporizador: **desactivado** en tarjetas y huecos (no se llama a `responder(null)` por tiempo).
- `renderPregunta` despacha por formato; `#quiz-options` se reutiliza como contenedor.
- La explicación (`renderExplanation`, con enlace a teoría) se muestra tras puntuar, como hoy.

### 6.2 Tarjeta
```
T16 · Di las 5 dimensiones del ENS y sus 3 categorías
                 [ Mostrar respuesta ]          (Espacio / Enter)
───────────────────────────────────────────────
confidencialidad, integridad, disponibilidad,
autenticidad y trazabilidad · básica, media, alta
 [ No la sabía ]   [ A medias ]   [ La sabía ]   (1 / 2 / 3)
```
Botones grandes, a todo el ancho en móvil.

### 6.3 Hueco
```
El ENS lo regula el RD [________] y la auditoría es cada [____] años.
              [ Comprobar ]   [ Destapar ]
```
- **Comprobar** (Enter): normaliza (minúsculas, sin tildes, espacios colapsados, sin puntuación
  final; se conservan dígitos, `/`, `.` y `-` internos) y compara con `texto` y `alternativas` de
  cada hueco. Acierto si todos coinciden. Si alguno falla: se marca cuál, se muestra la respuesta
  correcta y dos botones: **La tenía bien** (cuenta como acierto) · **Seguir** (fallo).
- **Destapar**: rellena los huecos con la respuesta y muestra los tres botones de la tarjeta.
- En móvil el teclado no debe autocorregir (`autocapitalize="off" autocorrect="off" spellcheck="false"`).
- Lo que se guarda en `p_texto`: lo escrito (huecos separados por ` | `), o «Destapada».

### 6.4 Resumen y puntuación
- `finalizarQuiz` / `renderQuizSummary`: la nota (aciertos − fallos/3) se calcula **solo con
  preguntas de opciones**. Si la sesión tiene tarjetas/huecos, el resumen añade
  «Sabidas · A medias · No sabidas». Si no hay ninguna de opciones, no se muestra nota.
- `intentos.tipo` se mantiene como hoy (ver §5.4).

### 6.5 Editor de pregunta (`abrirEditorPregunta`, submit `#form-pregunta`)
El formato no se edita. Para tarjeta, el textarea es la respuesta entera. Para hueco, una línea
por hueco con alternativas separadas por `|` (primera = la que se muestra). La validación del
editor (hoy «≥2 opciones y una con `*`») pasa a depender del formato. El editor hace `PATCH`
directo a `/preguntas`: debe validar igual que §4.3.

### 6.6 Teclado y caché
- Atajos numéricos (líneas ~1678-1681) adaptados por formato (1/2/3 = puntuación; en huecos
  escribiendo, los dígitos van al campo, no son atajos).
- Subir `CACHE_VERSION` en `web/service-worker.js` (hoy `aprentix-v20`) para que los clientes
  reciban el nuevo `app.js`. Redeploy solo del stack `app` en Dokploy.

### 6.7 Pruebas
Siguiendo el estilo de `scripts/tests/*.cjs` (extraer funciones de `app.js` y ejecutarlas en
`vm`): tests de la normalización y comparación de huecos, de la cuenta de marcas `____`, y de la
puntuación mixta. Tests Python de validación de `importar_oposicion.py` para los nuevos formatos.
`node --check web/tests/app.js`. Antes del despliegue, probar a mano en móvil (Playwright con
emulación de teléfono) y escritorio: tarjeta, hueco escrito, hueco destapado, repaso con mezcla.

## 7. Contenido (fuera del repo)

**Dónde:** `/home/ccobos/Documentos/Opo/Ayuntamiento Madrid/Tecnico Medio TIC 2026/Segundo Examen/memoria/`
- `fuente/temas.txt` — texto extraído del Word v24 (la única fuente).
- `tarjetas/T15.json` … `T69.json` — preguntas de cada tema, legibles y revisables a mano.
- `validar_memoria.py` — comprueba formato (§4.3) y que **cada respuesta de hueco aparece
  literalmente en el texto del tema** del que sale (evita datos inventados), y que cada respuesta
  de tarjeta procede del esquema, del texto o de las fichas de bloque.
- `subir_memoria.py` — sube con `sincronizar_test_en_oposicion` (idempotente), reutilizando el
  cliente de `Estado/Informática/.trabajo/subida/api.py` y las credenciales de `Opo/.env`.

**Qué tarjetas y huecos por tema** (unas 6-8 tarjetas y 5-8 huecos):
- Tarjeta «Di el esquema del T__ (título corto)» → el esquema azul, partido por «·» en líneas.
  Si el esquema es largo, partir en 2 tarjetas por epígrafe.
- Las dos preguntas COMPRUEBA, con la respuesta sacada del texto del tema.
- Por cada bloque reutilizable del tema: «¿Con qué temas relacionas X?» (de «Relaciónalo con») y
  «¿Cómo te pueden pedir X en el enunciado?» (de «Te lo pueden pedir como»). Son las que más
  sirven para la lectura ante el tribunal.
- Huecos: datos clave del texto (normas y artículos, plazos, cifras, listas cortas de 2-5
  elementos), máximo 3 huecos por frase.

**Tests extra:** «Piezas generales» (introducción, normativa, aplicación, conclusión: tarjeta
«Di las ideas de…» con 4-6 ideas, no el párrafo literal), «Bloques reutilizables» (27 bloques:
título → idea esencial en 2-3 líneas) y «Cruces de epígrafes» (sesión 4 del Word).

**Organización en Aprentix:** oposición «Ayuntamiento Técnico Medio TIC» (carpeta de teoría
`/Ayuntamiento Tecnico Medio TIC`; su id se obtiene por la API). Un test por tema, mezclando
tarjetas y huecos: título `Memoria · T16 · ENS, ENI y documento electrónico`. Etiquetas
`madrid memoria grupo N` (N = 1-9, los grupos del Word) y `madrid memoria` (deben existir en el
catálogo, `crear_etiqueta`). Descripción con enlace a la teoría si existe el fichero. Los tests se
crean con `publico=false` como el resto y **los ve cualquiera de la oposición** (decisión de Carlos).

## 8. Orden de trabajo y seguridad del despliegue
No hay entorno de pruebas: todo se prueba en producción, así que:
- Se trabaja **directamente en `main`** (decisión de Carlos), con tests automáticos antes de cada
  commit. No hace falta revisión de AngelaMMoreno (Carlos lo ha autorizado).
- **Acceso a la BBDD viva: lo hace Carlos en pgAdmin.** Puntos de entrega: (a) Claude le da una
  consulta de volcado (funciones, tablas, restricciones y triggers de `public`) y Carlos guarda el
  resultado en un CSV; hasta tenerlo no se escribe SQL. (b) Claude le da la migración y el
  rollback; Carlos hace `pg_dump`, ejecuta la migración y redespliega `app` en Dokploy.
- La migración trae su **script de vuelta atrás** (`…_rollback.sql`: restaura la firma antigua de
  `registrar_respuesta` con su `GRANT`, quita `formato`/`parcial` y el hash nuevo).
- La primera prueba es **un test de tarjetas y huecos solo para probar** (unas 6 preguntas del
  T16), en la oposición de Madrid; se borra cuando estén los de verdad.
- El contenido se sube por lotes: primero el **grupo 1** del Word (5 temas) para que Carlos pruebe
  los formatos y el tipo de tarjetas; con sus correcciones, el resto. Después de que empiece a
  estudiar, las correcciones deben conservar el id de la pregunta (revisar la lógica de
  reutilización de `reemplazar_preguntas_test`) para no perder su historial de repaso.

1. Volcar definiciones vivas de las funciones afectadas (§5) y sincronizar `01_esquema.sql`.
2. Migración SQL + documentación de la API.
3. Frontend + tests + `CACHE_VERSION`.
4. Aplicar migración en prod y redeploy `app`; prueba con un test de 3-4 preguntas.
5. Generar y validar el contenido de los 55 temas + 3 tests extra; subir.

## 9. Decisiones tomadas por Claude (Carlos puede corregirlas)
- Se reutiliza `opciones` para guardar respuestas en vez de columnas nuevas (no cambia embeddings
  ni tipos).
- «A medias» deja la caja igual y no toca el test de fallos.
- Sin temporizador en tarjetas y huecos.
- La nota con penalización solo cuenta las preguntas de opciones; las estadísticas excluyen por
  formato, sin tocar `intentos.tipo`.
- Temáticos aleatorios y simulacros solo con preguntas de opciones.
- Un test por tema mezclando tarjetas y huecos, más 3 tests extra; etiquetas por grupo del Word.
- Normalización de huecos sin tildes/mayúsculas, con «La tenía bien» como red de seguridad.

## 10. Lo que queda a criterio de quien lo construya
Estilos visuales concretos (siguiendo los de la app), nombres internos de funciones JS, cómo se
muestra el hueco marcado como fallado, el reparto exacto de tarjetas por tema dentro de las
pautas de §7 y la forma de volcar y sincronizar las definiciones vivas.
