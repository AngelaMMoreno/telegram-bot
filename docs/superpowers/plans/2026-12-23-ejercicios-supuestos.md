# Ejercicios de supuesto práctico — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Practice exercises for the development part of the supuesto práctico (GSI + Madrid). Each exercise is a tarjeta marked `[[ejercicio]]` whose solution renders Markdown, zoomable diagram images and highlighted code. The plan ships a first batch of ~30 exercises (E-R, clases, casos de uso, secuencia; N1–N2).

**Architecture:** The DB does not change. In `web/tests/app.js`, tarjetas whose statement starts with `[[ejercicio]]` render the statement and the answer as sanitized Markdown (marked + DOMPurify, already vendored), with highlight.js on code and an image viewer overlay. Content lives in `/home/ccobos/Documentos/Opo/Supuestos desarrollo/`. Diagrams are rendered with podman `docker.io/plantuml/plantuml` (PlantUML for UML, `dot` for E-R), the SVGs are uploaded to Teoría, and the tests are synced to both oposiciones.

**Tech Stack:** vanilla JS, marked, DOMPurify, highlight.js 11 (vendored), Playwright e2e, Python 3, PlantUML + Graphviz via podman.

**Spec:** `docs/superpowers/specs/2026-12-23-ejercicios-supuestos-design.md`

## Global Constraints
- Marker: the statement starts with `[[ejercicio]]` (first line). The app hides it.
- Tarjetas without the marker render exactly as today (`textContent`).
- Button copy for exercises: «Ver solución», «No me salió», «A medias», «Me salió». The values stay `no|medias|si`.
- List views show `tituloPregunta(q)` = the first `# ` heading of an exercise without `#`, otherwise `q.text`.
- Images: `https://aprentix.es/teoria/api/ver?ruta=<urlencoded>`. Teoría root folder «Supuestos de desarrollo» with subfolder `img`, assigned to oposiciones GSI `64cdf3b2-2d88-4652-aaed-57342631c289` and Madrid `bf46ace8-f30c-40f0-a3cc-935f86bd0198`.
- E-R in DOT with the guide §6.5 notation; everything else in PlantUML UML.
- Test titles: `Supuestos · N<n> · <Familia>`. Tags: `supuestos desarrollo`, `supuestos N<n>`, `supuestos <familia>`.
- Work on `main`. Commit trailer: `Co-Authored-By: Claude Opus 5.5 (1M context) <noreply@anthropic.com>`.

## Review Focus
1. Old tarjetas («Memoria») must look identical. → e2e asserts the tarjeta text is still plain (`.md-rico` absent).
2. XSS: Markdown from the DB goes through DOMPurify, and `<script>` and `onerror` are stripped. → unit test on `renderRico`.
3. Viewer on mobile: tap opens, ✕ and Esc close, and «Abrir en pestaña nueva» uses the image URL. → e2e on iPhone 13 and desktop.
4. Lists (fallos, favoritas, búsqueda, detalle) show the title, not the raw Markdown. → unit test on `tituloPregunta`.
5. A missing image or a broken SVG must not break the card. The alt text is shown. → e2e with a 404 image.

---

### Task 1: Vendor highlight.js and load the renderers in the tests SPA
**Files:**
- Create: `web/shared/vendor/highlight/highlight.min.js` and `web/shared/vendor/highlight/github.min.css`, built from cdnjs highlight.js 11.9.0 (core plus `sql`, `json`, `xml`, `yaml`, `java`, `bash`, `plaintext`).
- Modify: `web/tests/index.html` (script and link tags before `app.js`). Check that `marked.min.js` and `purify.min.js` exist in `web/shared/vendor/`.

- [ ] Download, add the tags, and run `node --check`. The e2e test in Task 2 proves the scripts load.

### Task 2: Rich rendering, viewer and list titles in `app.js`
**Files:** Modify `web/tests/app.js`, `web/tests/style.css` and `web/service-worker.js` (v23). Test: `scripts/tests/test_memoria.cjs` and `scripts/tests/e2e_memoria.cjs`.

**Interfaces (top-level functions):**
- `esEjercicio(q) -> boolean`: is it a tarjeta whose text starts with `[[ejercicio]]`?
- `renderRico(md: string) -> string`: sanitized HTML from `DOMPurify.sanitize(marked.parse(md))`, with the marker removed and every `img` getting `loading="lazy"`.
- `tituloPregunta(q) -> string`: the title of an exercise (or its first non-empty line without `#`), otherwise `q.text`.
- `abrirVisor(src: string, alt: string)` / `cerrarVisor()`.

**Steps:**
- [ ] **Unit tests in test_memoria.cjs.** Use a fake `marked` (`s => s`) and a fake `DOMPurify` so the test only checks the wiring:
  - `esEjercicio({formato:'tarjeta', text:'[[ejercicio]]\n# E-R'})` is true;
  - `esEjercicio({formato:'tarjeta', text:'¿Qué es?'})` is false;
  - `tituloPregunta({text:'[[ejercicio]]\n# Nivel 1 · E-R licencias\nUn ciudadano…'})` is `'Nivel 1 · E-R licencias'`;
  - `tituloPregunta({text:'¿Qué es SLAAC?'})` is `'¿Qué es SLAAC?'`.

  Run them and watch them FAIL.
- [ ] **E2E scenario (desktop + iPhone 13).** The question is an exercise whose answer has an SVG image (data URL in the test), a ```sql block and a `<details>`:
  - the statement shows a rendered `h1` and no `[[ejercicio]]`;
  - the button reads «Ver solución»;
  - after revealing, `#memoria-respuesta img` and `pre code.hljs` exist;
  - clicking the image opens `#visor-img` with that src;
  - Esc closes it, and a tap on ✕ closes it too;
  - the rating buttons read «Me salió»;
  - an injected `<img src=x onerror=alert(1)>` has no `onerror` attribute;
  - an old tarjeta still renders plain (no `.md-rico`);
  - a 404 image leaves its alt text visible and no page errors.

  Run it and watch it FAIL.
- [ ] Implement:
  - in `renderMemoria` and `revelarMemoria`, branch on `esEjercicio`, using `innerHTML = renderRico(...)` plus the class `md-rico` and `hljs.highlightElement` on each `pre code`;
  - set the labels;
  - add a delegated click on `.md-rico img` → `abrirVisor`;
  - visor: overlay `#visor` with `#visor-img`, a ✕ button, a «Abrir en pestaña nueva» link, Esc to close; tap toggles `fit`/`real` (overflow:auto for panning); wheel zooms;
  - lists: replace `esc(q.text)` with `esc(tituloPregunta(q))` in fallos, favoritas, búsqueda and detalle del test;
  - CSS for `.md-rico` (headings, tables, code, details, responsive img) and the visor;
  - `CACHE_VERSION` v23.
- [ ] Run the whole suite and confirm it PASSES. Look at the screenshots.
- [ ] Commit: `feat(app): ejercicios con Markdown, diagramas ampliables y código`. Push.

### Task 3: Content pipeline
**Files (in `/home/ccobos/Documentos/Opo/Supuestos desarrollo/`):** `render.py`, `validar.py`, `test_validar.py`, `subir.py`, `README.md` and `ejercicios/<familia>/…`.

**Exercise file format** `ejercicios/<familia>/N<n>_<slug>.md`:

```
---
titulo: Nivel 1 · E-R de solicitudes de licencia
familia: Entidad-relación          # Entidad-relación | Clases | Casos de uso | Secuencia
nivel: 1
origen: propio                    # o «GSI 2026 sup. 1 p. 3», «Madrid práctica 2»…
---
## Enunciado
…markdown…
## Solución
…markdown con ![alt](img/<slug>.svg) y ```sql…```
## Errores típicos
- …
```

**Scripts:**
- `render.py`: renders `ejercicios/**/img/*.puml` → `.svg` (PlantUML in podman, `--userns=keep-id`) and `*.dot` → `.svg` (`--entrypoint dot`). It only re-renders when the source is newer and fails if an SVG contains «suppressed» or «Syntax Error».
- `validar.py`:
  - front matter is complete, with familia in the list and nivel 1–4;
  - the three sections are present;
  - every `img/…svg` exists;
  - the solution has an image, a code block or ≥300 chars of prose;
  - the statement mentions no tema numbers (`\bT\d{2}\b`).

  Tests in `test_validar.py` (unittest).
- `subir.py`:
  1. create the Teoría folders and assign them to both oposiciones;
  2. upload or update the SVGs;
  3. build each question: statement `[[ejercicio]]\n# {titulo}\n\n{enunciado}`, answer = Solución with the image paths rewritten to the absolute `/teoria/api/ver` URL, explicacion = Errores típicos (plain text);
  4. one test per (nivel, familia), synced with `sincronizar_test_en_oposicion` (GSI) and `asignar_tests_a_oposiciones` (both oposiciones);
  5. tags as in the Global Constraints.

  It is idempotent and runs `validar` first.

**Steps:**
- [ ] Write `test_validar.py` (missing section, missing image, tema number, valid file). Watch it FAIL, implement `validar.py`, and watch it PASS.
- [ ] Implement `render.py` and `subir.py`. Dry-run `subir.py --dry` and check it prints the payloads.

### Task 4: First batch of exercises (~30) + review + upload
- [ ] Agents write the exercises, one family each (E-R, clases, casos de uso, secuencia). Each family gets 3–4 N1 and 3–4 N2. Each agent:
  - renders its diagrams;
  - views its own PNG previews;
  - runs `validar.py`.

  Base them on Madrid scenarios and the AGE (licencias, padrón, tasa de basuras, citas, ayudas, comisiones de servicio). E-R uses the guide §6.5 notation, with at least one generalization and one weak entity in N2.
- [ ] A review agent checks notation and correctness against a checklist and lists fixes. Apply them.
- [ ] Ask Carlos to redeploy `app` in Dokploy.
- [ ] Run `subir.py`. Verify via the API that 8 tests exist with `[[ejercicio]]` questions.
- [ ] Run Playwright on aprentix.es (desktop + iPhone): open «Supuestos · N1 · Entidad-relación», reveal, check the image loads (naturalWidth > 0), open the viewer and take a screenshot. Then `resetear_mis_repasos` for the tests touched.
