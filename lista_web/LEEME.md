# Lo que hay hoy

La página donde los clientes de una bodega ven qué hay, buscan y arman su
pedido por WhatsApp. Funciona sin internet con la última lista recibida.

- `public/`: las páginas. Sin rastreo ni archivos de otros sitios.
- `src/servidor.js`: guarda la última lista de cada bodega (Cloudflare Workers
  y D1). Crea su tabla solo.
- `prueba/`: servidor local y pruebas, sin instalar nada.

Caserito no se conecta a internet: firma la lista en el equipo de la dueña y
abre el navegador, que la sube. El enlace sale de la llave de esa bodega, así
que nadie más puede cambiarla.

```
node lista_web/prueba/local.mjs      # verla en http://localhost:8788
node --test lista_web/prueba/        # pruebas
```

## Tener la tuya

Cada dueña puede tener su página en su propia cuenta gratuita:

[![Instalar en Cloudflare](https://deploy.workers.cloudflare.com/button)](https://deploy.workers.cloudflare.com/?url=https://github.com/LuisSiguasTrillo584/Caserito-Libre/tree/main/lista_web)

1. Crea una cuenta en Cloudflare y otra en GitHub (gratis).
2. En Caserito, entra a **Más → Compartir lo que hay hoy → Tener mi propio
   enlace** (o **Usar mi propia página**) y copia el código de tu bodega.
3. Toca el botón de arriba, deja los nombres como están y pega tu código en
   `BODEGAS`. Así tu página solo acepta tu lista. Si quieres, escribe tu nombre
   en `RESPONSABLE` y un correo en `CORREO`: salen en el aviso de privacidad.
   Confirma para crearla.
4. Copia la dirección que te da Cloudflare y pégala en Caserito.
5. Toca **Actualizar mi lista**.

### Si ya tenías otro enlace

Después de actualizar, toca **Avisar mi cambio**: quien abra el enlace anterior
verá el nuevo durante un año. El código del final no cambia, solo la dirección.

### Qué permite el plan gratis

100 000 consultas al día, que se renuevan cada día (a las 7 p. m. en Perú). Si
se acaban, la lista descansa hasta entonces y no se cobra nada.

## Para quien compila la app

`--dart-define=CASERITO_LISTA_URL=https://dirección` pone una dirección de
fábrica. Sin eso, cada dueña usa la suya.
