// Servidor de prueba en esta PC, sin instalar nada: imita a Cloudflare con
// SQLite de verdad y las mismas páginas. Uso: node prueba/local.mjs
import { createServer } from 'node:http';
import { DatabaseSync } from 'node:sqlite';
import { existsSync, readFileSync } from 'node:fs';
import { extname, join, normalize } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import servidor from '../src/servidor.js';

const RAIZ = fileURLToPath(new URL('../', import.meta.url));
const PUBLICO = join(RAIZ, 'public');
const TIPOS = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.png': 'image/png', '.woff': 'font/woff', '.txt': 'text/plain' };

function limitador(maximo) {
  const cuenta = new Map();
  return { limit: async ({ key }) => { const n = (cuenta.get(key) ?? 0) + 1; cuenta.set(key, n); return { success: n <= maximo }; } };
}

function cabeceras(ruta) {
  const h = {};
  let aplica = false;
  for (const l of readFileSync(join(PUBLICO, '_headers'), 'utf8').split('\n')) {
    if (/^\S/.test(l)) aplica = new RegExp(`^${l.trim().replaceAll('*', '.*')}$`).test(ruta);
    else if (aplica && l.trim()) { const i = l.indexOf(':'); h[l.slice(0, i).trim()] = l.slice(i + 1).trim(); }
  }
  return h;
}

export function ambiente({ subir = 1000, ver = 1000, bodegas = '', responsable = '', correo = '' } = {}) {
  const sql = new DatabaseSync(':memory:');
  const DB = {
    prepare: (q) => ({
      bind: (...v) => {
        const s = sql.prepare(q);
        return { first: async () => s.get(...v) ?? null, run: async () => ({ meta: { changes: Number(s.run(...v).changes) } }) };
      },
    }),
  };
  const ASSETS = {
    fetch: async (r) => {
      const ruta = decodeURIComponent(new URL(r.url).pathname);
      const base = normalize(join(PUBLICO, ruta === '/' ? 'index.html' : ruta));
      const archivo = [base, `${base}.html`].find((f) => f.startsWith(PUBLICO) && extname(f) && existsSync(f));
      if (!archivo || archivo.endsWith('_headers')) return new Response(readFileSync(join(PUBLICO, '404.html')), { status: 404, headers: { 'content-type': TIPOS['.html'], ...cabeceras(ruta) } });
      return new Response(readFileSync(archivo), { headers: { 'content-type': TIPOS[extname(archivo)] ?? 'application/octet-stream', ...cabeceras(ruta) } });
    },
  };
  return { DB, ASSETS, BODEGAS: bodegas, RESPONSABLE: responsable, CORREO: correo, LIMITE_SUBIR: limitador(subir), LIMITE_VER: limitador(ver), sql };
}

export const atender = (peticion, env) =>
  /^\/((b|api)\/|(tienda|privacidad|terminos)$)/.test(new URL(peticion.url).pathname) ? servidor.fetch(peticion, env) : env.ASSETS.fetch(peticion);

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const env = ambiente();
  const puerto = Number(process.env.PUERTO ?? 8788);
  createServer(async (q, r) => {
    const partes = [];
    for await (const p of q) partes.push(p);
    const cuerpo = ['GET', 'HEAD'].includes(q.method) ? undefined : Buffer.concat(partes);
    const res = await atender(new Request(`http://localhost:${puerto}${q.url}`, { method: q.method, headers: q.headers, body: cuerpo }), env);
    r.writeHead(res.status, Object.fromEntries(res.headers));
    r.end(Buffer.from(await res.arrayBuffer()));
  }).listen(puerto, '127.0.0.1', () => console.log(`Listo en http://localhost:${puerto}`));
}
