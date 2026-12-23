# Ejercicios de supuesto práctico (desarrollo) en Aprentix — diseño

Fecha: 2026-12-23 · Pedido por: Carlos

## 1. Intención

Carlos quiere practicar en Aprentix el **segundo ejercicio (supuesto práctico)** de **GSI (AGE)** y del
**Ayuntamiento de Madrid (Técnico Medio TIC, A2)**. El foco es **desarrollo**, no sistemas ni infraestructura.
La práctica empieza con ejercicios pequeños y sube hasta supuestos completos.

Cómo practica: lee el enunciado, lo resuelve **en papel como en el examen**, pulsa «Ver solución»,
compara y se puntúa (No me salió · A medias · Me salió). La solución debe poder llevar:
- **imágenes de diagramas que se amplían**;
- **bloques de código**;
- **desarrollos escritos** como en el examen.

Lo que dicen los exámenes reales (fuente: `Opo/Estado/Informática/.trabajo/supuestos_gsi/00_Guia_supuesto_GSI.md`,
secciones 2.2 a 2.4, y `Ayuntamiento Madrid/Tecnico Medio TIC 2026/Segundo Examen/`):
- En GSI, el supuesto de desarrollo cae en todas las convocatorias desde 2022, con unos **tres diagramas**: casos de
  uso o contexto, E-R extendido (en 2022, de clases) y arquitectura lógica. También aparecen Git con entornos,
  Scrum con cifras, pruebas y despliegue, app móvil y XSD.
- En Madrid se piden arquitectura por capas, modelo de datos y, como ejemplo, «diagrama de componentes o de casos
  de uso». El material de práctica usa además diagramas de secuencia.

## 2. Objetivos, no objetivos, anti-objetivos

**Objetivos**
- Ejercicios graduados por **familia** y **nivel** dentro de los tests de Aprentix, con repaso espaciado.
- Soluciones con imágenes ampliables, código resaltado y desarrollos, legibles en móvil y en ordenador.
- Visibles en las oposiciones **GSI** y **Ayuntamiento Técnico Medio TIC**.

**No objetivos**
- Corregir automáticamente los diagramas o el texto: la corrección es por autoevaluación.
- Ejercicios de sistemas o infraestructura (red, CPD, copias): fuera, salvo lo que toca a desarrollo
  (arquitectura lógica, despliegue de la aplicación).
- Editor de diagramas en la app.

**Anti-objetivos**
- Diagramas hechos con texto (ASCII) o de notación incorrecta: el tribunal puntúa la notación.
- Enunciados genéricos sin escenario: cada ejercicio tiene un caso concreto, municipal o de la AGE.
- Romper las tarjetas «Memoria» actuales.

## 3. Enfoques considerados

1. **Ejercicio dentro de los tests (ELEGIDO por Carlos).** Se reutiliza el formato `tarjeta`: enunciado → «Ver
   solución» → autoevaluación. La app aprende a pintar Markdown, imágenes ampliables y código. Aprovecha el repaso,
   los fallos y las etiquetas.
2. **Solución como página de Teoría.** Sin programar, pero la solución se abre en otra pestaña, sin zoom, y el
   repaso pierde agilidad.
3. **Sección «Supuestos» aparte.** Más libertad, pero hay que rehacer el repaso, los fallos y las etiquetas.

**Decisión de Claude dentro de la 1:** **no se crea un formato nuevo en la BBDD.** Un ejercicio *es* una tarjeta
(destapar y puntuarse) con contenido enriquecido. Así no hay migración SQL ni paso por pgAdmin, solo el redespliegue
de `app`. Coste: las etiquetas de los botones son las de la tarjeta. Se distinguen por una marca en el enunciado,
ver §4.2.

## 4. Diseño

### 4.1 Contenido de una pregunta-ejercicio (`formato: "tarjeta"`)
- `enunciado`: Markdown. Empieza por la marca `[[ejercicio]]`, que la app oculta. Lleva el título del ejercicio,
  el escenario (listas y tablas) y la cuestión. Los escenarios largos van plegados con
  `<details><summary>Ver escenario</summary>…</details>`.
- `opciones[0].texto` (la «respuesta» de la tarjeta): Markdown con:
  - el desarrollo modelo;
  - imágenes `![Diagrama E-R](https://aprentix.es/teoria/api/ver?ruta=…svg)`;
  - bloques de código con lenguaje (```sql, ```json, ```xml, ```yaml, ```java, ```bash).
- `explicacion`: texto plano, como hoy. Lleva los errores típicos, los criterios que puntúan y el enlace
  «Consultar teoría».

### 4.2 Frontend (`web/tests/`)
- **Markdown en tarjetas:** si el enunciado empieza por `[[ejercicio]]`, el enunciado y la respuesta se pintan con
  `marked` + `DOMPurify`, ya vendorizados en `web/shared/vendor/` para Teoría. Si no, se mantiene `textContent` como
  hoy. Las tarjetas «Memoria» no cambian.
- **Botones en ejercicios:** «Ver solución» y «No me salió · A medias · Me salió», con los mismos valores internos
  (`no`, `medias`, `si`).
- **Código resaltado:** `highlight.js` vendorizado (núcleo + sql, json, xml, yaml, java, bash, plaintext) en
  `web/shared/vendor/`. Se aplica a los `pre code` de la solución.
- **Imágenes ampliables:** tocar una imagen abre un visor a pantalla completa con fondo oscuro.
  - Primer toque: ajustada a pantalla. Otro toque: tamaño real con desplazamiento.
  - Rueda o pellizco: zoom.
  - Botón «Abrir en pestaña nueva», que da el zoom nativo del navegador.
  - Botón ✕ y Esc para cerrar.
- `DOMPurify` debe permitir `details`/`summary`, que ya están en su lista por defecto. Cada `img` lleva
  `loading="lazy"`.
- Cambio de `CACHE_VERSION` (y redespliegue de `app`).

### 4.3 Imágenes
- Los diagramas se escriben en **PlantUML** (`.puml`) y se renderizan a **SVG** en local con `plantuml.jar`. Java
  está instalado. Se usa la disposición Smetana (`!pragma layout smetana`) si no hay Graphviz.
- **E-R extendido con la notación de la guía** (`00_Guia_supuesto_GSI.md` §6.5):
  - entidad: rectángulo en mayúsculas;
  - entidad débil: rectángulo doble, con rombo doble en su relación identificadora;
  - relación: rombo con verbo;
  - **(mín,máx) en cada extremo, junto a la entidad a la que se refiere**;
  - identificador subrayado;
  - generalización: triángulo **«ES UN»** con «total/parcial, exclusiva/solapada».

  `@startchen` de PlantUML no dibuja así ni el triángulo ni las etiquetas, por eso los E-R se escriben en
  **Graphviz DOT** (formas `box` con `peripheries=2`, `diamond`, `triangle`, `ellipse`; `taillabel` y `headlabel`
  para las cardinalidades).
- Clases, secuencia, casos de uso, actividad, estados, componentes y despliegue van en **PlantUML** (UML).
- **Renderizado:** contenedor `docker.io/plantuml/plantuml` con podman, que incluye Graphviz. Así no hay que
  instalar nada en la máquina.
- Las SVG se suben a la Teoría de Aprentix: carpeta raíz **«Supuestos de desarrollo»**, asignada a GSI y Madrid con
  `set_carpeta_oposiciones`, subcarpeta `img/`.
  - La app las pide por `/teoria/api/ver?ruta=…`, que autentica con la cookie `aprentix_token` del dominio.
  - Quien no tenga permiso de teoría no verá la imagen. Se acepta: Carlos sí lo tiene, y el texto alternativo
    describe el diagrama.

### 4.4 Catálogo y niveles
**Familias (solo desarrollo):**
- E-R extendido;
- clases;
- casos de uso y contexto;
- secuencia;
- actividad y estados;
- arquitectura lógica, componentes y despliegue de la aplicación;
- SQL (crear tablas y consultas);
- API REST y JSON;
- XML y XSD;
- Git y CI/CD (ramas, entornos, YAML de pipeline);
- Scrum con cifras;
- pruebas y puesta en producción;
- requisitos (funcionales y no funcionales, historias de usuario).

**Niveles:**
- N1 · mínimo: 2-4 elementos, un concepto.
- N2 · un artefacto completo a partir de un enunciado corto (5-10 líneas).
- N3 · una pregunta real de examen (GSI 2022-2026, simulacros, Madrid) con su escenario.
- N4 · supuesto completo: un test con todas sus cuestiones en orden.

**Primera entrega:** E-R, clases, casos de uso y secuencia en N1 y N2, unos 30 ejercicios en 8 tests:
«Supuestos · N1 · Entidad-relación», «Supuestos · N2 · Clases», etc. Cuando Carlos los pruebe, se hacen el resto
de familias y los niveles N3 y N4.

### 4.5 Pipeline de contenido (fuera del repo)
**Carpeta:** `/home/ccobos/Documentos/Opo/Supuestos desarrollo/`

**Ficheros:**
- `ejercicios/<familia>/N<nivel>_<slug>.md`: un ejercicio por fichero. Lleva una cabecera YAML con
  `titulo, familia, nivel, origen`, y las secciones `## Enunciado`, `## Solución` y `## Errores típicos`.
  En la solución, las imágenes son locales: `![…](img/<slug>.svg)`.
- `ejercicios/<familia>/img/<slug>.puml`: la fuente del diagrama, renderizada a `.svg`.

**Scripts:**
- `render.py`: PlantUML → SVG.
- `validar.py`: cabecera completa, secciones presentes, toda imagen referenciada existe y se ha renderizado, y la
  solución tiene una imagen o código o al menos 300 caracteres de desarrollo.
- `subir.py`:
  1. sube las SVG a Teoría;
  2. reescribe las rutas locales a URL de `/teoria/api/ver`;
  3. sincroniza cada test con `sincronizar_test_en_oposicion` (GSI) y `asignar_tests_a_oposiciones` (también
     Madrid);
  4. pone etiquetas `supuestos desarrollo`, `supuestos N<n>` y `supuestos <familia>`.

  Es idempotente.

**Corrección:** las soluciones las redacta Claude a partir del material resuelto de Carlos (supuestos GSI resueltos
y Madrid) y de la teoría estándar. Un revisor comprueba la notación y la corrección técnica antes de subir.

## 5. Decisiones tomadas por Claude
- Reutilizar `tarjeta` con la marca `[[ejercicio]]` en vez de un formato nuevo, para no tocar la BBDD.
- PlantUML → SVG alojadas en Teoría, en una carpeta raíz compartida GSI + Madrid.
- Chen para E-R extendido; UML para el resto.
- `highlight.js` vendorizado y un visor propio de imágenes, sin dependencias externas en tiempo de ejecución.
- Primera entrega de 4 familias en N1 y N2, unos 30 ejercicios.
- Los ejercicios **sí entran** en el repaso global y en Fallos y Favoritas: es repaso espaciado y lo que no salió
  debe volver. En las vistas de lista (fallos, favoritas, búsqueda, detalle del test) se muestra el **título del
  ejercicio**: la primera línea `#`, sin `[[ejercicio]]` ni HTML, no el Markdown crudo. Solo cambia el frontend.
- **Revisión antes de subir:** una pasada de un revisor (agente) que comprueba la notación y la corrección
  técnica con una lista de control. Carlos revisa usándolos.
- **Títulos estables:** el título y el enunciado de un ejercicio no se cambian después de publicarlo, porque
  `sincronizar` reconoce la pregunta por su enunciado. Las correcciones van en la solución o en los errores
  típicos, y así se conserva el historial de repaso.

## 6. A criterio de quien lo construya
- Estilos del visor y del Markdown, coherentes con la app.
- Paquete exacto de `highlight.js`.
- Versión de PlantUML.
- Reparto concreto de los 30 ejercicios entre familias y niveles.
