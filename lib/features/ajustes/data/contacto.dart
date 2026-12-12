import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../presentation/acerca_page.dart' show creatorEmail;

/// Motivo del correo al desarrollador. El asunto va en MAYÚSCULAS y empieza
/// con [CASERITO] para que se vea rápido y se pueda filtrar en Gmail.
/// No se usa número de teléfono: la app es pública y lo expondría.
enum ContactTopic {
  mejoras('MEJORAS'),
  consulta('CONSULTA');

  const ContactTopic(this.title);
  final String title;
}

/// Asunto del correo: "[CASERITO] CONSULTA – Respaldos".
String contactSubject(ContactTopic topic, {String? detail}) =>
    '[CASERITO] ${topic.title}${detail == null ? '' : ' – $detail'}';

/// Enlace mailto con asunto y cuerpo ya escritos.
Uri contactUri(ContactTopic topic, {String? detail, String body = ''}) => Uri(
  scheme: 'mailto',
  path: creatorEmail,
  query:
      'subject=${Uri.encodeComponent(contactSubject(topic, detail: detail))}'
      '${body.isEmpty ? '' : '&body=${Uri.encodeComponent(body)}'}',
);

/// Abre la app de correo. Devuelve false si no hay app de correo (quien
/// llama copia la dirección y avisa).
Future<bool> emailDeveloper(
  ContactTopic topic, {
  String? detail,
  String body = '',
}) async {
  try {
    return await launchUrl(contactUri(topic, detail: detail, body: body));
  } catch (e) {
    debugPrint('Caserito: no se pudo abrir el correo: $e');
    return false;
  }
}
