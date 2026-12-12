import 'package:flutter/foundation.dart';

import '../../../core/formatting/soles.dart';

/// Lote: una entrada de mercadería de una presentación, con su costo y su
/// vencimiento. La venta sale primero del lote que vence antes (FEFO).
@immutable
class Lot {
  const Lot({
    required this.id,
    required this.presentationId,
    required this.quantity,
    required this.remaining,
    required this.unitCostCents,
    required this.receivedAt,
    this.expiry,
    this.purchaseId,
    this.tolerance,
  });

  final String id;
  final String presentationId;

  /// Cantidad que entró (en la unidad de venta: kg, unid., L).
  final double quantity;

  /// Lo que queda de este lote.
  final double remaining;

  /// Costo por unidad de venta, en céntimos (lo que costó 1 kg, 1 unid.).
  final int unitCostCents;
  final DateTime receivedAt;
  final DateTime? expiry;
  final String? purchaseId;

  /// Saco o bulto de peso aproximado: cuánto puede traer de más o de menos.
  final double? tolerance;

  Lot copyWith({double? remaining}) => Lot(
    id: id,
    presentationId: presentationId,
    quantity: quantity,
    remaining: remaining ?? this.remaining,
    unitCostCents: unitCostCents,
    receivedAt: receivedAt,
    expiry: expiry,
    purchaseId: purchaseId,
    tolerance: tolerance,
  );
}

/// Orden FEFO (lo primero que vence, sale primero). Sin vencimiento van al
/// final; a igual vencimiento, sale primero lo que llegó antes.
List<Lot> fefoOrder(Iterable<Lot> lots) {
  final list = [...lots];
  list.sort((a, b) {
    final ea = a.expiry, eb = b.expiry;
    if (ea != null && eb != null && ea != eb) return ea.compareTo(eb);
    if (ea != null && eb == null) return -1;
    if (ea == null && eb != null) return 1;
    return a.receivedAt.compareTo(b.receivedAt);
  });
  return list;
}

/// Cuánto se sacó de un lote en una venta (para calcular el costo y para
/// devolverlo si se deshace la venta).
@immutable
class LotTake {
  const LotTake(this.lotId, this.quantity, this.unitCostCents);
  final String lotId;
  final double quantity;
  final int unitCostCents;

  int get costCents => (quantity * unitCostCents).round();
}

/// Plan de salida FEFO para vender [quantity] de una presentación.
/// [missing] es lo que no tiene lote registrado (stock anterior sin costo).
({List<LotTake> takes, double missing}) planFefo(
  Iterable<Lot> lots,
  String presentationId,
  double quantity,
) {
  var left = quantity;
  final takes = <LotTake>[];
  for (final lot in fefoOrder(
    lots.where((l) => l.presentationId == presentationId && l.remaining > 0),
  )) {
    if (left <= 1e-9) break;
    final take = left < lot.remaining ? left : lot.remaining;
    takes.add(LotTake(lot.id, _r(take), lot.unitCostCents));
    left -= take;
  }
  return (takes: takes, missing: left <= 1e-9 ? 0 : _r(left));
}

double _r(double q) => (q * 1000).round() / 1000;

/// Costo promedio ponderado de lo que queda (céntimos por unidad de venta).
int? averageCostCents(Iterable<Lot> lots, String presentationId) {
  var qty = 0.0;
  var cost = 0.0;
  for (final l in lots) {
    if (l.presentationId != presentationId || l.remaining <= 0) continue;
    qty += l.remaining;
    cost += l.remaining * l.unitCostCents;
  }
  return qty <= 0 ? null : (cost / qty).round();
}

/// Cuánto puede variar lo que queda (± en la unidad de venta): la suma del
/// "más o menos" de los sacos o bultos que todavía tienen mercadería.
double openTolerance(Iterable<Lot> lots, String presentationId) {
  var t = 0.0;
  for (final l in lots) {
    if (l.presentationId != presentationId || l.remaining <= 0) continue;
    t += l.tolerance ?? 0;
  }
  return (t * 1000).round() / 1000;
}

/// Margen sobre el precio de venta, en %: (precio − costo) / precio.
double marginPercent(int unitCostCents, int priceCents) =>
    priceCents <= 0 ? 0 : (priceCents - unitCostCents) / priceCents * 100;

/// Un renglón de compra, tal como se compró.
///
/// Ejemplo: 2 sacos de 50 kg por S/ 380 → 100 kg a S/ 3.80 el kg.
@immutable
class PurchaseLine {
  const PurchaseLine({
    required this.presentationId,
    required this.productName,
    required this.purchaseUnit,
    required this.factor,
    required this.purchaseQuantity,
    required this.totalCostCents,
    required this.saleUnitShort,
    this.expiry,
    this.tolerancePerUnit,
  });

  final String presentationId;
  final String productName;

  /// Cómo se compró: "kg", "unid." o un bulto ("Saco", "Caja").
  final String purchaseUnit;

  /// Unidades de venta que trae cada unidad de compra (saco = 50 kg).
  /// Es 1 si se compró en la misma unidad en que se vende.
  final double factor;
  final double purchaseQuantity;
  final int totalCostCents;
  final String saleUnitShort;
  final DateTime? expiry;

  /// "Más o menos" de cada bulto, en la unidad de venta (saco de 50 kg
  /// ± 1 kg). Nulo si el peso es exacto.
  final double? tolerancePerUnit;

  /// "Más o menos" de toda la línea (± 1 kg por saco × 3 sacos = ± 3 kg).
  double? get tolerance {
    final t = tolerancePerUnit;
    if (t == null || t <= 0) return null;
    return _r(t * purchaseQuantity);
  }

  /// Lo que entra al stock, en la unidad de venta.
  double get saleQuantity => _r(purchaseQuantity * factor);

  /// Costo por unidad de venta (lo que se usa para la ganancia).
  int get unitCostCents =>
      saleQuantity <= 0 ? 0 : (totalCostCents / saleQuantity).round();
}

/// Una compra: a quién, cuándo y qué se trajo.
@immutable
class Purchase {
  const Purchase({
    required this.id,
    required this.date,
    required this.lines,
    this.supplier,
  });

  final String id;
  final DateTime date;
  final String? supplier;
  final List<PurchaseLine> lines;

  int get totalCents => lines.fold(0, (s, l) => s + l.totalCostCents);
}

/// Cómo se compró la última vez (para proponerlo la próxima).
@immutable
class PurchaseUnitMemory {
  const PurchaseUnitMemory(this.unit, this.factor);
  final String unit;
  final double factor;
}

/// Revisa una compra antes de registrarla. Devuelve los problemas en
/// palabras simples (vacía si está bien).
List<String> validatePurchase(Purchase p, DateTime now) {
  final errors = <String>[];
  if (p.lines.isEmpty) errors.add('Agrega al menos un producto comprado.');
  for (final (i, l) in p.lines.indexed) {
    final n = p.lines.length > 1 ? ' (renglón ${i + 1})' : '';
    if (l.purchaseQuantity <= 0) errors.add('Falta la cantidad comprada$n.');
    if (l.factor <= 0) {
      errors.add('Indica cuánto trae cada ${l.purchaseUnit.toLowerCase()}$n.');
    }
    if (l.totalCostCents <= 0) errors.add('Falta cuánto pagaste$n.');
    final tol = l.tolerancePerUnit;
    if (tol != null && l.factor > 0 && tol >= l.factor / 2) {
      errors.add(
        'El "más o menos" es muy grande para un '
        '${l.purchaseUnit.toLowerCase()} de ${formatQuantity(l.factor)} '
        '${l.saleUnitShort}$n.',
      );
    }
    final e = l.expiry;
    if (e != null && e.isBefore(DateTime(now.year, now.month, now.day))) {
      errors.add('La fecha de vencimiento ya pasó$n.');
    }
  }
  return errors;
}

/// Lee una fecha escrita como en el empaque: "15/03/27" o "15/03/2027".
DateTime? parseExpiry(String raw) {
  final m = RegExp(r'^(\d{1,2})[/\-.](\d{1,2})[/\-.](\d{2}|\d{4})$')
      .firstMatch(raw.trim());
  if (m == null) return null;
  final d = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  var y = int.parse(m.group(3)!);
  if (y < 100) y += 2000;
  if (mo < 1 || mo > 12 || d < 1) return null;
  final date = DateTime(y, mo, d);
  // Rechaza fechas imposibles como 31/02.
  if (date.month != mo || date.day != d) return null;
  return date;
}

/// "15/03/2027".
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
