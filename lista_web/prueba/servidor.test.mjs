// Ataques y casos raros contra el servidor. Uso: node --test lista_web/prueba/
import assert from 'node:assert/strict';
import { test } from 'node:test';
import servidor, { idDe } from '../src/servidor.js';
import { ambiente, atender } from './local.mjs';

const B = 'https://lista.test';
const b64 = (b) => Buffer.from(b).toString('base64url');
const nueva = async () => {
  const par = await crypto.subtle.generateKey({ name: 'Ed25519' }, true, ['sign', 'verify']);
  const pub = new Uint8Array(await crypto.subtle.exportKey('raw', par.publicKey));
  return { par, k: b64(pub), id: await idDe(pub) };
};
const lista = (mas = {}) => ({ v: 1, t: Date.now(), n: 'La bodega de Rosa', w: '', p: [['Frescos', 'Plátano de seda', '', 'kg', 400, 'generico']], ...mas });
const cuerpo = async (q, datos, prefijo = 'caserito-lista-v1\n') => {
  const d = typeof datos === 'string' ? datos : JSON.stringify(datos);
  return { k: q.k, d, s: b64(await crypto.subtle.sign({ name: 'Ed25519' }, q.par.privateKey, new TextEncoder().encode(prefijo + d))) };
};
const subir = (env, c, cab = {}) => atender(new Request(`${B}/api/lista`, {
  method: 'POST', headers: { origin: B, 'content-type': 'application/json', ...cab }, body: typeof c === 'string' ? c : JSON.stringify(c),
}), env);
const ver = async (env, id) => { const r = await atender(new Request(`${B}/api/lista/${id}`), env); return [r.status, await r.json()]; };

test('publica, se ve, se actualiza y se quita', async () => {
  const env = ambiente(), q = await nueva(), t = Date.now();
  const r = await subir(env, await cuerpo(q, lista({ t })));
  assert.equal(r.status, 200);
  assert.deepEqual(await r.json(), { id: q.id, quitada: false, mudada: false });
  let [s, l] = await ver(env, q.id);
  assert.equal(s, 200);
  assert.equal(l.n, 'La bodega de Rosa');
  assert.equal(l.p[0][1], 'Plátano de seda');
  assert.ok(Math.abs(l.a - Date.now()) < 5000);
  assert.equal((await subir(env, await cuerpo(q, lista({ t: t + 1, n: 'Otra' })))).status, 200);
  assert.equal((await ver(env, q.id))[1].n, 'Otra');
  assert.equal((await subir(env, await cuerpo(q, { v: 1, t: t + 2, quitar: true }))).status, 200);
  assert.equal((await ver(env, q.id))[0], 404);
  assert.equal(env.sql.prepare('SELECT datos FROM listas').get().datos, null);
});

test('nadie cambia la lista de otra bodega', async () => {
  const env = ambiente(), rosa = await nueva(), otro = await nueva();
  const buena = await cuerpo(rosa, lista());
  await subir(env, buena);
  const falsa = await cuerpo(otro, lista({ t: Date.now() + 10, n: 'Falsa' }));
  assert.equal((await subir(env, { ...falsa, k: rosa.k })).status, 403);
  assert.equal((await subir(env, { ...buena, d: buena.d.replace('Rosa', 'Rita') })).status, 403);
  assert.equal((await subir(env, await cuerpo(rosa, lista({ t: Date.now() + 10 }), ''))).status, 403);
  assert.equal((await subir(env, { ...buena, k: b64(new Uint8Array(32)) })).status, 403);
  assert.equal((await ver(env, rosa.id))[1].n, 'La bodega de Rosa');
});

test('una lista vieja no se puede volver a mandar, ni después de quitarla', async () => {
  const env = ambiente(), q = await nueva(), t = Date.now();
  const vieja = await cuerpo(q, lista({ t }));
  await subir(env, vieja);
  assert.equal((await subir(env, vieja)).status, 409);
  await subir(env, await cuerpo(q, { v: 1, t: t + 1, quitar: true }));
  assert.equal((await subir(env, vieja)).status, 409);
  assert.equal((await ver(env, q.id))[0], 404);
});

test('una lista bloqueada no se ve ni se pisa', async () => {
  const env = ambiente(), q = await nueva(), t = Date.now();
  await subir(env, await cuerpo(q, lista({ t })));
  env.sql.exec('UPDATE listas SET bloqueada = 1');
  assert.equal((await ver(env, q.id))[0], 404);
  assert.equal((await subir(env, await cuerpo(q, lista({ t: t + 1 })))).status, 409);
});

test('rechaza datos raros sin guardarlos', async () => {
  const env = ambiente(), q = await nueva();
  const p = (x) => lista({ p: [x] });
  const malos = [
    null, 5, [], {}, 'no es json', lista({ v: 2 }), lista({ t: 'ayer' }), lista({ t: Date.now() + 3 * 86400000 }), lista({ n: '' }), lista({ n: 'a'.repeat(61) }),
    lista({ n: 'a\u202eb' }), lista({ n: 'a\nb' }), lista({ n: { x: 1 } }), lista({ w: 'javascript:1' }), lista({ w: '123' }), lista({ w: 987654321 }),
    lista({ p: [] }), lista({ p: Array(801).fill(lista().p[0]) }), p(['a', 'b']), p('x'), p(['a', 'b', '', 'kg', -1, 'pan']), p(['a', 'b', '', 'kg', 1.5, 'pan']),
    p(['a', 'b', '', 'kg', 1e12, 'pan']), p(['a', 'b', '', 'kg', '4', 'pan']), p(['a', 'b', '', 'lb', 1, 'pan']), p(['a', 'b', '', 'kg', 1, '../x']), p(['a', '', '', 'kg', 1, 'pan']),
  ];
  for (const m of malos) {
    const r = await subir(env, await cuerpo(q, m));
    assert.equal(r.status, 400, JSON.stringify(m)?.slice(0, 90));
  }
  for (const c of ['', '{', 'null', '[]', '{"k":1,"d":"","s":""}', JSON.stringify({ k: 'x', d: 'x', s: 'x' })]) assert.equal((await subir(env, c)).status, 400, c);
  assert.equal(env.sql.prepare("SELECT count(*) n FROM sqlite_master WHERE name = 'listas'").get().n, 0);
});

test('solo guarda los campos conocidos', async () => {
  const env = ambiente(), q = await nueva();
  await subir(env, await cuerpo(q, lista({ clientes: ['Marta'], a: 1 })));
  assert.deepEqual(Object.keys((await ver(env, q.id))[1]).sort(), ['a', 'n', 'p', 'w']);
});

test('límites de tamaño, origen, formato y frecuencia', async () => {
  const env = ambiente({ subir: 5 }), q = await nueva();
  const c = await cuerpo(q, lista());
  assert.equal((await subir(env, c, { origin: 'https://otra.test' })).status, 403);
  assert.equal((await subir(env, c, { 'content-type': 'text/plain' })).status, 415);
  assert.equal((await subir(env, 'x'.repeat(200_001))).status, 413);
  for (let i = 0; i < 4; i++) await subir(env, '{');
  assert.equal((await subir(env, c)).status, 429);
  const pocos = ambiente({ ver: 2 });
  for (let i = 0; i < 2; i++) await ver(pocos, q.id);
  assert.equal((await ver(pocos, q.id))[0], 429);
});

test('la página escapa el nombre y lleva sus protecciones', async () => {
  const env = ambiente(), q = await nueva();
  await subir(env, await cuerpo(q, lista({ n: '"><script>alert(1)</script>' })));
  const r = await atender(new Request(`${B}/b/${q.id}`), env);
  const html = await r.text();
  assert.equal(r.status, 200);
  assert.ok(!html.includes('<script>alert'));
  assert.ok(html.includes(`${B}/vista-previa.png`));
  for (const ruta of [`/b/${q.id}`, '/', '/publicar', '/tienda.js', `/api/lista/${q.id}`]) {
    const x = await atender(new Request(B + ruta), env);
    assert.equal(x.status, 200, ruta);
    assert.match(x.headers.get('content-security-policy'), /default-src 'none'; script-src 'self'/);
    assert.equal(x.headers.get('x-content-type-options'), 'nosniff');
  }
});

test('rutas inventadas', async () => {
  const env = ambiente();
  for (const [ruta, s] of [['/b/xxxx', 404], ['/b/' + '0'.repeat(12), 404], ["/api/lista/'%20OR%201=1", 404], ['/api/otra', 404], ['/nada', 404], ['/_headers', 404], ['/b/../src/servidor.js', 404]])
    assert.equal((await atender(new Request(B + ruta), env)).status, s, ruta);
  assert.equal((await atender(new Request(`${B}/api/lista`, { method: 'DELETE' }), env)).status, 405);
  assert.equal((await atender(new Request(`${B}/api/lista`), env)).status, 405);
});

test('las listas olvidadas se borran solas', async () => {
  const env = ambiente(), a = await nueva(), b = await nueva();
  await subir(env, await cuerpo(a, lista()));
  await subir(env, await cuerpo(b, lista()));
  env.sql.prepare('UPDATE listas SET actualizada = ? WHERE id = ?').run(Date.now() - 61 * 86400000, a.id);
  await servidor.scheduled({}, env);
  assert.equal((await ver(env, a.id))[0], 404);
  assert.equal((await ver(env, b.id))[0], 200);
});

test('la mudanza muestra la dirección nueva y se puede volver', async () => {
  const env = ambiente(), q = await nueva(), t = Date.now();
  await subir(env, await cuerpo(q, lista({ t })));
  assert.equal((await subir(env, await cuerpo(q, { v: 1, t: t + 1, mudada: 'https://caserito-lista.rosa.workers.dev' }))).status, 200);
  assert.deepEqual((await ver(env, q.id))[1], { mudada: `https://caserito-lista.rosa.workers.dev/b/${q.id}` });
  assert.equal((await atender(new Request(`${B}/b/${q.id}`), env)).status, 200);
  env.sql.prepare('UPDATE listas SET actualizada = ?').run(Date.now() - 100 * 86400000);
  await servidor.scheduled({}, env);
  assert.equal((await ver(env, q.id))[0], 200);
  assert.equal((await subir(env, await cuerpo(q, lista({ t: t + 2 })))).status, 200);
  assert.equal((await ver(env, q.id))[1].n, 'La bodega de Rosa');
  for (const mala of ['http://a.pe', 'javascript:alert(1)', 'https://a.pe/', 'https://a.pe/x', 'https://u:c@a.pe', 'https://a.pe:8443', 'https://localhost', '', null, 5, ['https://a.pe'], `https://${'a'.repeat(130)}.pe`])
    assert.equal((await subir(env, await cuerpo(q, { v: 1, t: t + 9, mudada: mala }))).status, 400, String(mala));
});

test('un servidor propio puede aceptar solo sus bodegas', async () => {
  const rosa = await nueva(), otro = await nueva();
  const env = ambiente({ bodegas: `${rosa.id}, 000000000000` });
  assert.equal((await subir(env, await cuerpo(rosa, lista()))).status, 200);
  const r = await subir(env, await cuerpo(otro, lista()));
  assert.equal(r.status, 403);
  assert.equal((await r.json()).motivo, 'permiso');
});

test('recién instalado, sin tabla, no falla', async () => {
  const env = ambiente();
  assert.equal((await ver(env, '0'.repeat(12)))[0], 404);
  await servidor.scheduled({}, ambiente());
});

test('sin candado, manda a la dirección segura', async () => {
  for (const ruta of ['/b/000000000000', '/api/lista/000000000000']) {
    const r = await atender(new Request(`http://lista.test${ruta}`), ambiente());
    assert.equal(r.status, 308);
    assert.equal(r.headers.get('location'), B + ruta);
  }
});

test('cada página muestra a su propio responsable', async () => {
  const abrir = async (ruta, datos) => (await atender(new Request(B + ruta), ambiente(datos))).text();
  for (const ruta of ['/privacidad', '/terminos', '/tienda', '/b/000000000000']) {
    const sin = await abrir(ruta), con = await abrir(ruta, { responsable: 'Rosa <b>P.</b>', correo: 'rosa@ejemplo.pe' });
    assert.ok(!sin.includes('[[') && !con.includes('[['), ruta);
    assert.ok(!sin.includes('mailto:'), ruta);
    assert.ok(con.includes('mailto:rosa@ejemplo.pe'), ruta);
    assert.ok(!con.includes('<b>P.'), ruta);
  }
  assert.match(await abrir('/privacidad'), /la bodega que publica la lista/);
  assert.ok(!(await abrir('/privacidad', { correo: 'a"><script>@x.pe' })).includes('<script>@'));
});
