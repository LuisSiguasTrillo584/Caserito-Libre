// Servidor de "Lo que hay hoy". Guarda la última lista de cada bodega.
//
// No hay cuentas ni contraseñas: la app de la dueña tiene una llave secreta
// que nunca sale de su equipo, y el enlace sale de su llave pública. Solo
// quien tiene la llave puede cambiar o quitar esa lista.

const MAX_CUERPO = 200_000;
const MAX_PRODUCTOS = 800;
const DIAS_GUARDADA = 60;
const DIAS_MUDANZA = 365;
const DIA = 86_400_000;
const PREFIJO = 'caserito-lista-v1\n';
const DIBUJOS = new Set(['huevos', 'botella', 'saco', 'pan', 'caja', 'lata', 'paquete', 'frasco', 'generico']);
const PAGINAS = new Set(['/tienda', '/privacidad', '/terminos']);
const UNIDADES = new Set(['unid.', 'kg', 'L', 'm']);

// Una fila por bodega. Solo productos y precios: nunca clientes ni ventas.
//   clave: llave pública · firmada: hora del equipo que firmó (contra
//   repeticiones) · actualizada: hora del servidor · datos: nulo si se quitó.
const ESQUEMA = [
  `CREATE TABLE IF NOT EXISTS listas (
    id TEXT PRIMARY KEY, clave TEXT NOT NULL, firmada INTEGER NOT NULL,
    actualizada INTEGER NOT NULL, datos TEXT, bloqueada INTEGER NOT NULL DEFAULT 0
  )`,
  'CREATE INDEX IF NOT EXISTS listas_por_fecha ON listas (actualizada)',
];

const CABECERAS = {
  'content-security-policy':
    "default-src 'none'; script-src 'self'; style-src 'self'; img-src 'self'; font-src 'self'; connect-src 'self'; " +
    "manifest-src 'self'; worker-src 'self'; frame-ancestors 'none'; form-action 'none'; base-uri 'none'",
  'strict-transport-security': 'max-age=31536000',
  'x-content-type-options': 'nosniff',
  'x-frame-options': 'DENY',
  'referrer-policy': 'no-referrer',
  'permissions-policy': 'camera=(), microphone=(), geolocation=()',
  'x-robots-tag': 'noindex',
};

const json = (cuerpo, status = 200, extra = {}) =>
  new Response(JSON.stringify(cuerpo), {
    status,
    headers: { ...CABECERAS, 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store', ...extra },
  });

class Rechazo extends Error {
  constructor(status, motivo) {
    super(motivo);
    this.status = status;
  }
}

function deBase64url(texto, bytes) {
  if (typeof texto !== 'string' || !/^[\w-]+$/.test(texto) || texto.length > 200) throw new Rechazo(400, 'formato');
  let b;
  try {
    b = Uint8Array.from(atob(texto.replaceAll('-', '+').replaceAll('_', '/')), (c) => c.charCodeAt(0));
  } catch {
    throw new Rechazo(400, 'formato');
  }
  if (b.length !== bytes) throw new Rechazo(400, 'formato');
  return b;
}

/** Enlace de la bodega: 12 letras que salen de su llave pública. */
export async function idDe(clave) {
  const h = new Uint8Array(await crypto.subtle.digest('SHA-256', clave));
  const letras = '0123456789abcdefghjkmnpqrstvwxyz';
  let bits = 0n;
  for (let i = 0; i < 8; i++) bits = (bits << 8n) | BigInt(h[i]);
  bits >>= 4n;
  let id = '';
  for (let i = 0; i < 12; i++) {
    id = letras[Number(bits & 31n)] + id;
    bits >>= 5n;
  }
  return id;
}

const texto = (v, max, vacio = false) => {
  // Sin caracteres de control ni los que voltean el sentido del texto.
  if (typeof v !== 'string' || v.length > max || /[\u0000-\u001f\u007f-\u009f\u200e\u200f\u202a-\u202e\u2066-\u2069]/.test(v))
    throw new Rechazo(400, 'datos');
  const t = v.trim();
  if (!t && !vacio) throw new Rechazo(400, 'datos');
  return t;
};

/** Dirección nueva de una bodega que se mudó: solo "https://sitio", sin nada más. */
function direccion(v) {
  if (typeof v !== 'string' || v.length > 120) throw new Rechazo(400, 'datos');
  let u;
  try {
    u = new URL(v);
  } catch {
    throw new Rechazo(400, 'datos');
  }
  if (u.protocol !== 'https:' || u.origin !== v || u.port || !u.hostname.includes('.')) throw new Rechazo(400, 'datos');
  return v;
}

/** Revisa todo y arma de nuevo solo lo permitido. */
function revisar(d) {
  if (d === null || typeof d !== 'object' || d.v !== 1 || !Number.isSafeInteger(d.t) || d.t <= 0) throw new Rechazo(400, 'datos');
  if (d.quitar === true) return { t: d.t, datos: null };
  if (d.mudada !== undefined) return { t: d.t, datos: JSON.stringify({ mudada: direccion(d.mudada) }) };
  if (!Array.isArray(d.p) || d.p.length === 0 || d.p.length > MAX_PRODUCTOS) throw new Rechazo(400, 'datos');
  const w = d.w ?? '';
  if (typeof w !== 'string' || (w && !/^\d{8,15}$/.test(w))) throw new Rechazo(400, 'datos');
  const p = d.p.map((x) => {
    if (!Array.isArray(x) || x.length !== 6) throw new Rechazo(400, 'datos');
    const [seccion, nombre, envase, unidad, precio, dibujo] = x;
    if (!UNIDADES.has(unidad) || !DIBUJOS.has(dibujo)) throw new Rechazo(400, 'datos');
    if (precio !== null && (!Number.isSafeInteger(precio) || precio < 0 || precio > 10_000_000)) throw new Rechazo(400, 'datos');
    return [texto(seccion, 60), texto(nombre, 100), texto(envase, 80, true), unidad, precio, dibujo];
  });
  return { t: d.t, datos: JSON.stringify({ n: texto(d.n, 60), w, p }) };
}

async function leerCuerpo(request) {
  if (Number(request.headers.get('content-length') ?? 0) > MAX_CUERPO) throw new Rechazo(413, 'tamano');
  // No se confía en el tamaño declarado: se corta al pasarse.
  const lector = request.body?.getReader();
  if (!lector) throw new Rechazo(400, 'formato');
  const partes = [];
  let total = 0;
  for (;;) {
    const { done, value } = await lector.read();
    if (done) break;
    total += value.length;
    if (total > MAX_CUERPO) {
      await lector.cancel();
      throw new Rechazo(413, 'tamano');
    }
    partes.push(value);
  }
  try {
    return JSON.parse(await new Blob(partes).text());
  } catch {
    throw new Rechazo(400, 'formato');
  }
}

async function subir(request, env) {
  const origen = request.headers.get('origin');
  if (origen !== new URL(request.url).origin) throw new Rechazo(403, 'origen');
  if (!(request.headers.get('content-type') ?? '').startsWith('application/json')) throw new Rechazo(415, 'formato');
  const ip = request.headers.get('cf-connecting-ip') ?? 'local';
  if (!(await env.LIMITE_SUBIR.limit({ key: ip })).success) throw new Rechazo(429, 'espera');

  const cuerpo = await leerCuerpo(request);
  if (cuerpo === null || typeof cuerpo !== 'object' || typeof cuerpo.d !== 'string') throw new Rechazo(400, 'formato');
  const clave = deBase64url(cuerpo.k, 32);
  const firma = deBase64url(cuerpo.s, 64);
  let valida = false;
  try {
    const k = await crypto.subtle.importKey('raw', clave, { name: 'Ed25519' }, false, ['verify']);
    valida = await crypto.subtle.verify({ name: 'Ed25519' }, k, firma, new TextEncoder().encode(PREFIJO + cuerpo.d));
  } catch {
    // Llave mal formada: cuenta como firma inválida.
  }
  if (!valida) throw new Rechazo(403, 'firma');

  let d;
  try {
    d = JSON.parse(cuerpo.d);
  } catch {
    throw new Rechazo(400, 'datos');
  }
  const { t, datos } = revisar(d);
  const ahora = Date.now();
  // Un reloj muy adelantado dejaría la lista trabada en el futuro.
  if (t > ahora + DIA) throw new Rechazo(400, 'reloj');

  const id = await idDe(clave);
  // Quien pone su propio servidor puede limitarlo a sus bodegas.
  const permitidas = (env.BODEGAS ?? '').split(/[\s,]+/).filter(Boolean);
  if (permitidas.length && !permitidas.includes(id)) throw new Rechazo(403, 'permiso');
  // Todo en una sola orden: misma llave, más nueva que la anterior y no bloqueada.
  const r = await conTabla(env, () => env.DB.prepare(
    `INSERT INTO listas (id, clave, firmada, actualizada, datos) VALUES (?1, ?2, ?3, ?4, ?5)
     ON CONFLICT (id) DO UPDATE SET firmada = excluded.firmada, actualizada = excluded.actualizada, datos = excluded.datos
     WHERE listas.clave = excluded.clave AND excluded.firmada > listas.firmada AND listas.bloqueada = 0`,
  ).bind(id, cuerpo.k, t, ahora, datos).run());
  if (r.meta.changes !== 1) throw new Rechazo(409, 'antigua');
  return json({ id, quitada: datos === null, mudada: d.mudada !== undefined });
}

/** La tabla se crea sola la primera vez: así instalar es solo un botón. */
async function conTabla(env, accion) {
  try {
    return await accion();
  } catch (e) {
    if (!/no such table/i.test(String(e?.message))) throw e;
    for (const orden of ESQUEMA) await env.DB.prepare(orden).bind().run();
    return accion();
  }
}

const leer = (env, id) => conTabla(env, () =>
  env.DB.prepare('SELECT datos, actualizada FROM listas WHERE id = ?1 AND bloqueada = 0 AND datos IS NOT NULL').bind(id).first());

const escapar = (s) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

async function ruta(request, env) {
  const url = new URL(request.url);
  const { pathname } = url;
  // Siempre con candado (menos en la prueba local).
  if (url.protocol === 'http:' && url.hostname !== 'localhost') {
    url.protocol = 'https:';
    return new Response(null, { status: 308, headers: { ...CABECERAS, location: url.href } });
  }
  if (pathname === '/api/lista') {
    if (request.method !== 'POST') return json({ motivo: 'metodo' }, 405, { allow: 'POST' });
    return subir(request, env);
  }
  if (PAGINAS.has(pathname)) return pagina(env, request, pathname, 200);
  if (request.method !== 'GET' && request.method !== 'HEAD') return json({ motivo: 'metodo' }, 405, { allow: 'GET' });
  const m = /^\/(api\/lista|b)\/([0-9a-hjkmnp-tv-z]{12})$/.exec(pathname);
  if (!m) return m === null && pathname.startsWith('/api/') ? json({ motivo: 'no-esta' }, 404) : pagina(env, request, '/404', 404);
  const ip = request.headers.get('cf-connecting-ip') ?? 'local';
  if (!(await env.LIMITE_VER.limit({ key: ip })).success) throw new Rechazo(429, 'espera');
  const fila = await leer(env, m[2]);
  if (m[1] === 'b') return pagina(env, request, '/tienda', fila ? 200 : 404, fila ? JSON.parse(fila.datos).n : undefined);
  if (!fila) return json({ motivo: 'no-esta' }, 404);
  const datos = JSON.parse(fila.datos);
  if (datos.mudada) return json({ mudada: `${datos.mudada}/b/${m[2]}` });
  return json({ ...datos, a: fila.actualizada });
}

/** Quién responde por esta página: lo pone cada quien al instalarla. */
function contacto(env) {
  const correo = /^[^\s@"'<>]+@[^\s@"'<>]+\.[^\s@"'<>]+$/.test(env.CORREO ?? '') ? escapar(env.CORREO) : '';
  const enlace = correo && `<a href="mailto:${correo}">${correo}</a>`;
  const nombre = escapar((env.RESPONSABLE ?? '').trim());
  const quien = nombre ? `El responsable de esta página es ${nombre}` : 'El responsable es la bodega que publica la lista';
  return {
    '[[RESPONSABLE]]': enlace ? `${quien}. Escribe a ${enlace}.` : `${quien}. Escríbele por su WhatsApp.`,
    '[[PROBLEMA]]': enlace ? `Si ves un problema, escribe a ${enlace}.` : 'Si ves un problema, avísale a la bodega.',
    '[[REPORTE]]': correo && ` <a href="mailto:${correo}?subject=Reportar%20una%20lista">Avisar de un problema</a>`,
  };
}

/** Página con el nombre de la bodega puesto, para la vista previa de WhatsApp. */
async function pagina(env, request, archivo, status, nombre) {
  const r = await env.ASSETS.fetch(new Request(new URL(archivo, request.url)));
  let html = (await r.text()).replaceAll('Tu bodega', () => escapar(nombre ?? 'Tu bodega'))
    .replaceAll('https://ORIGEN', new URL(request.url).origin);
  for (const [marca, texto] of Object.entries(contacto(env))) html = html.replaceAll(marca, () => texto);
  return new Response(html, {
    status,
    headers: { ...CABECERAS, 'content-type': 'text/html; charset=utf-8', 'cache-control': 'no-cache' },
  });
}

export default {
  async fetch(request, env) {
    try {
      return await ruta(request, env);
    } catch (e) {
      if (e instanceof Rechazo) {
        // Para vigilar abusos, sin guardar la dirección de nadie.
        console.warn(JSON.stringify({ rechazo: e.message, status: e.status }));
        return json({ motivo: e.message }, e.status);
      }
      console.error(JSON.stringify({ error: String(e?.message ?? e) }));
      return json({ motivo: 'servidor' }, 500);
    }
  },

  /** Cada día borra las listas que nadie actualiza hace tiempo. */
  async scheduled(_evento, env) {
    const ahora = Date.now();
    await conTabla(env, () => env.DB.prepare(
      `DELETE FROM listas WHERE bloqueada = 0 AND actualizada < CASE WHEN datos LIKE '{"mudada"%' THEN ?1 ELSE ?2 END`,
    ).bind(ahora - DIAS_MUDANZA * DIA, ahora - DIAS_GUARDADA * DIA).run());
  },
};
