// El service worker no debe servir un app.js viejo: el código (js, css) va
// "red primero" y revalidando la caché HTTP; la caché solo se usa sin red.
const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');

function cargarSW({ red }) {
  const handlers = {};
  const llamadas = [];
  const almacen = new Map([['https://aprentix.es/tests/app.js', 'VIEJO']]);
  const cache = {
    match: async req => almacen.has(req.url) ? { body: almacen.get(req.url), clone() { return this; } } : undefined,
    put: async (req, res) => { almacen.set(req.url, res.body); },
  };
  const ctx = {
    self: { addEventListener: (t, f) => { handlers[t] = f; }, location: { href: 'https://aprentix.es/service-worker.js', origin: 'https://aprentix.es' },
            skipWaiting() {}, clients: { claim() {} }, registration: {} },
    caches: { open: async () => cache, keys: async () => [], match: async () => undefined, delete: async () => true },
    fetch: async (req, opts) => { llamadas.push(opts || {}); if (!red) throw new Error('offline');
                                  return { status: 200, body: 'NUEVO', clone() { return this; } }; },
    Response: { error: () => ({ body: 'ERROR' }) },
    URL, console,
  };
  vm.createContext(ctx);
  vm.runInContext(fs.readFileSync('web/service-worker.js', 'utf8'), ctx);
  const pedir = async url => {
    let p;
    handlers.fetch({ request: { url, method: 'GET', mode: 'no-cors' }, respondWith: x => { p = x; } });
    return (await p).body;
  };
  return { pedir, llamadas };
}

(async () => {
  let sw = cargarSW({ red: true });
  assert.equal(await sw.pedir('https://aprentix.es/tests/app.js'), 'NUEVO', 'con red, app.js nuevo aunque haya uno cacheado');
  assert.equal(sw.llamadas[0].cache, 'no-cache', 'revalida la caché HTTP del navegador');
  sw = cargarSW({ red: false });
  assert.equal(await sw.pedir('https://aprentix.es/tests/app.js'), 'VIEJO', 'sin red, la copia cacheada');
  console.log('Service worker: el código siempre llega fresco: OK');
})().catch(e => { console.error(e); process.exit(1); });
