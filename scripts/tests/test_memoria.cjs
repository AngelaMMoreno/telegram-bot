// Utilidades de las preguntas de memoria (tarjetas y huecos) de web/tests/app.js.
const fs = require('node:fs');
const vm = require('node:vm');
const assert = require('node:assert/strict');
const source = fs.readFileSync('web/tests/app.js', 'utf8');
const extract = name => {
  const m = source.match(new RegExp(`function ${name}\\([^]*?\\n\\}`));
  assert.ok(m, `Debe existir ${name}`);
  return m[0];
};
const context = {};
vm.createContext(context);
for (const fn of ['formatoDe', 'esMemoria', 'normalizarHueco', 'partirHueco',
                  'comprobarHuecos', 'notaQuiz', 'parsearEditor', 'esEjercicio', 'tituloPregunta',
                  'enOrdenDeExamen', 'ordenarPreguntas']) {
  vm.runInContext(extract(fn), context);
}
const c = context;
const plano = v => JSON.parse(JSON.stringify(v));

// formatoDe: una pregunta sin formato es de opciones.
assert.equal(c.formatoDe({}), 'opciones');
assert.equal(c.formatoDe({ formato: 'tarjeta' }), 'tarjeta');
assert.equal(c.esMemoria({ formato: 'hueco' }), true);
assert.equal(c.esMemoria({ formato: 'opciones' }), false);

// normalizarHueco: sin tildes, mayúsculas, espacios ni puntuación final.
assert.equal(c.normalizarHueco(' RD 311/2022. '), 'rd 311/2022');
assert.equal(c.normalizarHueco('Autenticación'), 'autenticacion');
assert.equal(c.normalizarHueco('  trazabilidad ;'), 'trazabilidad');
assert.equal(c.normalizarHueco('Cl@ve  PIN'), 'cl@ve pin');
assert.equal(c.normalizarHueco('3.2.1'), '3.2.1');
assert.equal(c.normalizarHueco('Wi-Fi'), 'wi-fi');

// partirHueco: trozos alrededor de 4 o más guiones bajos.
assert.deepEqual(plano(c.partirHueco('A ____ b ______ c')), ['A ', ' b ', ' c']);
assert.deepEqual(plano(c.partirHueco('Sin huecos ___ aquí')), ['Sin huecos ___ aquí']);

// comprobarHuecos: texto o alternativas, por hueco.
const opts = [{ text: '311/2022', alternativas: ['RD 311/2022'] }, { text: '2', alternativas: [] }];
assert.deepEqual(plano(c.comprobarHuecos(['rd 311/2022', 'dos'], opts)), [true, false]);
assert.deepEqual(plano(c.comprobarHuecos([' 311/2022. ', '2'], opts)), [true, true]);
assert.deepEqual(plano(c.comprobarHuecos(['', '2'], opts)), [false, true]);
assert.deepEqual(plano(c.comprobarHuecos(['311/2022', '2'], [{ text: '311/2022' }, { text: '2' }])), [true, true]);

// notaQuiz: la nota solo cuenta las preguntas de opciones.
const mc = { formato: 'opciones' }, tj = { formato: 'tarjeta' }, hu = { formato: 'hueco' };
let r = c.notaQuiz({ questions: [mc, mc, tj, hu], correct: 1, wrong: 1, blank: 0,
                     sabidas: 1, medias: 1, noSabidas: 0 });
assert.equal(r.nota.toFixed(4), (((1 - 1 / 3) / 2) * 10).toFixed(4));
assert.equal(r.sabidas, 1); assert.equal(r.medias, 1); assert.equal(r.noSabidas, 0);
assert.equal(r.memoria, 2);
r = c.notaQuiz({ questions: [tj, hu], correct: 0, wrong: 0, blank: 0, sabidas: 2, medias: 0, noSabidas: 0 });
assert.equal(r.nota, null);
// Reanudación: totalEfectivo incluye respondidas previas (de opciones y de memoria).
r = c.notaQuiz({ questions: [mc, tj], totalEfectivo: 5, memoriaPrevias: 1,
                 correct: 3, wrong: 0, blank: 0, sabidas: 1, medias: 0, noSabidas: 0 });
assert.equal(r.nota, 10);
// Test clásico sin contadores de memoria: igual que antes.
r = c.notaQuiz({ questions: [mc, mc, mc], correct: 3, wrong: 0, blank: 0 });
assert.equal(r.nota, 10); assert.equal(r.memoria, 0);

// parsearEditor: valida según el formato (el PATCH no pasa por SQL).
assert.deepEqual(plano(c.parsearEditor('opciones', '*Sí\nNo')),
  { opciones: [{ texto: 'Sí', correcta: true }, { texto: 'No', correcta: false }] });
assert.ok(c.parsearEditor('opciones', '*Sí').error);
assert.ok(c.parsearEditor('opciones', 'Sí\nNo').error);
assert.deepEqual(plano(c.parsearEditor('tarjeta', '  línea 1\nlínea 2 ')),
  { opciones: [{ texto: 'línea 1\nlínea 2', correcta: true }] });
assert.ok(c.parsearEditor('tarjeta', '   ').error);
assert.deepEqual(plano(c.parsearEditor('hueco', '311/2022 | RD 311/2022', 'El RD ____')),
  { opciones: [{ texto: '311/2022', alternativas: ['RD 311/2022'], correcta: true }] });
assert.deepEqual(plano(c.parsearEditor('hueco', 'a\nb', '____ y ____')),
  { opciones: [{ texto: 'a', correcta: true }, { texto: 'b', correcta: true }] });
assert.ok(c.parsearEditor('hueco', 'a', '____ y ____').error);

// Ejercicios de supuesto: tarjetas marcadas con [[ejercicio]].
assert.equal(c.esEjercicio({ formato: 'tarjeta', text: '[[ejercicio]]\n# E-R' }), true);
assert.equal(c.esEjercicio({ formato: 'tarjeta', text: '¿Qué es SLAAC?' }), false);
assert.equal(c.esEjercicio({ formato: 'opciones', text: '[[ejercicio]]\n# E-R' }), false);
assert.equal(c.tituloPregunta({ text: '[[ejercicio]]\n# Nivel 1 · E-R licencias\nUn ciudadano…' }), 'Nivel 1 · E-R licencias');
assert.equal(c.tituloPregunta({ text: '[[ejercicio]]\n\nSin título\nmás' }), 'Sin título');
assert.equal(c.tituloPregunta({ text: '¿Qué es SLAAC?' }), '¿Qué es SLAAC?');

// Supuestos completos (N4): las preguntas van en el orden del examen; el resto se baraja.
const qs = [1, 2, 3, 4, 5, 6, 7, 8].map(n => ({ id: 'p' + n }));
assert.equal(c.enOrdenDeExamen('Supuestos · N4 · ODISEA · GSI 2026 · supuesto 1'), true);
assert.equal(c.enOrdenDeExamen('Supuestos · N3 · Arquitectura'), false);
assert.equal(c.enOrdenDeExamen(null), false);
assert.deepEqual(plano(c.ordenarPreguntas('Supuestos · N4 · MiDGT · GSI 2025 · supuesto 2', qs)).map(q => q.id),
                 qs.map(q => q.id));
const mezcla = c.ordenarPreguntas('Supuestos · N3 · Arquitectura', qs);
assert.deepEqual(plano(mezcla).map(q => q.id).sort(), qs.map(q => q.id).sort(), 'barajar no pierde preguntas');
assert.notEqual(c.ordenarPreguntas('Supuestos · N4 · X', qs), qs, 'devuelve una copia');

console.log('Tarjetas y huecos (utilidades): OK');
