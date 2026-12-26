// Guarda la página en el celular para abrirla sin internet.
const CAJA = 'caserito-lista-1';
const BASE = ['/tienda', '/tienda.js', '/comun.js', '/estilo.css', '/tiendita.png', '/icono.png',
  '/fuentes/atkinson.woff', '/fuentes/atkinson-negrita.woff', '/fuentes/playfair.woff',
  ...['huevos', 'botella', 'saco', 'pan', 'caja', 'lata', 'paquete', 'frasco', 'generico'].map((d) => `/dibujos/${d}.png`)];

self.addEventListener('install', (e) => e.waitUntil(caches.open(CAJA).then((c) => c.addAll(BASE)).then(() => self.skipWaiting())));
self.addEventListener('activate', (e) => e.waitUntil(
  caches.keys().then((ks) => Promise.all(ks.filter((k) => k !== CAJA).map((k) => caches.delete(k)))).then(() => self.clients.claim())));

self.addEventListener('fetch', (e) => {
  const u = new URL(e.request.url);
  if (e.request.method !== 'GET' || u.origin !== location.origin) return;
  // La página de una bodega: la de internet y, si no hay, la guardada.
  if (u.pathname.startsWith('/b/')) {
    e.respondWith(fetch(e.request).catch(() => caches.match('/tienda')));
  } else if (BASE.includes(u.pathname)) {
    e.respondWith(caches.match(u.pathname).then((guardado) => {
      const nuevo = fetch(e.request).then((r) => {
        if (r.ok) { const copia = r.clone(); e.waitUntil(caches.open(CAJA).then((c) => c.put(u.pathname, copia))); }
        return r;
      });
      if (guardado) { e.waitUntil(nuevo.catch(() => {})); return guardado; }
      return nuevo;
    }));
  }
});
