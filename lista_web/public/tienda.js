// La lista que ve el cliente. Funciona sin internet con la última que recibió.
import { $, escapar } from './comun.js';

const id = location.pathname.split('/').pop();
const GUARDADA = `lista:${id}`;
const PEDIDO = `pedido:${id}`;
const guardar = (k, v) => { try { localStorage.setItem(k, JSON.stringify(v)); } catch { /* Sin espacio o modo privado. */ } };
const recordar = (k) => { try { return JSON.parse(localStorage.getItem(k)); } catch { return null; } };

const soles = (c) => 'S/\u00a0' + (c / 100).toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
const plano = (s) => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

let P = [];
let telefono = '';
let cat = '';
const pedido = new Map(Object.entries(recordar(PEDIDO) ?? {}).filter(([, q]) => q > 0 && q <= 99));

const suelto = (p) => p.u !== 'unid.';
const cantidad = (p, q) => (suelto(p) ? (q % 1 ? `${Math.floor(q) || ''}½` : q) + '\u00a0' + p.u : String(q));
const enBolsa = () => P.filter((p) => pedido.has(p.id));
const suma = () => enBolsa().reduce((s, p) => s + Math.round((p.p ?? 0) * pedido.get(p.id)), 0);

function fechaDe(ms) {
  const f = new Date(ms), hoy = new Date();
  const dias = Math.round((new Date(hoy).setHours(0, 0, 0, 0) - new Date(f).setHours(0, 0, 0, 0)) / 86_400_000);
  const hora = f.toLocaleTimeString('es-PE', { hour: 'numeric', minute: '2-digit' });
  const dia = dias <= 0 ? 'hoy' : dias === 1 ? 'ayer' : `el ${f.toLocaleDateString('es-PE', { weekday: 'long', day: 'numeric', month: 'long' })}`;
  return { dias, texto: `Actualizada ${dia}, ${hora}` };
}

function poner(l, sinInternet) {
  telefono = l.w ?? '';
  P = l.p.map(([c, n, e, u, p, a]) => ({ id: [c, n, e, u].join('|'), c, n, l: e, u, p, a, full: e ? `${n} ${e}` : n }));
  if (!P.some((p) => p.c === cat)) cat = '';
  $('tienda').textContent = l.n;
  document.title = `${l.n} · Lo que hay hoy`;
  const { dias, texto } = fechaDe(l.a);
  $('hora').textContent = texto;
  const aviso = sinInternet ? 'Sin internet. Es la última lista que recibiste; puedes buscar y armar tu pedido igual.'
    : dias > 0 ? 'Hoy todavía no la actualizan. Puede haber cambiado algo.' : '';
  $('aviso').hidden = !aviso;
  $('aviso').textContent = aviso;
  $('fijo').hidden = false;
  pintar();
}

const pie = (p) => {
  const q = pedido.get(p.id);
  const i = P.indexOf(p);
  return q
    ? `<div class="step"><button data-a="-" data-i="${i}" aria-label="Quitar ${escapar(p.full)}">−</button><span aria-live="polite">${cantidad(p, q)}</span><button data-a="+" data-i="${i}" aria-label="Agregar más ${escapar(p.full)}">+</button></div>`
    : `<button class="add" data-a="+" data-i="${i}" aria-label="Agregar ${escapar(p.full)}">Agregar</button>`;
};
const precio = (p) => p.p === null ? '' : `<p class="pr">${soles(p.p)}${suelto(p) ? ` <small>el ${p.u}</small>` : p.l ? '' : ' <small>c/u</small>'}</p>`;

function pintar() {
  const buscado = $('q').value.trim();
  const palabras = plano(buscado).split(/\s+/).map((w) => (w.length > 3 ? w.replace(/es$|s$/, '') : w));
  $('borra').hidden = !buscado;
  $('chips').innerHTML = ['', ...new Set(P.map((p) => p.c))]
    .map((c) => `<button class="chip" aria-pressed="${c === cat}" data-c="${escapar(c)}">${escapar(c || 'Todo')}</button>`).join('');
  const visibles = P.filter((p) => (buscado || !cat || p.c === cat) && palabras.every((w) => plano(`${p.full} ${p.c}`).includes(w)));
  $('lista').innerHTML = visibles.length
    ? [...new Set(visibles.map((p) => p.c))].map((c) => `<h2>${escapar(c)}</h2><div class="grid">${visibles.filter((p) => p.c === c).map((p) =>
      `<article class="p"><img src="/dibujos/${p.a}.png" alt="" width="72" height="72" loading="lazy"><p class="n">${escapar(p.n)}</p>${p.l ? `<p class="l">${escapar(p.l)}</p>` : ''}${precio(p)}<div class="pie" id="p${P.indexOf(p)}">${pie(p)}</div></article>`).join('')}</div>`).join('')
    : `<div class="nada"><b>Hoy no encuentro “${escapar(buscado)}”</b>Prueba con otra palabra, o pregúntale a la bodega.</div>`;
  barra();
}

function barra() {
  const n = enBolsa().length;
  $('barra').classList.toggle('si', n > 0);
  if (!n) return;
  $('cuantos').textContent = `Ver mi pedido · ${n} ${n === 1 ? 'producto' : 'productos'}`;
  $('suma').textContent = suma() ? soles(suma()) : '';
}

function cambiar(i, a) {
  const p = P[i];
  const antes = pedido.get(p.id) ?? 0;
  const paso = suelto(p) && antes ? 0.5 : 1;
  const q = a === '+' ? antes + paso : antes - (suelto(p) ? 0.5 : 1);
  if (q <= 0) pedido.delete(p.id);
  else if (q <= 99) pedido.set(p.id, q);
  guardar(PEDIDO, Object.fromEntries(pedido));
  const e = $(`p${i}`);
  if (e) {
    e.innerHTML = pie(p);
    (e.querySelector(`[data-a="${a}"]`) ?? e.querySelector('button')).focus({ preventScroll: true });
  }
  barra();
}

const mensaje = () => ['Hola, quisiera pedir:', ...enBolsa().map((p) => `• ${pedido.get(p.id)} ${suelto(p) ? `${p.u} de ` : ''}${p.full}`)].join('\n');

function bolsa() {
  const items = enBolsa();
  if (!items.length) return $('hoja').close();
  $('hc').innerHTML = `<div class="top"><h2 id="ht">Tu pedido</h2><button class="x" data-x aria-label="Cerrar">×</button></div>
<div class="bolsa">${items.map((p) => `<div class="it"><span>${escapar(p.full)}</span><b>${p.p === null ? '' : soles(Math.round(p.p * pedido.get(p.id)))}</b>${pie(p)}</div>`).join('')}
${suma() ? `<div class="tot"><span>Suma aproximada</span><b>${soles(suma())}</b></div>` : ''}</div>
<p class="nota">La bodega te confirma el precio y si hay de todo.${navigator.onLine ? '' : ' Sin internet, WhatsApp lo enviará cuando vuelva la señal.'}</p>
<a class="pri c boton" id="pedir" target="_blank" rel="noopener noreferrer" href="https://wa.me/${telefono}?text=${encodeURIComponent(mensaje())}">Pedir por WhatsApp</a>
<button class="sec" id="copia">Copiar el pedido</button><button class="sec" id="vacia">Vaciar mi pedido</button>`;
}

document.addEventListener('click', async (e) => {
  if (e.target === $('hoja')) return $('hoja').close();
  const b = e.target.closest('button');
  if (!b) return;
  if (b.dataset.a) {
    cambiar(Number(b.dataset.i), b.dataset.a);
    if ($('hoja').open) {
      bolsa();
      $('hc').querySelector(`[data-i="${b.dataset.i}"][data-a="${b.dataset.a}"], .x`)?.focus();
    }
  } else if (b.dataset.c !== undefined) {
    cat = b.dataset.c;
    $('q').value = '';
    pintar();
    scrollTo({ top: Math.min(scrollY, $('fijo').offsetTop) });
    document.querySelector('.chip[aria-pressed=true]').scrollIntoView({ inline: 'center', block: 'nearest' });
  } else if (b.dataset.x !== undefined) $('hoja').close();
  else if (b.id === 'ver') {
    bolsa();
    $('hoja').showModal();
  } else if (b.id === 'borra') {
    $('q').value = '';
    pintar();
    $('q').focus();
  } else if (b.id === 'vacia') {
    pedido.clear();
    guardar(PEDIDO, {});
    $('hoja').close();
    pintar();
  } else if (b.id === 'copia') {
    try {
      await navigator.clipboard.writeText(mensaje());
      b.textContent = 'Pedido copiado';
    } catch {
      b.textContent = 'No se pudo copiar';
    }
  }
});
$('q').addEventListener('input', pintar);

/** La bodega cambió de dirección: se muestra a dónde lleva antes de ir. */
function mudanza(nueva) {
  try { localStorage.removeItem(GUARDADA); } catch { /* Nada que borrar. */ }
  $('fijo').hidden = $('barra').hidden = $('aviso').hidden = true;
  $('hora').textContent = '';
  const u = new URL(nueva);
  if (u.protocol !== 'https:') return;
  $('lista').innerHTML = `<div class="nada"><b>Tu bodega tiene un enlace nuevo</b>Guárdalo para la próxima.<p class="enlace">${escapar(u.host + u.pathname)}</p><a class="pri c boton" rel="noreferrer" href="${escapar(u.href)}">Ir a la lista</a></div>`;
}

async function cargar() {
  const antes = recordar(GUARDADA);
  if (antes) poner(antes, false);
  try {
    const r = await fetch(`/api/lista/${id}`, { signal: AbortSignal.timeout(12_000) });
    if (r.status === 404) {
      try { localStorage.removeItem(GUARDADA); } catch { /* Nada que borrar. */ }
      $('fijo').hidden = $('barra').hidden = $('aviso').hidden = true;
      $('hora').textContent = '';
      $('lista').innerHTML = '<div class="nada"><b>Esta lista no está por ahora</b>Pregúntale a tu bodega si tiene un enlace nuevo.</div>';
      return;
    }
    if (!r.ok) throw new Error('servidor');
    const l = await r.json();
    if (l.mudada) return mudanza(l.mudada);
    guardar(GUARDADA, l);
    if (!$('hoja').open) poner(l, false);
  } catch {
    if (antes) { if (!$('hoja').open) poner(antes, true); }
    else $('lista').innerHTML = '<div class="nada"><b>No se pudo cargar la lista</b>Revisa tu internet y vuelve a entrar. Después de la primera vez, podrás verla sin conexión.</div>';
  }
}

cargar();
addEventListener('online', cargar);
document.addEventListener('visibilitychange', () => document.visibilityState === 'visible' && cargar());
if ('serviceWorker' in navigator) navigator.serviceWorker.register('/sin-internet.js');
