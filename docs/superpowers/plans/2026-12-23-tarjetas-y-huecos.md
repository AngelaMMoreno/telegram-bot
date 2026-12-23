# Tarjetas y huecos — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Two new question formats in Aprentix (`tarjeta`, `hueco`) wired into the existing tests/repaso, plus memory-study content for the 55 Madrid A2 temas.

**Architecture:** `preguntas.formato` selects the format; answers keep living in `opciones` jsonb. One idempotent SQL migration (+ rollback) makes validation, payloads, selectors, `registrar_respuesta` and stats format-aware. `web/tests/app.js` renders per format. Content is generated from the Word into per-tema JSON, validated against the source text and uploaded with `sincronizar_test_en_oposicion`.

**Tech Stack:** PostgreSQL 16 + pgvector, PostgREST v12, vanilla JS SPA, Node `vm`/`assert` tests, Playwright (preinstalled), Python 3 scripts.

**Spec:** `docs/superpowers/specs/2026-12-23-tarjetas-y-huecos-design.md` (read it first; section refs below are §N of the spec).

## Global Constraints

- Work directly on `main`; run all tests before each commit; commit message trailer `Co-Authored-By: Claude Opus 5.5 (1M context) <noreply@anthropic.com>`.
- Claude has **no access** to the live DB or Dokploy. Live changes are handoffs to Carlos (pgAdmin + Dokploy). Never write SQL against a function before its live definition is in `db/vivo/` (Task 1).
- `formato text NOT NULL DEFAULT 'opciones' CHECK (formato IN ('opciones','tarjeta','hueco'))`.
- Hueco marker: 4+ underscores (`/_{4,}/`), 1–3 per enunciado, `opciones` length = marker count.
- Elements of non-`opciones` formats always carry `"correcta": true`.
- Hash: `md5(lower(btrim(enunciado)) || '|' || lower(opciones::text) || CASE WHEN formato='opciones' THEN '' ELSE '|'||formato END)` — existing hashes must not change.
- «A medias»: box unchanged (new row → caja 1), `ultima_en = now()`, aciertos/fallos unchanged, `fallo` marker untouched, `respuestas.parcial = true`, `correcta = false`, `opcion_elegida = 'A medias'`.
- Tarjeta/hueco answers never reach `_gamif_on_respuesta`; end-of-test XP and stats count only `formato='opciones'`.
- `intentos.tipo` semantics unchanged.
- No timer for tarjeta/hueco. No option shuffling for tarjeta/hueco.
- Button copy (exact): «Mostrar respuesta», «No la sabía», «A medias», «La sabía», «Comprobar», «Destapar», «La tenía bien», «Seguir». Summary: «Sabidas · A medias · No sabidas».
- Content only from `/home/ccobos/Documentos/Opo/Temas_15_a_69_por_grupos_v24.docx`; test title `Memoria · T16 · <título corto>`; tags `madrid memoria` + `madrid memoria grupo N`; visible to the whole Madrid oposición.

## Review Focus

1. **Resuming** an interrupted session with tarjetas/huecos (`reanudar_intento` → `iniciarQuizDesdeReanudacion`) must render them by format, not as one-option MC. → test in Task 3 (payload has `formato`) and Task 6 (e2e resume).
2. **Hueco variants**: «311/2022», «RD 311/2022», « rd 311/2022. », «Dos» vs «2» (only if listed) — accepted when matching `texto`/`alternativas` after normalisation; a wrong hueco always offers «La tenía bien». → Task 5 unit tests + Task 6 e2e.
3. **Mixed sessions** (repaso global, fallos, favoritas, mega) with MC + tarjeta: nota uses MC only; zero MC → no nota; no crash. → Task 5 (`notaQuiz`) and Task 6 e2e.
4. **Keyboard while typing** in a hueco: digits/space go to the input, not to shortcuts; Enter = «Comprobar». → Task 6 e2e.
5. **Editor** on a tarjeta/hueco keeps its format and validates per format (PATCH bypasses SQL normalisation). → Task 5 unit test of `parsearEditor`.

---

### Task 1: Live schema snapshot + local replica

**Files:**
- Create: `scripts/vivo_csv_a_sql.py`, `db/vivo/2026-12-23_vivo.sql`, `scripts/tests/test_vivo_csv.py`, `scripts/db_local.sh`

**Interfaces:**
- Produces: `db/vivo/2026-12-23_vivo.sql` (all live function definitions, tables/constraints/indices/triggers/grants as comments); `scripts/db_local.sh up|reset|psql` managing podman container `aprx-pg` (image `docker.io/pgvector/pgvector:pg16`, port 55432) loaded with `db/init/01_esquema.sql` then the live functions — used by every SQL task.

- [ ] **Step 1: Handoff** — wait for Carlos's `/home/ccobos/Documentos/Opo/aprentix_volcado.csv` (query: `/home/ccobos/Documentos/Opo/aprentix_volcado.sql`, columns `tipo,nombre,definicion`).
- [ ] **Step 2: Test** `test_vivo_csv.py`: a 3-row CSV fixture (one `funcion` with `$function$` body containing commas/newlines/quotes, one `tabla`, one `permiso`) → output contains the function body verbatim followed by `;`, and the other rows only as `--` comments.
- [ ] **Step 3: Run** `python -m unittest scripts/tests/test_vivo_csv.py` → FAIL (module missing).
- [ ] **Step 4: Implement** `vivo_csv_a_sql.py <csv> <out.sql>` with `csv` module; functions sorted by name; grants emitted as real `GRANT EXECUTE ON FUNCTION … TO …` lines.
- [ ] **Step 5: Run** test → PASS. Generate `db/vivo/2026-12-23_vivo.sql`.
- [ ] **Step 6: Implement** `db_local.sh`; `reset` = recreate container, load `01_esquema.sql` (errors tolerated, logged), create missing tables listed in the live `tabla` rows only if absent from 01_esquema (report them), then apply the live functions with `ON_ERROR_STOP=0` and print failures.
- [ ] **Step 7: Verify** `scripts/db_local.sh reset` ends with `registrar_respuesta` returning `jsonb` (`\df registrar_respuesta`) and `_gamif_desglose_test` existing. List any drift found (tables/columns absent locally) in the commit message.
- [ ] **Step 8: Commit** `chore(db): instantánea del esquema vivo y réplica local`.

### Task 2: Migration A — column, hash, validation, insertion

**Files:**
- Create: `db/migraciones/2026-12-23_formatos_tarjeta_hueco.sql` (sections 1–3; later tasks append), `db/tests/test_formatos.sql`, `scripts/test_sql.sh`
- Modify (after tests pass): `db/init/01_esquema.sql`, `scripts/importar_oposicion.py:34-40`, `scripts/tests/test_importar_oposicion.py`

**Interfaces:**
- Produces: `_normalizar_respuestas(p_formato text, p_enunciado text, p_opciones jsonb, p_idx int DEFAULT 1) RETURNS jsonb` (for `opciones` delegates to `_normalizar_opciones`; tarjeta → `[{texto, correcta:true}]`; hueco → `[{texto, alternativas:[…], correcta:true}]`, errors `pregunta_invalida` with DETAIL `Pregunta N: …`); `_hash_pregunta(p_enunciado text, p_opciones jsonb, p_formato text DEFAULT 'opciones')`; `_normalizar_preguntas` output items gain `formato`; `preguntas.formato`, `respuestas.parcial`.
- `scripts/test_sql.sh` = `db_local.sh reset` + apply migration twice (idempotency) + `psql -v ON_ERROR_STOP=1 -f db/tests/test_formatos.sql`.

- [ ] **Step 1: Tests** in `test_formatos.sql` (DO blocks with `ASSERT`, each wrapped so a failure aborts): tarjeta with 1 element OK, with 0 or 2 → `pregunta_invalida`; hueco `'El RD ____/2022 y ____ años'` with 2 elements OK, with 1 → error; hueco with 4 markers → error; `formato` 'otro' → error; existing MC row's `hash_contenido` identical before/after migration; a tarjeta and a hueco with same enunciado+opciones coexist; `subir_test_a_oposicion`/`sincronizar_test_en_oposicion` with a mixed payload store `formato` and `alternativas`; payload without `formato` → `'opciones'`; `editar_pregunta` on a tarjeta keeps formato and validates as tarjeta.
- [ ] **Step 2: Run** `scripts/test_sql.sh` → FAIL.
- [ ] **Step 3: Implement** migration sections 1–3 from the live definitions in `db/vivo/`: add columns; rebuild `hash_contenido` with the Global Constraints formula (pattern of `2026-10-10_api_editar_tests.sql:46-60`, guarded on `position('formato' IN expr)`); `_hash_pregunta`; `_normalizar_respuestas`; `formato` through `_normalizar_preguntas`, `importar_test_normalizado`, `subir_test_a_oposicion`, `reemplazar_preguntas_test`, `editar_pregunta` (add `p_formato` read from the row, never from caller). `BEGIN … COMMIT; NOTIFY pgrst, 'reload schema';`.
- [ ] **Step 4: Run** `scripts/test_sql.sh` → PASS (twice-applied).
- [ ] **Step 5:** Python validator in `importar_oposicion.py` accepts the new formats with the same rules; add cases to `test_importar_oposicion.py`; `python -m unittest discover -s scripts/tests` → PASS.
- [ ] **Step 6:** Mirror into `01_esquema.sql`; update `db/API_TESTS_OPOSICION.md:97-122` and `db/PROMPT_AGENTE_SUBIDA_TESTS.md:67-76` with the JSON of §4.2 (one tarjeta + one hueco example).
- [ ] **Step 7: Commit** `feat(db): formatos tarjeta y hueco — esquema y validación`.

### Task 3: Migration B — payloads, selectors

**Files:** Modify `db/migraciones/2026-12-23_formatos_tarjeta_hueco.sql` (section 4), `db/tests/test_formatos.sql`, `db/init/01_esquema.sql`

**Interfaces:**
- Produces: every question object from `obtener_preguntas_test`, `reanudar_intento`, `mis_fallos`, `mis_favoritas`, `mis_favoritas_agrupadas`, `preguntas_de_tests`, `preguntas_repaso_test`, `preguntas_repaso_global` gains `"formato"`; each `options[]` item gains `"alternativas"` (array, `[]` when absent). `descargar_test`, `obtener_test`, `editar_pregunta` return `formato`.

- [ ] **Step 1: Tests:** for a test with one MC + one tarjeta + one hueco, each of the 8 builders returns `formato` per question and the hueco's `options[0].alternativas`; `generar_test_tematico`/`crear_test_tematico_multi` never return non-`opciones`; `crear_simulacro` on a test with a tarjeta raises `test_no_apto_simulacro`; `crear_mega_test` copies all three.
- [ ] **Step 2: Run** `scripts/test_sql.sh` → FAIL.
- [ ] **Step 3: Implement** section 4 from live definitions (same subquery change in all builders).
- [ ] **Step 4: Run** → PASS. Mirror into `01_esquema.sql`.
- [ ] **Step 5: Commit** `feat(db): formato en las preguntas que recibe la app`.

### Task 4: Migration C — registrar_respuesta, XP, stats + rollback

**Files:** Modify migration (section 5), `db/tests/test_formatos.sql`, `01_esquema.sql`, `db/migraciones/README.md`, `db/ESTADO_BBDD.md`; Create `db/migraciones/2026-12-23_formatos_tarjeta_hueco_rollback.sql`

**Interfaces:**
- Produces: `registrar_respuesta(p_intento_id uuid, p_pregunta_id uuid, p_texto text, p_correcta boolean, p_adelantada boolean DEFAULT false, p_parcial boolean DEFAULT false)` with the live return type (expected `jsonb`); old 5-arg signature dropped; GRANTs re-issued exactly as in `db/vivo/`.

- [ ] **Step 1: Tests** (simulate the JWT user as the existing tests/helpers do, or `set_config('request.jwt.claims', …)`): parcial on box 4 → stays 4, `ultima_en≈now()`, aciertos/fallos unchanged, `respuestas.parcial`; parcial on new question → caja 1; parcial keeps an existing `fallo` marker and does not create one; tarjeta answered correct → box +1 like MC; tarjeta/hueco answers do not change any gamification table touched by `_gamif_on_respuesta` (snapshot row counts before/after); MC answer still does; `finalizar_intento` XP/nota for a test with 2 MC + 3 tarjetas equals the value for the 2 MC alone; `mi_progreso`/`mi_progreso_detallado` ignore tarjeta answers; rollback script applied after the migration restores the 5-arg signature and the original `hash_contenido`, then the migration re-applies cleanly.
- [ ] **Step 2: Run** `scripts/test_sql.sh` → FAIL.
- [ ] **Step 3: Implement** section 5 + rollback, from live definitions.
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5:** Docs: row in `db/migraciones/README.md`, §4.10/§7 of `db/ESTADO_BBDD.md`.
- [ ] **Step 6: Commit** `feat(db): resultado «a medias» y estadísticas por formato`.

### Task 5: Frontend pure helpers

**Files:** Modify `web/tests/app.js` (new block near `responder`); Create `scripts/tests/test_memoria.cjs` (style of `test_theory_links.cjs`: extract functions by regex, run in `vm`)

**Interfaces:**
- Produces (top-level `function` declarations in app.js):
  - `formatoDe(q) -> 'opciones'|'tarjeta'|'hueco'` (missing → `'opciones'`)
  - `normalizarHueco(s: string) -> string` (lowercase, NFD strip diacritics, collapse spaces, trim, strip trailing `.,;:`; keep digits, `/`, internal `.`/`-`)
  - `partirHueco(enunciado) -> string[]` (text segments around `/_{4,}/`, length = huecos+1)
  - `comprobarHuecos(escritos: string[], options) -> boolean[]` (per hueco, vs `text` + `alternativas`)
  - `notaQuiz(questions) -> {nota: number|null, sabidas, medias, noSabidas}` (nota = existing formula over `formatoDe(q)==='opciones'` only; `null` when none)
  - `parsearEditor(formato, texto) -> {opciones} | {error}` (opciones: current `*` rules; tarjeta: whole text, non-empty; hueco: one line per hueco, `|` alternatives, count must equal markers in the enunciado passed as 3rd arg)

- [ ] **Step 1: Tests** with the values of Review Focus #2, #3, #5: `normalizarHueco(' RD 311/2022. ') === 'rd 311/2022'`; `comprobarHuecos(['rd 311/2022','dos'], [{text:'311/2022',alternativas:['RD 311/2022']},{text:'2',alternativas:[]}])` → `[true,false]`; `partirHueco('A ____ b ______ c')` → `['A ',' b ',' c']`; `notaQuiz` on 2 MC (1 correct, 1 wrong) + 2 tarjetas → nota from MC only, `sabidas`/`medias` counted; all-tarjeta → `nota === null`; `parsearEditor('hueco','311/2022|RD 311/2022', 'RD ____')` → one element with alternativas.
- [ ] **Step 2: Run** `node scripts/tests/test_memoria.cjs` → FAIL.
- [ ] **Step 3: Implement** the helpers.
- [ ] **Step 4: Run** `node scripts/tests/test_memoria.cjs && node --check web/tests/app.js` → PASS.
- [ ] **Step 5: Commit** `feat(app): utilidades de tarjetas y huecos`.

### Task 6: Frontend UI per format

**Files:** Modify `web/tests/app.js` (`startQuiz` ~1358, `iniciarQuizDesdeReanudacion` ~1285, `renderPregunta` ~1417, `responder` ~1495, keyboard ~1678, `finalizarQuiz` ~1539, `renderQuizSummary` ~1574, editor ~1057/1147), `web/tests/index.html` (quiz card 302–326, editor modal 680), app CSS file used by the quiz card, `web/service-worker.js:27` (`aprentix-v20` → `aprentix-v21`); Create `scripts/tests/e2e_memoria.cjs`

**Interfaces:**
- Consumes: Task 5 helpers; Task 3 payload (`formato`, `alternativas`); Task 4 RPC param `p_parcial`.
- Produces: `responder` records via `rpc("registrar_respuesta", {p_intento_id, p_pregunta_id, p_texto, p_correcta, p_adelantada, p_parcial})`; `q._resultado` ∈ `correct|wrong|blank|medias`.

- [ ] **Step 1: E2E test** (Playwright, serve `web/` with a static server, `page.route('**/rpc/**')` mocks returning a quiz with 1 MC + 1 tarjeta + 1 hueco and capturing `registrar_respuesta` bodies). Run once at desktop size and once with `devices['iPhone 13']`. Assert: tarjeta shows «Mostrar respuesta», then the three rating buttons; «A medias» posts `p_parcial:true, p_correcta:false`; no timer visible for tarjeta/hueco; hueco typing `rd 311/2022` + Enter posts `p_correcta:true` and `p_texto:'rd 311/2022'`; wrong hueco shows «La tenía bien» and clicking it posts `p_correcta:true`; «Destapar» fills answers and shows ratings, posting `p_texto:'Destapada'`; typing `2` inside the hueco input does not select an option/rating; summary shows «Sabidas · A medias · No sabidas» and the nota from the MC question only; resuming (mocked `reanudar_intento`) renders the tarjeta as a tarjeta. Save one screenshot per device (scale 1) for self-check.
- [ ] **Step 2: Run** `node scripts/tests/e2e_memoria.cjs` → FAIL.
- [ ] **Step 3: Implement** per §6 of the spec; inputs with `autocapitalize="off" autocorrect="off" spellcheck="false"`; full-width buttons on mobile.
- [ ] **Step 4: Run** all: `node --check web/tests/app.js && node scripts/tests/test_theory_links.cjs && node tests/test_test_search.cjs && node scripts/tests/test_memoria.cjs && node scripts/tests/e2e_memoria.cjs && python -m unittest discover -s scripts/tests` → PASS. Look at the screenshots.
- [ ] **Step 5:** Add the new test commands to `scripts/README.md:49-52`.
- [ ] **Step 6: Commit** `feat(app): pantalla de tarjetas y huecos`.

### Task 7: Deploy + trial test (handoff)

**Files:** Create `/home/ccobos/Documentos/Opo/Ayuntamiento Madrid/Tecnico Medio TIC 2026/Segundo Examen/memoria/prueba_T16.json` (6 preguntas: 3 tarjetas, 3 huecos, from the T16 text)

- [ ] **Step 1:** `git push origin main` (retry ×4 with backoff on network errors).
- [ ] **Step 2: Handoff to Carlos:** `pg_dump` backup; run `db/migraciones/2026-12-23_formatos_tarjeta_hueco.sql` in pgAdmin; confirm `NOTIFY` ran; redeploy the `app` stack in Dokploy. Give him the rollback file path in case of trouble.
- [ ] **Step 3:** Verify via API: `rpc/obtener_preguntas_test` of any existing Madrid test returns `formato:'opciones'`.
- [ ] **Step 4:** Upload the trial test `Memoria · PRUEBA · T16` to the Madrid oposición (id from `rpc` listing; client `Estado/Informática/.trabajo/subida/api.py`) with `subir_test_a_oposicion`. Ask Carlos to try it on phone and computer and report.

### Task 8: Content pipeline + group 1 (checkpoint)

**Files (all under `/home/ccobos/Documentos/Opo/Ayuntamiento Madrid/Tecnico Medio TIC 2026/Segundo Examen/memoria/`):** Create `extraer.py`, `fuente/T15.txt`…`T69.txt` + `fuente/bloques.json` + `fuente/piezas.txt` + `fuente/cruces.txt`, `tarjetas/T15.json`…, `validar_memoria.py`, `test_validar_memoria.py`, `subir_memoria.py`, `README.md`

**Interfaces:**
- Per-tema JSON: `{"tema": 16, "grupo": 1, "titulo": "ENS, ENI y documento electrónico", "preguntas": [{"formato": "tarjeta"|"hueco", "pregunta": str, "opciones": [...], "explicacion": str|null, "origen": "esquema"|"comprueba"|"bloque:<título>"|"texto"}]}`.
- `validar_memoria.py [archivos…]` exit 0/1: format rules of §4.3; each hueco answer (`texto`) appears in `fuente/T<n>.txt` (normalised with the same rules as `normalizarHueco`); tarjetas per tema 6–8, huecos 5–8; tarjeta answer ≤ 400 chars; no duplicate `pregunta`.
- `subir_memoria.py <T15|grupo1|todo|extras>`: ensures tags exist (`crear_etiqueta`), uploads each tema as `Memoria · T<n> · <titulo>` via `sincronizar_test_en_oposicion` (idempotent, keeps ids), tags `madrid memoria`, `madrid memoria grupo <g>`.

- [ ] **Step 1:** `extraer.py` splits the Word text (`^\d{2}\.- ` tema headers, `BLOQUE REUTILIZABLE` cards, `Esquema:`, `COMPRUEBA`) into `fuente/`; verify 55 tema files and 27 bloques.
- [ ] **Step 2: Tests** `test_validar_memoria.py`: hueco answer not in source → error; marker/answer count mismatch → error; 9 tarjetas → error; valid sample → OK. Run → FAIL; implement; run → PASS.
- [ ] **Step 3:** Write group 1 JSONs (T15, T16, T17, T30, T33) per §7 of the spec; `validar_memoria.py tarjetas/T1[5-7].json tarjetas/T30.json tarjetas/T33.json` → exit 0.
- [ ] **Step 4:** `subir_memoria.py grupo1`; verify via `obtener_test_por_titulo`.
- [ ] **Step 5: Checkpoint with Carlos** — he studies group 1 and gives corrections (card type, length, number). Apply them to the generation rules in `README.md` and to group 1.

### Task 9: Groups 2–9 + extra tests + cleanup

- [ ] **Step 1:** Write remaining 50 tema JSONs following the corrected rules; `validar_memoria.py tarjetas/*.json` → exit 0.
- [ ] **Step 2:** Extra tests from `fuente/`: `Memoria · Piezas generales`, `Memoria · Bloques reutilizables`, `Memoria · Cruces de epígrafes`; validate.
- [ ] **Step 3:** `subir_memoria.py todo && subir_memoria.py extras`; verify 58 Memoria tests exist with the expected question counts.
- [ ] **Step 4:** Delete `Memoria · PRUEBA · T16` (test + its questions).
- [ ] **Step 5:** Update the memory note on Aprentix uploads with the Memoria pipeline path.
