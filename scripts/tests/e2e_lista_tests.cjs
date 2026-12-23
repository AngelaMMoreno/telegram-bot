// La lista de tests no espera a las etiquetas: con listar_etiquetas lento, los tests salen
// enseguida y los chips de etiquetas llegan después. La API se simula con page.route.
// Uso: node scripts/tests/e2e_lista_tests.cjs
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const { chromium } = require('playwright');

const WEB = path.resolve(__dirname, '../../web');
const TIPOS = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css',
                '.svg': 'image/svg+xml', '.json': 'application/json', '.png': 'image/png' };
const LENTO = 1500;
const OPO = 'opo-1';

function servidor() {
  return http.createServer((req, res) => {
    let p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (p.endsWith('/')) p += 'index.html';
    p = p.replace(/^\/tests\/shared\//, '/shared/');
    const f = path.join(WEB, p);
    if (!f.startsWith(WEB) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) {
      res.writeHead(404); return res.end();
    }
    res.writeHead(200, { 'Content-Type': TIPOS[path.extname(f)] || 'application/octet-stream' });
    fs.createReadStream(f).pipe(res);
  });
}

const test = (id, title, etiquetas) => ({ id, title, etiquetas, num_preguntas: 4, num_intentos: 0,
  tiene_pendiente: false, favorito: false, created_at: '2026-12-23T10:00:00Z' });
const ETIQUETAS = [{ nombre: 'supuestos desarrollo' }, { nombre: 'madrid memoria' }];

async function abrir(browser) {
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 } });
  const page = await ctx.newPage();
  const errores = [];
  const llamadas = [];
  page.on('pageerror', e => { if (/\/tests\/app\.js/.test(e.stack || '')) errores.push(e.message); });
  await page.addInitScript(() => {
    localStorage.setItem('jwt', 'jwt-de-prueba');
    localStorage.setItem('user', JSON.stringify({ id: 'u1', username: 'carlos', puede_gestionar: false }));
  });
  await page.route('**/tests/api/**', async route => {
    const url = route.request().url();
    const fn = (url.match(/\/rpc\/([a-z_0-9]+)/) || [])[1];
    const args = JSON.parse(route.request().postData() || '{}');
    llamadas.push({ fn, args, t: Date.now() });
    let body = fn ? {} : [];
    if (fn === 'listar_etiquetas') {
      await new Promise(r => setTimeout(r, LENTO));
      body = ETIQUETAS;
    }
    if (fn === 'listar_tests') {
      const todos = [test('t1', 'Supuestos · N1 · SQL', ['supuestos desarrollo']),
                     test('t2', 'Memoria · Ciberseguridad', ['madrid memoria'])];
      const tests = args.p_etiqueta ? todos.filter(t => t.etiquetas.includes(args.p_etiqueta)) : todos;
      body = { tests, page: 1, page_size: 12, total: tests.length, total_pages: 1 };
    }
    if (fn === 'mis_oposiciones') body = [{ id: OPO, nombre: 'Madrid' }];
    await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(body) });
  });
  await page.route('**/tests/app.js', async route => {
    const src = fs.readFileSync(path.join(WEB, 'tests/app.js'), 'utf8').replace(/\}\)\(\);\s*$/,
      'window.__t = { loadTests, get state() { return state; } };\n})();\n');
    await route.fulfill({ status: 200, contentType: 'text/javascript', body: src });
  });
  await page.goto(`${BASE}/tests/`);
  await page.waitForFunction(() => window.__t && typeof __t.loadTests === 'function');
  return { ctx, page, errores, llamadas };
}

async function escenario(browser) {
  // 1) Los tests salen antes de que respondan las etiquetas; los chips llegan después.
  let { ctx, page, errores, llamadas } = await abrir(browser);
  await page.evaluate(async o => {
    await new Promise(r => setTimeout(r, 2 * 1500));      // que acabe la carga inicial
    __t.state.currentOposicion = o;
    __t.state.etiquetasCache = [];
    __t.state.filtroEtiquetaTests = null;
  }, OPO);
  llamadas.length = 0;
  const t0 = Date.now();
  const carga = page.evaluate(() => __t.loadTests());
  carga.catch(() => {});                                // si falla una aserción, que se vea esa
  await page.waitForSelector('#tests-list .test-row', { state: 'attached', timeout: LENTO - 300 });
  const ms = Date.now() - t0;
  assert.ok(ms < LENTO - 300, `los tests tardan ${ms} ms: esperan a listar_etiquetas`);
  assert.equal(await page.locator('#tests-list .test-row').count(), 2);
  await carga;
  await page.waitForSelector('#tests-tag-chips .chip:has-text("supuestos desarrollo")', { state: 'attached', timeout: LENTO + 1000 });
  const etq = llamadas.filter(l => l.fn === 'listar_etiquetas');
  assert.ok(etq.some(l => l.args.p_oposicion_id === OPO), 'pide las etiquetas de la oposición');
  assert.deepEqual(errores, []);
  await ctx.close();

  // 2) Filtro de etiqueta que no existe en la oposición nueva: se quita y la lista se recarga sin él.
  ({ ctx, page, errores, llamadas } = await abrir(browser));
  await page.evaluate(async o => {
    await new Promise(r => setTimeout(r, 2 * 1500));
    __t.state.currentOposicion = o;
    __t.state.filtroEtiquetaTests = 'etiqueta de otra oposición';
  }, OPO);
  llamadas.length = 0;
  await page.evaluate(() => __t.loadTests());
  await page.waitForFunction(() => __t.state.filtroEtiquetaTests === null, null, { timeout: LENTO + 1000 });
  await page.waitForFunction(() => document.querySelectorAll('#tests-list .test-row').length === 2, null,
                             { timeout: 2 * LENTO + 1000 });
  const ultima = llamadas.filter(l => l.fn === 'listar_tests').pop();
  assert.equal(ultima.args.p_etiqueta, null, 'la última lista se pide sin el filtro inválido');
  assert.deepEqual(errores, []);
  await ctx.close();
}

let BASE;
(async () => {
  const srv = servidor().listen(0);
  BASE = `http://127.0.0.1:${srv.address().port}`;
  const browser = await chromium.launch();
  try {
    await escenario(browser);
    console.log('Lista de tests sin esperar a las etiquetas: OK');
  } finally {
    await browser.close();
    srv.close();
  }
})().catch(e => { console.error(e); process.exit(1); });
