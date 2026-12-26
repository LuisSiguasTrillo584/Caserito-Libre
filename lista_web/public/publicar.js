// Caserito abre esta página con la lista ya firmada después del "#". Esa
// parte nunca viaja sola por internet: aquí se manda una vez al servidor.
import { $, escapar } from './comun.js';

const partes = location.hash.slice(1).split('.');
// Que no quede en el historial del navegador.
history.replaceState(null, '', '/publicar');

const mostrar = (titulo, mensaje, botones = '') => {
  $('t').textContent = titulo;
  $('m').textContent = mensaje;
  $('b').innerHTML = botones;
};
const reintentar = '<button class="pri c boton" id="otra">Intentar otra vez</button>';
const MOTIVOS = {
  antigua: ['Ya hay una lista más nueva', 'Vuelve a Caserito y toca “Actualizar mi lista” otra vez.'],
  reloj: ['Revisa la hora de tu equipo', 'La fecha está adelantada. Corrígela y vuelve a tocar “Actualizar mi lista”.'],
  permiso: ['Esta página es de otra bodega', 'Revisa el código que pusiste en BODEGAS al instalarla.'],
  espera: ['Vamos con calma', 'Espera un minuto y prueba otra vez.'],
};

function deBase64url(s) {
  const b = atob(s.replaceAll('-', '+').replaceAll('_', '/'));
  return new TextDecoder('utf-8', { fatal: true }).decode(Uint8Array.from(b, (c) => c.charCodeAt(0)));
}

async function enviar() {
  mostrar('Actualizando tu lista…', 'Toma unos segundos.');
  let r, cuerpo;
  try {
    const [k, d, s] = partes;
    r = await fetch('/api/lista', {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ k, d: deBase64url(d), s }),
      signal: AbortSignal.timeout(20_000),
    });
    cuerpo = await r.json();
  } catch {
    mostrar('No se pudo conectar', 'Revisa tu internet. Tu lista anterior sigue como estaba.', reintentar);
    return;
  }
  if (!r.ok) {
    const [t, m] = MOTIVOS[cuerpo.motivo] ?? ['No se pudo actualizar', 'Vuelve a Caserito y toca “Actualizar mi lista” otra vez.'];
    mostrar(t, m, r.status === 429 || r.status >= 500 ? reintentar : '');
    return;
  }
  if (cuerpo.quitada) {
    mostrar('Tu lista ya no está en internet', 'Cuando quieras volver a mostrarla, toca “Actualizar mi lista” en Caserito.');
    return;
  }
  if (cuerpo.mudada) {
    mostrar('Tus clientes ya saben', 'Quien abra tu enlace anterior verá tu dirección nueva.');
    return;
  }
  const enlace = `${location.origin}/b/${cuerpo.id}`;
  mostrar('Tu lista está al día', 'Quien tenga tu enlace ya ve lo que hay hoy.',
    `<p class="enlace">${escapar(enlace)}</p><button class="pri c boton" id="comparte">Compartir mi enlace</button><p><a class="boton" href="/b/${cuerpo.id}">Ver mi lista</a></p>`);
  $('comparte').onclick = async () => {
    const datos = { title: 'Lo que hay hoy', text: 'Mira lo que hay hoy en la bodega y arma tu pedido:', url: enlace };
    try {
      if (navigator.share) await navigator.share(datos);
      else {
        await navigator.clipboard.writeText(`${datos.text} ${enlace}`);
        $('comparte').textContent = 'Enlace copiado';
      }
    } catch { /* Cerró el menú de compartir. */ }
  };
}

$('b').addEventListener('click', (e) => e.target.id === 'otra' && enviar());
if (partes.length === 3) enviar();
else mostrar('Ábrela desde Caserito', 'En Más, arriba, toca “Lo que hay hoy” y luego “Actualizar mi lista”.');
