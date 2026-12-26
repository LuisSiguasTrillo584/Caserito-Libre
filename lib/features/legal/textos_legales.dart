import '../ajustes/presentation/acerca_page.dart'
    show creatorEmail, creatorName, officialDownloadLabel;

/// Versión de los textos legales. Si cambian, subir el número y la fecha.
const legalVersion = 3;
const legalDate = '25 de diciembre de 2026';

/// Una parte de un documento legal: título y párrafos.
class LegalSection {
  const LegalSection(this.title, this.paragraphs);
  final String title;
  final List<String> paragraphs;
}

/// Documento legal que se muestra dentro de la app (funciona sin internet).
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.intro,
    required this.sections,
  });
  final String title;
  final String intro;
  final List<LegalSection> sections;
}

/// Términos de uso. Texto base escrito en lenguaje sencillo; no reemplaza la
/// revisión de un abogado.
const termsOfUse = LegalDocument(
  title: 'Términos de uso',
  intro:
      'Estos términos explican cómo puedes usar Caserito. Al crear tu PIN '
      'aceptas estos términos. Versión $legalVersion, del $legalDate.',
  sections: [
    LegalSection('1. Quién ofrece Caserito', [
      'Caserito es una app para llevar el inventario, las compras, las '
          'ventas, los encargos y los fiados de una bodega. La desarrolla '
          '$creatorName, en el Perú. Contacto: $creatorEmail.',
      'Caserito y su código son obra de $creatorName y están protegidos por '
          'la ley peruana de derechos de autor (Decreto Legislativo 822). '
          'Todos los derechos reservados.',
    ]),
    LegalSection('2. Uso gratuito', [
      'Caserito es gratuita: puedes usarla en tu negocio sin pagar y sin '
          'límite de tiempo. Se te da permiso para usarla; ese permiso es '
          'personal y no exclusivo.',
    ]),
    LegalSection('3. Lo que no está permitido', [
      'Vender la app o copias modificadas de ella, hacerla pasar como '
          'propia, o intentar saltarse el PIN u otras protecciones de los '
          'datos.',
    ]),
    LegalSection('4. Tus responsabilidades', [
      'Los datos que anotas son tuyos y tú respondes por ellos. Revisa que '
          'los precios, cantidades y cuentas sean correctos.',
      'Cuida tu PIN y no lo compartas. Haz respaldos seguido y guárdalos en '
          'un lugar seguro: si pierdes o se malogra tu equipo sin un '
          'respaldo, tus datos no se pueden recuperar.',
      'Caserito no es un sistema de facturación electrónica y no reemplaza '
          'las boletas ni facturas que pide la SUNAT. Cumplir con tus '
          'obligaciones tributarias te corresponde a ti.',
    ]),
    LegalSection('5. Garantía y responsabilidad', [
      'Se hace todo lo posible para que Caserito funcione bien, pero puede '
          'tener errores. En la medida en que la ley lo permita, el '
          'desarrollador no responde por pérdidas causadas por no tener '
          'respaldos, por fallas o daños del equipo, o por datos mal '
          'ingresados. Esto no limita los derechos que te da el Código de '
          'Protección y Defensa del Consumidor.',
    ]),
    LegalSection('6. Actualizaciones y ayuda', [
      'Instala Caserito y sus actualizaciones solo desde Google Play o '
          'desde su página oficial ($officialDownloadLabel): una copia de '
          'otro origen puede estar modificada. Para ayuda, escribe a '
          '$creatorEmail.',
    ]),
    LegalSection('7. Cambios y ley aplicable', [
      'Si estos términos cambian, la app te mostrará la versión nueva. Se '
          'rigen por las leyes del Perú.',
    ]),
  ],
);

/// Aviso de privacidad. Describe solo lo que la app hace de verdad: si se
/// agrega algo que envíe datos, este texto debe cambiar antes de publicar.
const privacyNotice = LegalDocument(
  title: 'Aviso de privacidad',
  intro:
      'Tus datos se quedan en tu equipo. Caserito no tiene cuentas, ni '
      'publicidad, ni rastreo, y no se conecta a internet. Solo sale lo '
      'que tú decidas compartir o publicar. Versión '
      '$legalVersion, del $legalDate.',
  sections: [
    LegalSection('1. Qué datos guarda', [
      'Solo en tu equipo: tus productos, precios y fotos de productos; tus '
          'compras, ventas y encargos; tus clientes de fiado (nombre y, si '
          'lo anotas, celular y una nota) con lo que deben; y tus ajustes.',
      'Tu PIN y tu código de rescate no se guardan tal cual: se guardan '
          'transformados (con hash y sal), así nadie puede leerlos.',
    ]),
    LegalSection('2. Cuando escribes al desarrollador', [
      'Si escribes al correo de ayuda, el desarrollador recibe solo lo que '
          'tú envíes, como tu correo y tu mensaje. Se usa solo para '
          'ayudarte y no se comparte con nadie.',
    ]),
    LegalSection('3. Respaldos y archivos que compartes', [
      'Los respaldos se guardan cifrados. Tú decides a dónde los mandas '
          '(WhatsApp, Drive, una memoria USB) y esos servicios tienen sus '
          'propias reglas.',
      'Los reportes de Excel que exportes no van cifrados: compártelos solo '
          'con quien corresponda.',
      'Pedidos por WhatsApp: al abrir "Pegar un pedido", la app lee el '
          'último texto que copiaste para armar el pedido. Lo hace solo en '
          'esa pantalla, no guarda el mensaje y no lo envía a nadie. La '
          'lista del día y tus respuestas salen solo cuando tú las compartes.',
      'Tu lista en internet (opcional): si la activas, se abre tu navegador '
          'y se publican el nombre de tu bodega, tus productos con sus '
          'precios y, si lo pones, tu WhatsApp. Cualquiera con el enlace '
          'puede verlos. Tus clientes, ventas, fiados y caja nunca se envían. '
          'Puedes quitarla cuando quieras desde "Lo que hay hoy".',
    ]),
    LegalSection('4. Datos de tus clientes', [
      'Si anotas a tus clientes de fiado, tú eres responsable de esos datos '
          'según la Ley 29733, de Protección de Datos Personales. La app te '
          'pide confirmar que la persona es mayor de edad o que su mamá, '
          'papá o tutor está de acuerdo. Usa esos datos solo para llevar sus '
          'cuentas.',
      'Si un cliente te lo pide, puedes borrarlo junto con todos sus '
          'apuntes desde Fiados.',
    ]),
    LegalSection('5. Cómo borrar tus datos', [
      'Puedes borrar productos, clientes y otros registros desde la app. Si '
          'desinstalas Caserito, se borran todos los datos de ese equipo; '
          'los respaldos que guardaste aparte no se borran.',
    ]),
    LegalSection('6. Contacto', [
      'Para dudas sobre tus datos, escribe a $creatorEmail.',
    ]),
  ],
);
