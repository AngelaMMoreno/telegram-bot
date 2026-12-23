// Prueba de extremo a extremo de la pantalla de tarjetas y huecos en el
// navegador (escritorio y móvil). La API se simula con page.route.
// Uso: node scripts/tests/e2e_memoria.cjs [carpeta_capturas]
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { chromium, devices } = require('playwright');

const WEB = path.resolve(__dirname, '../../web');
const CAPTURAS = process.argv[2] || null;
const TIPOS = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css',
                '.svg': 'image/svg+xml', '.json': 'application/json', '.png': 'image/png' };

function servidor() {
  return http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (p.endsWith('/')) p += 'index.html';
    p = p.replace(/^\/tests\/shared\//, '/shared/');   // como en el despliegue
    const f = path.join(WEB, p);
    if (!f.startsWith(WEB) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) {
      res.writeHead(404); return res.end();
    }
    res.writeHead(200, { 'Content-Type': TIPOS[path.extname(f)] || 'application/octet-stream' });
    fs.createReadStream(f).pipe(res);
  });
}

const MC = { id: 'q-mc', text: '¿Cuántas dimensiones tiene el ENI?', formato: 'opciones',
  options: [{ text: 'Tres', isCorrect: true }, { text: 'Cinco', isCorrect: false }] };
const TARJETA = { id: 'q-tj', text: 'T16 · Di las 5 dimensiones de la seguridad del ENS', formato: 'tarjeta',
  options: [{ text: 'Confidencialidad, integridad, disponibilidad,\nautenticidad y trazabilidad', isCorrect: true, alternativas: [] }],
  explicacion: 'Categorías: básica, media y alta.' };
const HUECO = { id: 'q-hu', text: 'El ENS lo regula el RD ____ y la auditoría es cada ____ años.', formato: 'hueco',
  options: [{ text: '311/2022', isCorrect: true, alternativas: ['RD 311/2022'] },
            { text: '2', isCorrect: true, alternativas: ['dos'] }] };

// Filas de /preguntas tal como las devuelve PostgREST (select=* trae formato).
const FILAS = {
  'q-ej': { id: 'q-ej', enunciado: '[[ejercicio]]\n# Nivel 1 · E-R de licencias\n\nDibuja el E-R.', formato: 'tarjeta',
            explicacion: null, etiquetas: [], opciones: [{ texto: '## Solución\n\n```sql\nSELECT 1;\n```', correcta: true }] },
  'q-tj': { id: 'q-tj', enunciado: TARJETA.text, formato: 'tarjeta', explicacion: null, etiquetas: [],
            opciones: [{ texto: 'básica\nmedia\nalta', correcta: true }] },
  'q-hu': { id: 'q-hu', enunciado: HUECO.text, formato: 'hueco', explicacion: null, etiquetas: [],
            opciones: [{ texto: '311/2022', alternativas: ['RD 311/2022'], correcta: true },
                       { texto: '2', alternativas: ['dos'], correcta: true }] },
};

async function abrir(browser, opciones, gestor = false) {
  const ctx = await browser.newContext(opciones);
  const page = await ctx.newPage();
  const registradas = [];
  const errores = [];
  // Solo errores de la app de tests (teoria/app.js tiene su propio keydown).
  page.on('pageerror', e => { if (/\/tests\/app\.js/.test(e.stack || '')) errores.push(e.message); });
  await page.addInitScript(() => {
    localStorage.setItem('jwt', 'jwt-de-prueba');
    localStorage.setItem('user', JSON.stringify({ id: 'u1', username: 'carlos', puede_gestionar: false }));
  });
  if (gestor) await page.addInitScript(() => localStorage.setItem('user',
    JSON.stringify({ id: 'u1', username: 'carlos', puede_gestionar: true, roles: ['admin'], permisos: ['pregunta.editar'] })));
  const parches = [];
  await page.route('**/tests/api/**', async route => {
    const url = route.request().url();
    const fn = (url.match(/\/rpc\/([a-z_0-9]+)/) || [])[1];
    let body = {};
    if (fn === 'registrar_respuesta') registradas.push(JSON.parse(route.request().postData()));
    if (fn === 'iniciar_intento') body = { attempt_id: 'att-1' };
    if (fn === 'mis_favoritas_ids') body = { question_ids: [] };
    if (fn === 'finalizar_intento') body = { xp: 0 };
    if (fn === 'listar_etiquetas') body = [];
    if (!fn) body = [];
    const m = url.match(/\/preguntas\?id=eq\.([\w-]+)/);
    if (m && route.request().method() === 'PATCH') parches.push(JSON.parse(route.request().postData()));
    if (m && route.request().method() === 'GET') {
      const fila = { ...FILAS[m[1]] };
      const sel = decodeURIComponent((url.match(/select=([^&]*)/) || [])[1] || '*');
      if (sel !== '*') for (const k of Object.keys(fila)) if (!sel.split(',').includes(k)) delete fila[k];
      body = [fila];
    }
    await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(body) });
  });
  // app.js es un IIFE: para la prueba se exponen sus funciones al final.
  await page.route('**/tests/app.js', async route => {
    const src = fs.readFileSync(path.join(WEB, 'tests/app.js'), 'utf8').replace(/\}\)\(\);\s*$/,
      'window.__t = { startQuiz, iniciarQuizDesdeReanudacion, get state() { return state; } };\n})();\n');
    await route.fulfill({ status: 200, contentType: 'text/javascript', body: src });
  });
  await page.goto(`${BASE}/tests/`);
  await page.waitForFunction(() => window.__t && typeof __t.startQuiz === 'function');
  return { ctx, page, registradas, errores, parches };
}

const formatoActual = page => page.evaluate(() => __t.state.quiz.questions[__t.state.qi].formato || 'opciones');
const siguiente = page => page.click('#btn-next');

async function escenario(browser, opciones, nombre) {
  // 1) Sesión mixta: opciones + tarjeta (A medias) + hueco escrito bien.
  let { ctx, page, registradas, errores } = await abrir(browser, opciones);
  await page.evaluate(q => __t.startQuiz('Memoria · T16', 't16', q), [MC, TARJETA, HUECO]);
  for (let i = 0; i < 3; i++) {
    const f = await formatoActual(page);
    if (f === 'opciones') {
      assert.equal(await page.isVisible('#quiz-timer'), true, `${nombre}: temporizador en opciones`);
      await page.click('.option-btn:has-text("Tres")');
    } else if (f === 'tarjeta') {
      assert.equal(await page.isVisible('#quiz-timer'), false, `${nombre}: sin temporizador en tarjeta`);
      assert.equal(await page.isVisible('.rate-btn'), false, `${nombre}: puntuación oculta antes de destapar`);
      await page.click('button:has-text("Mostrar respuesta")');
      assert.match(await page.textContent('#memoria-respuesta'), /trazabilidad/);
      for (const t of ['No la sabía', 'A medias', 'La sabía']) {
        assert.ok(await page.isVisible(`.rate-btn:text-is("${t}")`), `${nombre}: botón ${t}`);
      }
      if (CAPTURAS) await page.screenshot({ path: path.join(CAPTURAS, `${nombre}-tarjeta.png`) });
      await page.click('.rate-btn:has-text("A medias")');
    } else {
      assert.equal(await page.isVisible('#quiz-timer'), false, `${nombre}: sin temporizador en hueco`);
      const inputs = page.locator('.hueco-input');
      assert.equal(await inputs.count(), 2);
      await inputs.nth(0).fill('rd 311/2022');
      await inputs.nth(1).click();
      await page.keyboard.type('2');               // un dígito no es un atajo
      assert.equal(await inputs.nth(1).inputValue(), '2');
      assert.equal(registradas.filter(r => r.p_pregunta_id === 'q-hu').length, 0);
      if (CAPTURAS) await page.screenshot({ path: path.join(CAPTURAS, `${nombre}-hueco.png`) });
      await page.keyboard.press('Enter');           // Enter = Comprobar
    }
    await siguiente(page);
  }
  await page.waitForSelector('#quiz-summary-stats .summary-hero');
  const resumen = await page.textContent('#quiz-summary-stats');
  assert.match(resumen, /Sabidas/); assert.match(resumen, /A medias/); assert.match(resumen, /No sabidas/);
  assert.match(resumen, /10\.00/, `${nombre}: la nota sale solo de la pregunta de opciones`);
  if (CAPTURAS) await page.screenshot({ path: path.join(CAPTURAS, `${nombre}-resumen.png`), fullPage: true });
  const por = id => registradas.find(r => r.p_pregunta_id === id);
  assert.deepEqual([por('q-mc').p_correcta, por('q-mc').p_parcial ?? false], [true, false]);
  assert.deepEqual([por('q-tj').p_correcta, por('q-tj').p_parcial, por('q-tj').p_texto], [false, true, 'A medias']);
  assert.deepEqual([por('q-hu').p_correcta, por('q-hu').p_parcial, por('q-hu').p_texto], [true, false, 'rd 311/2022 | 2']);
  assert.deepEqual(errores, []);
  await ctx.close();

  // 2) Hueco mal escrito → «La tenía bien» cuenta como acierto.
  ({ ctx, page, registradas, errores } = await abrir(browser, opciones));
  await page.evaluate(q => __t.startQuiz('Memoria', 't16', q), [HUECO]);
  await page.locator('.hueco-input').nth(0).fill('Real Decreto 311/2022');
  await page.locator('.hueco-input').nth(1).fill('2');
  await page.click('button:has-text("Comprobar")');
  assert.match(await page.textContent('#quiz-question'), /311\/2022/);
  await page.click('button:has-text("La tenía bien")');
  assert.deepEqual([registradas[0].p_correcta, registradas[0].p_parcial], [true, false]);
  await ctx.close();

  // 3) Hueco mal escrito → «Seguir» es fallo.
  ({ ctx, page, registradas, errores } = await abrir(browser, opciones));
  await page.evaluate(q => __t.startQuiz('Memoria', 't16', q), [HUECO]);
  await page.locator('.hueco-input').nth(0).fill('3/2010');
  await page.click('button:has-text("Comprobar")');
  await page.click('button:has-text("Seguir")');
  assert.deepEqual([registradas[0].p_correcta, registradas[0].p_parcial], [false, false]);
  await ctx.close();

  // 4) Hueco destapado → se rellenan las respuestas y uno se puntúa.
  ({ ctx, page, registradas, errores } = await abrir(browser, opciones));
  await page.evaluate(q => __t.startQuiz('Memoria', 't16', q), [HUECO]);
  await page.click('button:has-text("Destapar")');
  assert.equal(await page.locator('.hueco-input').nth(0).inputValue(), '311/2022');
  await page.click('.rate-btn:text-is("La sabía")');
  assert.deepEqual([registradas[0].p_correcta, registradas[0].p_texto], [true, 'Destapada']);
  await ctx.close();

  // 5) Reanudación: una tarjeta se sigue viendo como tarjeta.
  ({ ctx, page, registradas, errores } = await abrir(browser, opciones));
  await page.evaluate(q => __t.iniciarQuizDesdeReanudacion({
    attempt_id: 'att-2', nombre: 'Memoria', quiz_id: 't16', attempt_type: 'quiz',
    correct: 1, wrong: 0, memoria_previas: 1, total_efectivo: 3, questions: q }), [TARJETA]);
  assert.ok(await page.isVisible('button:has-text("Mostrar respuesta")'), `${nombre}: reanudar tarjeta`);
  assert.equal(await page.locator('.option-btn').count(), 0);
  await page.keyboard.press(' ');                 // Espacio destapa
  await page.keyboard.press('3');                 // 3 = La sabía
  assert.deepEqual([registradas[0].p_correcta, registradas[0].p_parcial], [true, false]);
  assert.deepEqual(errores, []);
  await ctx.close();

  // 6) Hueco solo con teclado: Enter comprueba y Enter pasa a la siguiente;
  //    si falla, el foco va a «La tenía bien» y Enter la elige.
  ({ ctx, page, registradas, errores } = await abrir(browser, opciones));
  await page.evaluate(q => __t.startQuiz('Memoria', 't16', q), [HUECO, { ...HUECO, id: 'q-hu2' }]);
  await page.locator('.hueco-input').nth(0).click();
  await page.keyboard.type('311/2022');
  await page.keyboard.press('Tab');
  await page.keyboard.type('2');
  await page.keyboard.press('Enter');
  assert.equal(registradas.length, 1);
  await page.keyboard.press('Enter');
  assert.equal(await page.evaluate(() => __t.state.qi), 1, `${nombre}: Enter pasa a la siguiente`);
  await page.locator('.hueco-input').nth(0).click();
  await page.keyboard.type('3/2010');
  await page.keyboard.press('Enter');
  assert.equal(await page.evaluate(() => document.activeElement.textContent.trim()), 'La tenía bien');
  await page.keyboard.press('Enter');
  assert.equal(registradas[1].p_correcta, true);
  assert.notEqual(registradas[1].p_pregunta_id, registradas[0].p_pregunta_id);   // el orden se baraja
  await page.keyboard.press('Enter');
  await page.waitForSelector('#quiz-summary-stats .summary-hero');
  assert.deepEqual(errores, []);
  await ctx.close();

  // 7) Editar una tarjeta y un hueco desde el propio test conserva su formato.
  ({ ctx, page, registradas, errores, parches } = await abrir(browser, opciones, true));
  await page.evaluate(q => __t.startQuiz('Memoria', 't16', q), [TARJETA]);
  await page.click('button:has-text("Mostrar respuesta")');
  await page.click('.rate-btn:text-is("La sabía")');
  await page.evaluate(() => document.querySelector('#btn-edit-q').click());
  await page.waitForFunction(() => document.querySelector('#pq-opciones').value.length > 0);
  assert.match(await page.textContent('#pq-opciones-label'), /^Respuesta/, `${nombre}: editor en modo tarjeta`);
  assert.equal(await page.inputValue('#pq-opciones'), 'básica\nmedia\nalta');
  await page.evaluate(() => document.querySelector('#form-pregunta').requestSubmit());
  for (let i = 0; i < 20 && !parches.length; i++) await page.waitForTimeout(100);
  assert.deepEqual(parches[0].opciones, [{ texto: 'básica\nmedia\nalta', correcta: true }]);
  await ctx.close();

  ({ ctx, page, registradas, errores, parches } = await abrir(browser, opciones, true));
  await page.evaluate(q => __t.startQuiz('Memoria', 't16', q), [HUECO]);
  await page.click('button:has-text("Destapar")');
  await page.click('.rate-btn:text-is("La sabía")');
  await page.evaluate(() => document.querySelector('#btn-edit-q').click());
  await page.waitForFunction(() => document.querySelector('#pq-opciones').value.length > 0);
  assert.equal(await page.inputValue('#pq-opciones'), '311/2022 | RD 311/2022\n2 | dos');
  await page.evaluate(() => document.querySelector('#form-pregunta').requestSubmit());
  for (let i = 0; i < 20 && !parches.length; i++) await page.waitForTimeout(100);
  assert.deepEqual(parches[0].opciones, [
    { texto: '311/2022', alternativas: ['RD 311/2022'], correcta: true },
    { texto: '2', alternativas: ['dos'], correcta: true }]);
  for (let i = 0; i < 20 && await page.locator('#modal-pregunta:not(.hidden)').count(); i++) await page.waitForTimeout(100);
  await page.waitForTimeout(300);
  assert.equal(await page.locator('#quiz-question .hueco-input').count(), 2, `${nombre}: el hueco sigue con sus cajas`);
  assert.deepEqual(errores, []);
  await ctx.close();
}

// 8) Ejercicio de supuesto: Markdown, diagrama ampliable, código resaltado.
const SVG = 'data:image/svg+xml;base64,' + Buffer.from(
  '<svg xmlns="http://www.w3.org/2000/svg" width="300" height="120"><rect x="10" y="10" width="120" height="60" fill="none" stroke="black"/><text x="20" y="45">SOLICITUD</text></svg>').toString('base64');
const EJERCICIO = { id: 'q-ej', formato: 'tarjeta',
  text: '[[ejercicio]]\n# Nivel 1 · E-R de licencias\n\n<details><summary>Ver escenario</summary>\n\nUn ciudadano presenta **solicitudes**.\n</details>\n\nDibuja el E-R.',
  options: [{ text: '## Solución\n\n![Diagrama E-R](' + SVG + ')\n\n![Roto](/no/existe.svg)\n\n```sql\nCREATE TABLE solicitud (id INT PRIMARY KEY);\n```\n\n<img src=x onerror="window.__xss=1">\n\n![a <img src=x onerror=window.__xss2=1>](/no/otro.svg)\n\n<form action="https://evil.example"><input name=p><button>Entrar</button></form>\n\n<img alt="ext1" src="//evil.example/x.png"><img alt="ext2" src="/\\\\evil.example/x.png"><video poster="https://evil.example/p.png"></video>\n\n<div class="modal" data-view="tests">caja</div>',
              isCorrect: true, alternativas: [] }],
  explicacion: 'Errores típicos: olvidar la cardinalidad mínima.' };

async function escenarioEjercicio(browser, opciones, nombre) {
  let { ctx, page, registradas, errores, parches } = await abrir(browser, opciones);
  await page.evaluate(q => __t.startQuiz('Supuestos', 'sup', q), [EJERCICIO]);
  assert.equal(await page.textContent('#quiz-question h1'), 'Nivel 1 · E-R de licencias');
  assert.doesNotMatch(await page.textContent('#quiz-question'), /\[\[ejercicio\]\]/);
  assert.ok(await page.isVisible('#quiz-question details summary'), `${nombre}: escenario plegable`);
  await page.click('button:has-text("Ver solución")');
  assert.equal(await page.locator('#memoria-respuesta.md-rico img').count(), 6);
  assert.ok(await page.locator('#memoria-respuesta pre code.hljs').count() >= 1, `${nombre}: código resaltado`);
  assert.equal(await page.evaluate(() => [...document.querySelectorAll('#memoria-respuesta img')].some(i => i.hasAttribute('onerror'))), false);
  assert.equal(await page.evaluate(() => window.__xss), undefined);
  await page.waitForTimeout(300);
  assert.equal(await page.evaluate(() => window.__xss2), undefined, `${nombre}: alt con «<img » no inyecta`);
  assert.equal(await page.locator('#memoria-respuesta form, #memoria-respuesta input, #memoria-respuesta button').count(), 0,
               `${nombre}: sin formularios en el Markdown`);
  assert.ok(await page.evaluate(() => [...document.querySelectorAll('#memoria-respuesta img')].every(i => i.getAttribute('loading') === 'lazy')));
  assert.equal(await page.evaluate(() => [...document.querySelectorAll('#memoria-respuesta img[alt^="ext"]')].filter(i => i.hasAttribute('src')).length), 0,
               `${nombre}: imágenes externas sin src`);
  assert.equal(await page.locator('#memoria-respuesta video').count(), 0);
  assert.equal(await page.locator('#memoria-respuesta .modal, #memoria-respuesta [data-view]').count(), 0, `${nombre}: sin class ni data-*`);
  assert.ok(await page.locator('#memoria-respuesta pre code.hljs').count() >= 1, `${nombre}: el resaltado sigue funcionando`);
  for (const t of ['No me salió', 'A medias', 'Me salió']) assert.ok(await page.isVisible(`.rate-btn:text-is("${t}")`), t);
  if (CAPTURAS) await page.screenshot({ path: path.join(CAPTURAS, `${nombre}-ejercicio.png`), fullPage: true });
  await page.click('#memoria-respuesta img[alt="Diagrama E-R"]');
  assert.ok(await page.isVisible('#visor'), `${nombre}: visor abierto`);
  assert.equal(await page.getAttribute('#visor-img', 'src'), SVG);
  assert.equal(await page.getAttribute('#visor a.visor-abrir', 'href'), SVG);
  if (CAPTURAS) await page.screenshot({ path: path.join(CAPTURAS, `${nombre}-visor.png`) });
  await page.click('#visor-img');                 // toque: tamaño real
  assert.ok(await page.locator('#visor.real').count() === 1);
  await page.keyboard.press('Escape');
  assert.equal(await page.isVisible('#visor'), false, `${nombre}: Esc cierra`);
  await page.click('#memoria-respuesta img[alt="Diagrama E-R"]');
  await page.click('#visor .visor-cerrar');
  assert.equal(await page.isVisible('#visor'), false, `${nombre}: ✕ cierra`);
  // Con el visor abierto, las teclas no pasan a la pregunta siguiente.
  await page.click('.rate-btn:text-is("Me salió")');
  assert.deepEqual([registradas[0].p_correcta, registradas[0].p_texto], [true, 'Destapada']);
  await page.click('#memoria-respuesta img[alt="Diagrama E-R"]');
  await page.keyboard.press('Enter');
  await page.keyboard.press(' ');
  assert.ok(await page.isVisible('#visor') && await page.isVisible('#memoria-respuesta'), `${nombre}: el visor retiene las teclas`);
  // Zoom con la rueda (sin Ctrl) y se reinicia al cambiar de modo.
  const ancho0 = await page.evaluate(() => document.querySelector('#visor-img').getBoundingClientRect().width);
  await page.dispatchEvent('#visor-img', 'wheel', { deltaY: -100 });
  const ancho1 = await page.evaluate(() => document.querySelector('#visor-img').getBoundingClientRect().width);
  assert.ok(ancho1 > ancho0, `${nombre}: la rueda amplía (${ancho0} → ${ancho1})`);
  await page.click('#visor-img');
  assert.equal(await page.evaluate(() => document.querySelector('#visor').dataset.zoom), '1', `${nombre}: el zoom se reinicia`);
  await page.keyboard.press('Escape');
  // Una imagen sin src (quitada o rota) no abre el visor.
  await page.evaluate(() => document.querySelector('#memoria-respuesta img[alt="ext1"]').scrollIntoView());
  await page.click('#memoria-respuesta img[alt="ext1"]', { force: true });
  assert.equal(await page.isVisible('#visor'), false, `${nombre}: imagen sin src no abre el visor`);
  // Modo oscuro: el código se lee (fondo claro fijo).
  await page.evaluate(() => document.documentElement.setAttribute('data-theme', 'dark'));
  assert.equal(await page.evaluate(() => getComputedStyle(document.querySelector('#memoria-respuesta pre')).backgroundColor), 'rgb(246, 248, 250)');
  await page.evaluate(() => document.documentElement.removeAttribute('data-theme'));
  assert.deepEqual(errores, []);
  await ctx.close();
  ({ ctx, page, registradas, errores, parches } = await abrir(browser, opciones, true));
  await page.evaluate(q => __t.startQuiz('Supuestos', 'sup', q), [EJERCICIO]);
  await page.click('button:has-text("Ver solución")');
  await page.click('.rate-btn:text-is("Me salió")');
  await page.evaluate(() => document.querySelector('#btn-edit-q').click());
  await page.waitForFunction(() => document.querySelector('#pq-opciones').value.length > 0);
  await page.evaluate(() => document.querySelector('#form-pregunta').requestSubmit());
  for (let i = 0; i < 20 && !parches.length; i++) await page.waitForTimeout(100);
  await page.waitForTimeout(400);
  assert.equal(await page.locator('#quiz-question h1').count(), 1, `${nombre}: tras editar, el enunciado sigue con formato`);
  assert.ok(await page.locator('#memoria-respuesta pre code').count() >= 1, `${nombre}: tras editar, la solución sigue con código`);
  // Una pregunta de opciones después de un ejercicio no hereda el estilo.
  await page.evaluate(q => __t.startQuiz('Mixto', 'x', q), [MC]);
  assert.equal(await page.locator('#quiz-question.md-rico').count(), 0);
  // Una tarjeta normal sigue siendo texto plano.
  await page.evaluate(q => __t.startQuiz('Memoria', 't16', q), [TARJETA]);
  await page.click('button:has-text("Mostrar respuesta")');
  assert.equal(await page.locator('.md-rico').count(), 0, `${nombre}: tarjeta normal sin Markdown`);
  await ctx.close();
}

let BASE;
(async () => {
  const srv = servidor().listen(0);
  BASE = `http://127.0.0.1:${srv.address().port}`;
  const browser = await chromium.launch();
  try {
    await escenario(browser, { viewport: { width: 1280, height: 800 } }, 'escritorio');
    await escenario(browser, devices['iPhone 13'], 'movil');
    await escenarioEjercicio(browser, { viewport: { width: 1280, height: 800 } }, 'escritorio');
    await escenarioEjercicio(browser, devices['iPhone 13'], 'movil');
    console.log('Tarjetas y huecos en el navegador (escritorio y móvil): OK');
  } finally {
    await browser.close();
    srv.close();
  }
})().catch(e => { console.error(e); process.exit(1); });
