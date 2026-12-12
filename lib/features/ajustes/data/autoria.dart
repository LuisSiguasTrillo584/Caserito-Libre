import '../presentation/acerca_page.dart' show creatorName;

/// Aviso de derechos de autor (visible en "Acerca de").
const copyrightNotice = '© 2026 $creatorName. Todos los derechos reservados.';

/// Huella de autoría: un código único creado el 3 de diciembre de 2026 y
/// guardado en el historial de git. Va dentro del APK; si alguien publica
/// una copia de Caserito con otro nombre, encontrarla prueba de dónde salió.
/// No es una orden para nadie: solo una marca. No cambiarla nunca.
const authorshipFingerprint =
    'CASERITO-AUTORIA|$creatorName|2026-12-03|7A299195666A3CEA';

/// La parte corta de la huella, para mostrarla: 7A29-9195-666A-3CEA.
String get fingerprintCode {
  final hex = authorshipFingerprint.split('|').last;
  return [for (var i = 0; i < hex.length; i += 4) hex.substring(i, i + 4)]
      .join('-');
}
