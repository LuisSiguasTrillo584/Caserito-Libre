import 'dart:convert';
import 'dart:math' as math;

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import '../../inventario/domain/producto.dart';
import 'mensajes_pedido.dart';

/// La lista del día en internet, con un enlace fijo por bodega.
///
/// Caserito no se conecta: prepara la lista, la firma y abre el navegador,
/// que la sube. La llave secreta nunca sale del equipo; el enlace sale de
/// su parte pública, así que solo este equipo puede cambiar esa lista.
@immutable
class ListaWeb {
  const ListaWeb({
    required this.seed,
    required this.name,
    this.phone = '',
    this.signedAt = 0,
    this.published = false,
    this.server = '',
    this.oldServer = '',
    this.sent,
  });

  /// Llave secreta (32 bytes en base64). Va en los respaldos cifrados: así
  /// el enlace sigue siendo el mismo al cambiar de celular.
  final String seed;
  final String name;

  /// WhatsApp para recibir pedidos, con código de país (vacío: no se pone).
  final String phone;

  /// Hora de lo último que se firmó (cero: nada).
  final int signedAt;

  /// Se mandó la lista y no se ha quitado.
  final bool published;

  /// Dirección propia de la dueña (vacía: la que trae la app).
  final String server;

  /// Dirección anterior, donde falta avisar que se mudó (vacía: ninguna).
  final String oldServer;

  /// Lo último que se publicó: presentación → precio (nulo: sin precio).
  /// Sirve para avisar que la lista quedó vieja.
  final Map<String, int?>? sent;

  ListaWeb copyWith({
    String? name,
    String? phone,
    int? signedAt,
    bool? published,
    String? server,
    String? oldServer,
    Map<String, int?>? sent,
  }) => ListaWeb(
    seed: seed,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    signedAt: signedAt ?? this.signedAt,
    published: published ?? this.published,
    server: server ?? this.server,
    oldServer: oldServer ?? this.oldServer,
    sent: sent ?? this.sent,
  );

  static String newSeed() {
    final r = math.Random.secure();
    return base64Encode(List.generate(32, (_) => r.nextInt(256)));
  }

  String toJson() => jsonEncode({
    'llave': seed,
    'nombre': name,
    'whatsapp': phone,
    'firmada': signedAt,
    'publicada': published,
    'servidor': server,
    'anterior': oldServer,
    'enviado': sent,
  });

  static ListaWeb? fromJson(String? text) {
    if (text == null) return null;
    try {
      final m = jsonDecode(text) as Map<String, dynamic>;
      final seed = m['llave'] as String;
      if (base64Decode(seed).length != 32) return null;
      return ListaWeb(
        seed: seed,
        name: m['nombre'] as String,
        phone: m['whatsapp'] as String? ?? '',
        signedAt: m['firmada'] as int? ?? 0,
        published: m['publicada'] as bool? ?? false,
        server: m['servidor'] as String? ?? '',
        oldServer: m['anterior'] as String? ?? '',
        sent: (m['enviado'] as Map?)?.cast<String, int?>(),
      );
    } catch (_) {
      return null;
    }
  }
}

/// "987 654 321" → "51987654321" (Perú). Nulo si no parece un número.
String? whatsappNumber(String text) {
  final digits = text.replaceAll(RegExp(r'[\s()+.-]'), '');
  if (digits.isEmpty) return '';
  if (!RegExp(r'^\d{8,15}$').hasMatch(digits)) return null;
  return digits.length == 9 && digits.startsWith('9') ? '51$digits' : digits;
}

/// "https://sitio" a partir de lo que pegue (con o sin https, con o sin
/// página). Nulo si no es una dirección válida.
String? serverAddress(String text) {
  var t = text.trim();
  if (t.isEmpty) return null;
  if (!t.contains('://')) t = 'https://$t';
  final u = Uri.tryParse(t);
  if (u == null ||
      u.scheme != 'https' ||
      u.userInfo.isNotEmpty ||
      u.hasPort && u.port != 443 ||
      !RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)+$').hasMatch(u.host)) {
    return null;
  }
  return 'https://${u.host}';
}

const _signaturePrefix = 'caserito-lista-v1\n';
const maxListaWebProducts = 800;

String _b64(List<int> bytes) => base64UrlEncode(bytes).replaceAll('=', '');

Future<SimpleKeyPair> _keyPair(ListaWeb w) =>
    Ed25519().newKeyPairFromSeed(base64Decode(w.seed));

/// Las 12 letras del enlace (el servidor las calcula igual).
Future<String> listaWebId(ListaWeb w) async {
  final key = await (await _keyPair(w)).extractPublicKey();
  final hash = (await Sha256().hash(key.bytes)).bytes;
  const letters = '0123456789abcdefghjkmnpqrstvwxyz';
  var bits = BigInt.zero;
  for (final b in hash.take(8)) {
    bits = (bits << 8) | BigInt.from(b);
  }
  bits >>= 4;
  var id = '';
  for (var i = 0; i < 12; i++) {
    id = letters[(bits & BigInt.from(31)).toInt()] + id;
    bits >>= 5;
  }
  return id;
}

/// Sin saltos ni símbolos invisibles, y del largo que acepta el servidor.
String _clean(String s, int max) {
  final t = s
      .replaceAll(
        RegExp(
          '[\u0000-\u001f\u007f-\u009f\u200e\u200f\u202a-\u202e\u2066-\u2069]',
        ),
        ' ',
      )
      .trim();
  if (t.length <= max) return t;
  // Sin partir un emoji por la mitad.
  final cut = t.substring(0, max);
  final last = cut.codeUnitAt(max - 1);
  return (last >= 0xD800 && last < 0xDC00 ? cut.substring(0, max - 1) : cut)
      .trim();
}

/// Cada lista firmada es más nueva que la anterior, aunque atrasen el reloj.
int nextSignedAt(ListaWeb w, DateTime now) {
  final ms = now.millisecondsSinceEpoch;
  final ahead = w.signedAt - ms > const Duration(days: 1).inMilliseconds;
  return ahead ? ms : math.max(ms, w.signedAt + 1);
}

Future<Uri> _signed(String base, ListaWeb w, Map<String, Object?> data) async {
  final body = jsonEncode(data);
  final pair = await _keyPair(w);
  final signature = await Ed25519().sign(
    utf8.encode('$_signaturePrefix$body'),
    keyPair: pair,
  );
  final key = await pair.extractPublicKey();
  final hash =
      '${_b64(key.bytes)}.${_b64(utf8.encode(body))}.${_b64(signature.bytes)}';
  return Uri.parse('$base/publicar#$hash');
}

/// Dirección que abre el navegador para subir la lista. Lleva solo nombre
/// de la bodega, WhatsApp (si lo puso), productos y precios.
Future<Uri> publishUri(
  String base,
  ListaWeb w, {
  required List<(String, List<(ProductType, Presentation)>)> sections,
  required bool withPrices,
  required int signedAt,
}) {
  String part(String s, int max, String empty) {
    final t = _clean(s, max);
    return t.isEmpty ? empty : t;
  }

  return _signed(base, w, {
    'v': 1,
    't': signedAt,
    'n': part(w.name, 60, 'Tu bodega'),
    'w': w.phone,
    'p': [
      for (final (section, items) in sections)
        for (final (t, p) in items)
          [
            part(section, 60, 'Otros'),
            part(t.name, 100, 'Producto'),
            isImpliedLabel(p) ? '' : _clean(p.label, 80),
            p.unit.short,
            withPrices ? p.priceCents : null,
            (t.art ?? ProductArt.forCategory(t.category)).name,
          ],
    ].take(maxListaWebProducts).toList(),
  });
}

/// Dirección que quita la lista de internet.
Future<Uri> removeUri(String base, ListaWeb w, {required int signedAt}) =>
    _signed(base, w, {'v': 1, 't': signedAt, 'quitar': true});

/// Dirección que avisa, en el servidor anterior, a dónde se mudó.
Future<Uri> moveUri(
  String oldBase,
  ListaWeb w, {
  required String newBase,
  required int signedAt,
}) => _signed(oldBase, w, {'v': 1, 't': signedAt, 'mudada': newBase});
