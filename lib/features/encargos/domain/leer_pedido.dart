import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/formatting/soles.dart';
import '../../inventario/domain/producto.dart';
import '../../ventas/domain/producto_venta.dart';

/// Lee un pedido escrito a mano ("me manda 2 kilos de arroz, 6 huevos y un
/// aceite porfa") y lo compara con el inventario, sin internet.
///
/// Regla: ante la duda, pregunta. Solo da por entendido un producto cuando
/// todas las palabras calzan con uno solo, la cantidad tiene sentido y
/// alcanza el stock.

/// Por qué hay que decidir algo (o no) en un producto pedido.
enum OrderDoubt {
  /// Se entendió y hay.
  none,

  /// Puede ser más de un producto, o la cantidad no queda clara.
  which,

  /// Lo que pidió está agotado.
  out,

  /// Hay, pero no alcanza.
  short,

  /// No está en el inventario.
  unknown,
}

/// Un producto del inventario con su cantidad.
@immutable
class OrderPick {
  const OrderPick(this.type, this.presentation, this.quantity);

  final ProductType type;
  final Presentation presentation;
  final double quantity;

  /// Igual que en la venta: el importe se redondea al céntimo.
  int get totalCents => (presentation.priceCents * quantity).round();

  /// "2 kg" o "6".
  String get quantityText =>
      formatQuantity(quantity) +
      (presentation.unit == SaleUnit.unidad
          ? ''
          : '\u00A0${presentation.unit.short}');

  /// "Aceite Cocinero", "Huevos rosados".
  String get name => type.name;

  OrderPick withQuantity(double q) => OrderPick(type, presentation, q);
}

/// Un renglón del pedido: lo que escribió la clienta y lo que se entendió.
@immutable
class OrderLine {
  const OrderLine({
    required this.asked,
    required this.start,
    required this.end,
    required this.doubt,
    this.pick,
    this.options = const [],
  });

  /// Lo que escribió ("1 aceite capri").
  final String asked;

  /// Dónde está en el mensaje, para resaltarlo.
  final int start;
  final int end;
  final OrderDoubt doubt;

  /// Lo entendido (o lo que pidió y está agotado o no alcanza).
  final OrderPick? pick;

  /// Lo que se le puede ofrecer.
  final List<OrderPick> options;
}

List<OrderLine> readOrder(String message, List<ProductType> inventory) => [
  for (final a in _askedItems(message)) _match(a, inventory, message),
];

// ---------------------------------------------------------------- palabras

/// Quita tildes sin cambiar el largo, para no perder la posición.
String _plain(String s) {
  const from = 'áàäâéèëêíìïîóòöôúùüû';
  const to = 'aaaaeeeeiiiioooouuuu';
  final b = StringBuffer();
  for (final ch in s.split('')) {
    final low = ch.toLowerCase();
    final c = low.length == 1 ? low : ch;
    final i = from.indexOf(c);
    b.write(i >= 0 ? to[i] : c);
  }
  return b.toString();
}

/// Junta lo que suena igual: "asucar" y "azúcar", "guevo" no, "keso" y
/// "queso", "inca cola" e "Inca Kola".
String _sound(String w) => w
    .replaceAll('ch', '#')
    .replaceAll('h', '')
    .replaceAll('qu', 'c')
    .replaceAll('k', 'c')
    .replaceAll(RegExp('c(?=[ei])'), 's')
    .replaceAll('z', 's')
    .replaceAll('v', 'b')
    .replaceAll('ll', 'y');

/// La palabra en singular y sin diminutivo: "huevitos" → huevo.
Set<String> _forms(String word) {
  final w = _sound(word);
  final out = {w};
  if (w.length > 3 && w.endsWith('s')) out.add(w.substring(0, w.length - 1));
  if (w.length > 4 && w.endsWith('es')) out.add(w.substring(0, w.length - 2));
  final small = RegExp(r'^(.{3,}?)(s?)it[oa]s?$').firstMatch(w);
  if (small != null) {
    final stem = small[1]!;
    out.addAll([stem, '${stem}o', '${stem}a', '${stem}e']);
    if (small[2]!.isNotEmpty) out.add('${stem}s');
  }
  return out;
}

bool _oneTypo(String a, String b) {
  if ((a.length - b.length).abs() > 1) return false;
  var i = 0;
  while (i < a.length && i < b.length && a[i] == b[i]) {
    i++;
  }
  String rest(String s, int from) => from >= s.length ? '' : s.substring(from);
  return rest(a, i + 1) == rest(b, i + 1) ||
      rest(a, i + 1) == rest(b, i) ||
      rest(a, i) == rest(b, i + 1);
}

bool _sameWord(String asked, String known) {
  final a = _forms(asked);
  final k = _forms(known);
  if (a.any(k.contains)) return true;
  final x = _sound(asked);
  final y = _sound(known);
  if (x.length >= 4 && y.startsWith(x)) return true;
  return x.length >= 5 && y.length >= 5 && _oneTypo(x, y);
}

final _wordOf = RegExp(r'[a-zñ]-\d+|[a-zñ][a-zñ0-9]*');

List<String> _words(String text) => [
  for (final m in _wordOf.allMatches(_plain(text))) m[0]!.replaceAll('-', ''),
];

const _numbers = {
  'un': 1.0, 'uno': 1.0, 'una': 1.0, 'dos': 2.0, 'tres': 3.0, //
  'cuatro': 4.0, 'cinco': 5.0, 'seis': 6.0, 'siete': 7.0, 'ocho': 8.0,
  'nueve': 9.0, 'diez': 10.0, 'once': 11.0, 'doce': 12.0, 'quince': 15.0,
  'veinte': 20.0, 'treinta': 30.0, 'medio': 0.5, 'media': 0.5, 'cuarto': 0.25,
};

enum _Unit { kg, liter, soles, dozen }

/// Unidad y cuánto vale en kilos o litros.
const _units = <String, (_Unit, double)>{
  'kg': (_Unit.kg, 1), 'kgs': (_Unit.kg, 1), 'k': (_Unit.kg, 1), //
  'kl': (_Unit.kg, 1), 'kilo': (_Unit.kg, 1), 'kilos': (_Unit.kg, 1),
  'kilito': (_Unit.kg, 1), 'g': (_Unit.kg, 0.001), 'gr': (_Unit.kg, 0.001),
  'grs': (_Unit.kg, 0.001), 'gramos': (_Unit.kg, 0.001),
  'l': (_Unit.liter, 1), 'lt': (_Unit.liter, 1), 'lts': (_Unit.liter, 1),
  'litro': (_Unit.liter, 1), 'litros': (_Unit.liter, 1),
  'ml': (_Unit.liter, 0.001), 'sol': (_Unit.soles, 1),
  'soles': (_Unit.soles, 1), 'docena': (_Unit.dozen, 12),
  'docenas': (_Unit.dozen, 12),
};

/// Cortesía y relleno: no son productos.
final _ignored =
    ('a al con de del el en la las lo los que y o para por mi mis tu su se si '
            'hola buen buenas buenos dia dias tarde tardes noche noches casera '
            'caserita caserito caserito senora senor seno señora señor seño '
            'señito vecina vecino me manda mandame mandar mandas mande mandeme '
            'da dame das deme quiero quisiera quisieras necesito puede podria '
            'porfa porfavor porfis favor gracias va voy ira hijo hija hijito '
            'hijita ahi ahorita ahora hoy tambien ademas mas es esta estan '
            'este tiene tienes tendra hay solo unos unas unidad unidades '
            'pedir pedirle pido pedido pedidos encargar encargo encargarle '
            'gustaria lista cada helada heladas heladita ok ya le te')
        .split(' ')
        .toSet();

/// Envases: ayudan a elegir la presentación, pero no son el producto.
const _containers = {
  'bolsa', 'bolsas', 'botella', 'botellas', 'lata', 'latas', 'caja', //
  'cajas', 'paquete', 'paquetes', 'bandeja', 'bandejas', 'tarro', 'tarros',
};

// ----------------------------------------------------- partir el mensaje

class _Tok {
  _Tok(this.start, this.end, {this.number, this.word, this.unit});
  final int start;
  int end;
  double? number;
  final String? word;
  final _Unit? unit;
}

class _Asked {
  double? quantity;

  /// Medida pedida: "2 kilos" → kg.
  _Unit? unit;
  int? moneyCents;

  /// Tamaño del envase en kilos o litros ("inca kola 1.5 l"), o el número
  /// suelto ("agua 625").
  double? size;
  double? bareSize;
  final words = <String>[];
  final containers = <String>[];
  int start = 1 << 30;
  int end = 0;

  bool get isEmpty => words.isEmpty;

  void touch(_Tok t) {
    start = math.min(start, t.start);
    end = math.max(end, t.end);
  }
}

final _token = RegExp(
  r'(?<cash>s/\.?\s*(?=\d))|(?<frac>(?:\d+\s+)?\d+/\d+)|(?<vulgar>\d*\s?[½¼¾])'
  r'|(?<num>\d+(?:[.,]\d+)?)|(?<word>[a-zñ]-\d+|[a-zñ][a-zñ0-9]*)'
  r'|(?<sep>[\n,;.+:!?•])',
);

/// "[25/12 8:10 a. m.] Rosa: " que WhatsApp agrega al copiar varios.
final _stamp = RegExp(r'^\s*\[[^\]\n]{4,40}\][^:\n]{0,60}:', multiLine: true);

List<_Asked> _askedItems(String message) {
  // Se tapa con espacios para no mover las posiciones.
  final text = _plain(message)
      .replaceAllMapped(_stamp, (m) => ' ' * m[0]!.length);
  final chunks = <List<_Tok>>[[]];
  var cash = -1;

  void add(_Tok t) => chunks.last.add(t);
  void cut() {
    if (chunks.last.isNotEmpty) chunks.add([]);
  }

  for (final m in _token.allMatches(text)) {
    String? g(String n) => m.namedGroup(n);
    if (g('sep') != null) {
      cut();
    } else if (g('cash') != null) {
      cash = m.start;
    } else if (g('word') case final w?) {
      final number = _numbers[w];
      final unit = _units[w];
      if (w == 'y' || w == 'e') {
        // "kilo y medio" sigue; "arroz y aceite" separa.
        final after = _wordOf.firstMatch(text.substring(m.end))?[0];
        final last = chunks.last.lastOrNull;
        final half =
            (after == 'medio' || after == 'media' || after == 'cuarto') &&
            last != null &&
            (last.number != null || last.unit != null);
        if (!half) cut();
        if (half) add(_Tok(m.start, m.end, word: '+'));
      } else if (number != null) {
        final last = chunks.last.lastOrNull;
        if (last?.word == '+') {
          chunks.last.removeLast();
          final prev = chunks.last;
          // "kilo y medio": el número va antes de la unidad, si lo hay.
          final i = prev.lastIndexWhere((t) => t.number != null);
          if (i >= 0 && i >= prev.length - 2) {
            prev[i].number = prev[i].number! + number;
            prev.last.end = m.end;
          } else {
            prev.insert(
              prev.length - 1,
              _Tok(prev.last.start, m.end, number: 1 + number),
            );
          }
        } else if (w == 'cuarto' && last?.number == 3) {
          last!.number = 0.75;
        } else if (number < 1 && last?.number == 1) {
          // "un cuarto", "un medio".
          last!.number = number;
          last.end = m.end;
        } else {
          add(_Tok(m.start, m.end, number: number));
        }
      } else if (w == 'cuartos' && chunks.last.lastOrNull?.number == 3) {
        chunks.last.last.number = 0.75;
      } else if (unit != null) {
        final (u, factor) = unit;
        final last = chunks.last.lastOrNull;
        if (last?.number != null && last!.unit == null) {
          last.number = double.parse(
            (last.number! * factor).toStringAsFixed(4),
          );
        }
        if (u != _Unit.dozen) {
          add(_Tok(m.start, m.end, unit: u));
        } else if (last?.number == null) {
          add(_Tok(m.start, m.end, number: 12));
        }
        if (u != _Unit.dozen && last?.number == null) {
          // "un kilo" sin número: vale 1.
          final t = chunks.last.removeLast();
          add(_Tok(t.start, t.start, number: factor));
          add(t);
        }
      } else if (!_ignored.contains(w) && w.length > 1) {
        add(_Tok(m.start, m.end, word: w.replaceAll('-', '')));
      }
    } else {
      final double value;
      if (g('frac') case final f?) {
        final p = f.trim().split(RegExp(r'\s+'));
        final q = p.last.split('/').map(double.parse).toList();
        value =
            (p.length > 1 ? double.parse(p.first) : 0) +
            (q[1] == 0 ? 0 : q[0] / q[1]);
      } else if (g('vulgar') case final v?) {
        const parts = {'½': 0.5, '¼': 0.25, '¾': 0.75};
        final whole = v.substring(0, v.length - 1).trim();
        value =
            (whole.isEmpty ? 0 : double.parse(whole)) + parts[v[v.length - 1]]!;
      } else {
        value = double.parse(g('num')!.replaceAll(',', '.'));
      }
      add(_Tok(cash >= 0 ? cash : m.start, m.end, number: value));
      if (cash >= 0) add(_Tok(cash, m.end, unit: _Unit.soles));
      cash = -1;
    }
  }
  return [for (final c in chunks) ..._itemsIn(c)]
      .where((a) => !a.isEmpty)
      .map((a) {
        // Se guarda tal como lo escribió.
        a.end = math.min(a.end, message.length);
        return a;
      })
      .toList();
}

/// Un tramo sin comas puede traer varios: "2 arroz 1 aceite 6 huevos".
List<_Asked> _itemsIn(List<_Tok> toks) {
  final out = <_Asked>[];
  var cur = _Asked();
  void next() {
    if (!cur.isEmpty) out.add(cur);
    cur = _Asked();
  }

  final numbers = toks.where((t) => t.number != null).length;
  // "arroz 2 aceite 1": la cantidad va después del producto.
  final after =
      numbers >= 2 &&
      toks.first.word != null &&
      (toks.last.number != null || toks.last.unit != null);

  for (var i = 0; i < toks.length; i++) {
    final t = toks[i];
    if (t.word case final w?) {
      if (after && cur.quantity != null && !cur.isEmpty) next();
      (_containers.contains(w) ? cur.containers : cur.words).add(w);
      cur.touch(t);
      continue;
    }
    final v = t.number;
    if (v == null) continue; // La unidad se lee junto a su número.
    final unit = i + 1 < toks.length ? toks[i + 1].unit : null;
    final then = i + (unit == null ? 1 : 2);
    final wordAfter = then < toks.length && toks[then].word != null;
    final has = cur.quantity != null || cur.moneyCents != null;

    void quantity() {
      if (unit == _Unit.soles) {
        cur.moneyCents = (v * 100).round();
      } else {
        cur.quantity = v;
        cur.unit = unit;
      }
    }

    if (cur.isEmpty) {
      if (!has) quantity();
    } else if (unit == _Unit.liter) {
      cur.size = v;
    } else if (unit == _Unit.kg && has && !(wordAfter && cur.unit != null)) {
      cur.size = v;
    } else if (!has && (!wordAfter || after)) {
      quantity();
    } else if (wordAfter) {
      next();
      quantity();
    } else if (unit == null) {
      cur.bareSize = v;
    } else {
      continue;
    }
    cur.touch(t);
    if (unit != null) cur.touch(toks[i + 1]);
  }
  next();
  return out;
}

// ---------------------------------------------------- buscar en la bodega

final _labelSize = RegExp(r'(\d+(?:[.,]\d+)?)\s*(kg|g|ml|l)\b');

/// Tamaño del envase en kilos o litros: "Botella 900 ml" → 0.9.
double? _sizeOf(Presentation p) {
  final m = _labelSize.firstMatch(_plain(p.label));
  if (m == null) return null;
  final v = double.parse(m[1]!.replaceAll(',', '.'));
  return m[2] == 'g' || m[2] == 'ml' ? v / 1000 : v;
}

bool _near(double a, double b) => (a - b).abs() < 0.0005;

/// Se vende suelto: "6 huevos" son 6 unidades, no 6 bandejas.
bool _isLoose(Presentation p) =>
    p.unit == SaleUnit.unidad &&
    const {'', 'unidad'}.contains(_plain(p.label).trim());

/// Cantidad en la unidad de venta, y si es segura.
(double, bool) _quantityFor(_Asked a, Presentation p) {
  final whole = p.unit == SaleUnit.unidad;
  if (a.moneyCents case final cents?) {
    if (p.priceCents <= 0) return (1, false);
    final q = cents / p.priceCents;
    if (whole) return q >= 1 ? (q.floorToDouble(), true) : (1, false);
    return ((q * 1000).round() / 1000, true);
  }
  final q = a.quantity ?? 1;
  if (q <= 0) return (1, false);
  if (a.unit == null) {
    if (whole) return q == q.roundToDouble() ? (q, true) : (1, false);
    // "medio de azúcar" es medio kilo; "1 pollo" no es un kilo.
    return (q, q < 1);
  }
  final same =
      (a.unit == _Unit.kg && p.unit == SaleUnit.kg) ||
      (a.unit == _Unit.liter && p.unit == SaleUnit.litro);
  if (same) return (q, true);
  final size = _sizeOf(p);
  if (whole && size != null) {
    final n = q / size;
    if (n >= 1 && _near(n, n.roundToDouble())) return (n.roundToDouble(), true);
  }
  return (1, false);
}

int _score(_Asked a, List<String> known) {
  final joined = known.join();
  return a.words
      .where(
        (w) =>
            known.any((k) => _sameWord(w, k)) ||
            (w.length >= 6 && _sound(joined).startsWith(_sound(w))),
      )
      .length;
}

OrderLine _match(_Asked a, List<ProductType> inventory, String message) {
  final asked = message.substring(a.start, a.end).trim();
  OrderLine line(
    OrderDoubt doubt, {
    OrderPick? pick,
    List<OrderPick> options = const [],
  }) => OrderLine(
    asked: asked,
    start: a.start,
    end: a.end,
    doubt: doubt,
    pick: pick,
    options: options,
  );

  var best = 0;
  var found = <(ProductType, Presentation)>[];
  for (final t in inventory) {
    final name = _words(t.name).where((w) => !_ignored.contains(w)).toList();
    // El nombre manda; la presentación ("granel") solo suma.
    if (_score(a, name) == 0) continue;
    for (final p in t.presentations) {
      final s = _score(a, [...name, ..._words(p.label)]);
      if (s > best) {
        best = s;
        found = [];
      }
      if (s == best) found.add((t, p));
    }
  }
  if (found.isEmpty) return line(OrderDoubt.unknown);

  var sure = best == a.words.length;
  void keep(bool Function(ProductType, Presentation) test, {bool must = true}) {
    final f = found.where((c) => test(c.$1, c.$2)).toList();
    if (f.isEmpty) {
      if (must) sure = false;
    } else {
      found = f;
    }
  }

  if (a.size case final s?) {
    keep((_, p) => _sizeOf(p) != null && _near(_sizeOf(p)!, s));
  }
  if (a.bareSize case final s?) {
    keep((_, p) => _plain(p.label).contains(formatQuantity(s)));
  }
  if (a.containers.isNotEmpty) {
    keep(
      (_, p) =>
          _words(p.label).any((w) => a.containers.any((c) => _sameWord(c, w))),
    );
  }
  keep((_, p) => _quantityFor(a, p).$2);
  // "Kilo y medio" habiendo a granel no son dos bolsas de 750 g.
  bool bulk(Presentation p) => p.unit != SaleUnit.unidad;
  if (a.unit != null && found.any((c) => bulk(c.$2))) {
    keep((_, p) => bulk(p) || _quantityFor(a, p).$1 == 1);
  }
  // "Azúcar rubia" es ese producto, no "Azúcar rubia Cartavio".
  if (a.words.length >= 2) {
    final exact = found.where((c) {
      final name = _words(c.$1.name).where((w) => !_ignored.contains(w));
      return name.every((k) => a.words.any((w) => _sameWord(w, k)));
    }).toList();
    if ({for (final c in exact) c.$1.id}.length == 1) found = exact;
  }
  // Sin medida, lo suelto gana si solo hay uno.
  if (a.unit == null && a.moneyCents == null && a.containers.isEmpty) {
    final loose = found.where((c) => _isLoose(c.$2)).toList();
    if (loose.length == 1) found = loose;
  }

  OrderPick pickOf((ProductType, Presentation) c) =>
      OrderPick(c.$1, c.$2, _quantityFor(a, c.$2).$1);

  final available = found.where((c) => c.$2.stock > 0).toList();
  if (available.isEmpty) {
    return line(
      OrderDoubt.out,
      pick: pickOf(found.first),
      options: _similar(a, found, inventory),
    );
  }
  if (found.length > 1 || !sure) {
    return line(
      OrderDoubt.which,
      options: [for (final c in available.take(4)) pickOf(c)],
    );
  }
  final pick = pickOf(found.first);
  final stock = pick.presentation.stock;
  if (pick.quantity > stock) {
    return line(
      OrderDoubt.short,
      pick: pick,
      options: [pick.withQuantity(stock), ..._similar(a, found, inventory)],
    );
  }
  return line(OrderDoubt.none, pick: pick);
}

/// Lo parecido que sí hay: otro tamaño del mismo producto y, luego, otras
/// marcas ("Aceite …"), empezando por el precio más cercano.
List<OrderPick> _similar(
  _Asked a,
  List<(ProductType, Presentation)> wanted,
  List<ProductType> inventory,
) {
  final (type, p) = wanted.first;
  final skip = {for (final c in wanted) c.$2.id};
  final head = _words(type.name).firstOrNull;
  int gap(Presentation x) => (x.priceCents - p.priceCents).abs();
  Presentation? closest(ProductType t) {
    final has =
        t.presentations
            .where((x) => x.stock > 0 && !skip.contains(x.id))
            .toList()
          ..sort((x, y) => gap(x).compareTo(gap(y)));
    return has.firstOrNull;
  }

  OrderPick? of(ProductType t) {
    final x = closest(t);
    if (x == null) return null;
    final (q, ok) = _quantityFor(a, x);
    return OrderPick(t, x, math.min(ok ? q : 1.0, x.stock));
  }

  final others = [
    for (final t in inventory)
      if (t.id != type.id &&
          t.category == type.category &&
          head != null &&
          _words(t.name).firstOrNull == head)
        ?of(t),
  ]..sort((x, y) => gap(x.presentation).compareTo(gap(y.presentation)));
  return [?of(type), ...others].take(3).toList();
}
