import '../../../core/formatting/soles.dart';
import '../../inventario/domain/producto.dart';
import '../../ventas/domain/producto_venta.dart';
import 'leer_pedido.dart';

/// Textos que se mandan por WhatsApp. Los asteriscos ponen negrita allí.

/// "Aceite Cocinero Botella 1 L", "Arroz extra", "Huevos rosados".
String plainProductName(ProductType t, Presentation p) {
  return isImpliedLabel(p) ? t.name : '${t.name} ${p.label.trim()}';
}

/// La presentación no dice nada nuevo ("unidad", "a granel").
bool isImpliedLabel(Presentation p) => const {
  '',
  'unidad',
  'a granel',
  'por kilo',
}.contains(p.label.trim().toLowerCase());

/// "S/ 4.50 el kg", "S/ 0.60 c/u", "S/ 9.50" (la botella ya se nombra).
String priceForClient(Presentation p) =>
    formatCents(p.priceCents) +
    switch (p.unit) {
      SaleUnit.unidad => isImpliedLabel(p) ? ' c/u' : '',
      final u => ' el ${u.short}',
    };

/// Lo que hay hoy (con stock), por sección. Los frescos van primero.
List<(String, List<(ProductType, Presentation)>)> todaySections(
  List<ProductType> inventory,
) {
  final sections = <String, List<(ProductType, Presentation)>>{};
  for (final t in inventory) {
    for (final p in t.presentations) {
      if (p.stock > 0) (sections[t.category] ??= []).add((t, p));
    }
  }
  final names = sections.keys.toList();
  int rank(String c) => c.toLowerCase() == 'frescos' ? 0 : 1;
  final order = {for (final (i, n) in names.indexed) n: i};
  names.sort((a, b) {
    final r = rank(a).compareTo(rank(b));
    return r != 0 ? r : order[a]!.compareTo(order[b]!);
  });
  return [for (final n in names) (n, sections[n]!)];
}

/// Para cocinar: la sugerencia de arranque, así la lista no sale larguísima.
const _kitchen = {'Frescos', 'Panadería', 'Abarrotes', 'Lácteos'};

/// Secciones que no se mandan: las que eligió o, si aún no elige, las que
/// no son para cocinar.
Set<String> hiddenSections(
  List<(String, List<(ProductType, Presentation)>)> all,
  Set<String>? hidden,
) {
  final names = {for (final (n, _) in all) n};
  return hidden ??
      (names.any(_kitchen.contains) ? names.difference(_kitchen) : const {});
}

/// Lo que sale en la lista.
List<(String, List<(ProductType, Presentation)>)> chosenSections(
  List<(String, List<(ProductType, Presentation)>)> all,
  Set<String>? hidden,
) {
  final out = hiddenSections(all, hidden);
  return [
    for (final s in all)
      if (!out.contains(s.$1)) s,
  ];
}

String todayListMessage(
  List<(String, List<(ProductType, Presentation)>)> sections, {
  required String when,
  required bool withPrices,
}) => [
  '*Hoy en la bodega*',
  when,
  for (final (name, items) in sections) ...[
    '',
    '*$name*',
    for (final (t, p) in items)
      '• ${plainProductName(t, p)}'
          '${withPrices ? ': ${priceForClient(p)}' : ''}',
  ],
  '',
  'Respóndeme con tu pedido, por ejemplo: 2 kg de arroz, 6 huevos. '
      'Te digo el precio y lo voy preparando.',
].join('\n');

/// Cómo quedó un renglón después de decidir.
class ReplyLine {
  const ReplyLine({
    required this.asked,
    this.pick,
    this.replaces,
    this.isProduct = true,
    this.notEnough = false,
  });

  final String asked;

  /// Lo que se le da; nulo si no va.
  final OrderPick? pick;

  /// Lo que pidió y no hay, cuando se le ofrece otra cosa.
  final OrderPick? replaces;

  /// Pidió más de lo que queda.
  final bool notEnough;

  /// Falso si no era un producto ("voy en 10 minutos").
  final bool isProduct;
}

int replyTotalCents(List<ReplyLine> lines) =>
    lines.fold(0, (s, l) => s + (l.pick?.totalCents ?? 0));

/// La respuesta para la clienta: total, detalle y lo que debe confirmar.
String replyMessage(String customerName, List<ReplyLine> lines) {
  final total = replyTotalCents(lines);
  final given = lines.where((l) => l.pick != null).toList();
  final changed = given.where((l) => l.replaces != null).toList();
  final missing = lines.where((l) => l.pick == null && l.isProduct).toList();
  final without = total - replyTotalCents(changed);
  final name = customerName.trim();
  return [
    given.isEmpty
        ? 'Hola${name.isEmpty ? '' : ' $name'}, esta vez no tengo lo que '
              'me pides.'
        : 'Hola${name.isEmpty ? '' : ' $name'}, tu pedido suma '
              '*${formatCents(total)}*:',
    for (final l in given)
      '• ${l.pick!.quantityText} '
          '${plainProductName(l.pick!.type, l.pick!.presentation)}: '
          '${formatCents(l.pick!.totalCents)}',
    if (changed.isNotEmpty) ...[
      '',
      for (final l in changed)
        '${l.notEnough ? 'No me alcanza' : 'No hay'} '
            '${plainProductName(l.replaces!.type, l.replaces!.presentation)}, '
            'pero sí '
            '${plainProductName(l.pick!.type, l.pick!.presentation)}.',
      changed.length == 1 ? '¿Te lo pongo?' : '¿Te los pongo?',
      if (changed.length < given.length)
        'Sin ${changed.length == 1 ? 'eso' : 'esos'} sería '
            '${formatCents(without)}.',
    ],
    for (final l in given)
      if (l.notEnough && l.replaces == null)
        'De ${l.pick!.name} te doy ${l.pick!.quantityText}, '
            'es lo que me queda.',
    if (missing.isNotEmpty && given.isNotEmpty) ...[
      '',
      'Hoy no tengo: ${missing.map((l) => l.asked).join(', ')}.',
    ],
  ].join('\n');
}
