import 'package:flutter/foundation.dart';

import '../../compras/domain/compra.dart';
import '../../fiados/domain/fiado.dart';
import '../../inventario/domain/salida.dart';
import '../../ventas/domain/venta.dart';

/// Periodo del reporte.
enum ReportPeriod {
  hoy('Hoy'),
  ayer('Ayer'),
  semana('7 días'),
  mes('Este mes'),
  todo('Todo');

  const ReportPeriod(this.label);
  final String label;

  /// Rango [desde, hasta) del periodo.
  (DateTime, DateTime) rangeAt(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    return switch (this) {
      ReportPeriod.hoy => (today, tomorrow),
      ReportPeriod.ayer => (today.subtract(const Duration(days: 1)), today),
      ReportPeriod.semana => (
        today.subtract(const Duration(days: 6)),
        tomorrow,
      ),
      ReportPeriod.mes => (DateTime(now.year, now.month), tomorrow),
      ReportPeriod.todo => (DateTime(2000), tomorrow),
    };
  }
}

/// Un día del gráfico.
@immutable
class DayTotal {
  const DayTotal(this.day, this.revenueCents, this.profitCents, this.count);
  final DateTime day;
  final int revenueCents;
  final int profitCents;
  final int count;
}

/// Un producto en el ranking.
@immutable
class ProductTotal {
  const ProductTotal({
    required this.name,
    required this.unitShort,
    required this.quantity,
    required this.revenueCents,
    required this.profitCents,
  });
  final String name;
  final String unitShort;
  final double quantity;
  final int revenueCents;
  final int profitCents;
}

/// Todo lo que muestra la pantalla de Reportes (y la hoja Resumen).
@immutable
class ReportSummary {
  const ReportSummary({
    required this.period,
    required this.from,
    required this.to,
    required this.sales,
    required this.revenueCents,
    required this.costCents,
    required this.cashSalesCents,
    required this.creditSalesCents,
    required this.abonosCents,
    required this.purchasesCents,
    required this.uncostedSales,
    required this.byDay,
    required this.topProducts,
    required this.byCategory,
    this.homeUseCents = 0,
    this.shrinkCents = 0,
  });

  final ReportPeriod period;
  final DateTime from;
  final DateTime to;
  final List<Sale> sales;
  final int revenueCents;
  final int costCents;

  /// Vendido al contado (entró a la caja).
  final int cashSalesCents;

  /// Vendido fiado (no entró a la caja).
  final int creditSalesCents;

  /// Abonos de fiados cobrados en el periodo (entraron a la caja).
  final int abonosCents;

  /// Compras pagadas en el periodo (salieron de la caja).
  final int purchasesCents;

  /// Ventas con mercadería sin lote (sin costo conocido).
  final int uncostedSales;
  final List<DayTotal> byDay;
  final List<ProductTotal> topProducts;
  final List<(String category, int revenueCents)> byCategory;

  /// Lo que se llevó la casa, a costo (consumo propio).
  final int homeUseCents;

  /// Lo que salió sin venderse por otros motivos (ya no estaba para
  /// vender, no apareció o faltó peso), a costo.
  final int shrinkCents;

  int get salesCount => sales.length;
  int get profitCents => revenueCents - costCents;
  double get marginPercent =>
      revenueCents == 0 ? 0 : profitCents / revenueCents * 100;
  int get averageTicketCents =>
      salesCount == 0 ? 0 : (revenueCents / salesCount).round();

  /// Lo que entró a la caja menos lo que salió (sin gastos todavía).
  int get cashNetCents => cashSalesCents + abonosCents - purchasesCents;
}

bool _inRange(DateTime d, DateTime from, DateTime to) =>
    !d.isBefore(from) && d.isBefore(to);

/// Calcula el resumen de un periodo.
ReportSummary buildReport({
  required ReportPeriod period,
  required DateTime now,
  required List<Sale> sales,
  required List<Purchase> purchases,
  required List<CreditMovement> movements,
  List<StockOut> stockOuts = const [],
}) {
  final (from, to) = period.rangeAt(now);
  final inPeriod = [
    for (final s in sales)
      if (_inRange(s.createdAt, from, to)) s,
  ];

  var revenue = 0, cost = 0, cash = 0, credit = 0, uncosted = 0;
  final byDay = <DateTime, (int, int, int)>{};
  final byProduct = <String, (String, String, double, int, int)>{};
  final byCategory = <String, int>{};

  for (final s in inPeriod) {
    revenue += s.totalCents;
    cost += s.costCents;
    if (s.fiadoCustomerId != null) {
      credit += s.totalCents;
    } else {
      cash += s.totalCents;
    }
    if (s.uncostedLines > 0) uncosted++;
    final day = DateTime(s.createdAt.year, s.createdAt.month, s.createdAt.day);
    final (r, p, c) = byDay[day] ?? (0, 0, 0);
    byDay[day] = (r + s.totalCents, p + s.profitCents, c + 1);

    // El costo de la venta se reparte entre sus líneas según su importe.
    for (final l in s.lines) {
      final share = s.totalCents == 0 ? 0.0 : l.totalCents / s.totalCents;
      final lineCost = (s.costCents * share).round();
      final key = l.product.id;
      final prev =
          byProduct[key] ??
          (
            l.product.name.replaceAll(' (ficticio)', ''),
            l.product.unit.short,
            0.0,
            0,
            0,
          );
      byProduct[key] = (
        prev.$1,
        prev.$2,
        prev.$3 + l.quantity,
        prev.$4 + l.totalCents,
        prev.$5 + l.totalCents - lineCost,
      );
      final cat = l.product.category ?? 'Sin categoría';
      byCategory[cat] = (byCategory[cat] ?? 0) + l.totalCents;
    }
  }

  // Días del gráfico: todos los del periodo (con cero si no hubo ventas),
  // como máximo los últimos 31.
  final days = <DayTotal>[];
  final lastDay = to.subtract(const Duration(days: 1));
  final firstDay = period == ReportPeriod.todo && byDay.isNotEmpty
      ? byDay.keys.reduce((a, b) => a.isBefore(b) ? a : b)
      : from;
  for (
    var d = DateTime(lastDay.year, lastDay.month, lastDay.day);
    !d.isBefore(firstDay) && days.length < 31;
    d = DateTime(d.year, d.month, d.day - 1)
  ) {
    final (r, p, c) = byDay[d] ?? (0, 0, 0);
    days.add(DayTotal(d, r, p, c));
  }

  final abonos = [
    for (final m in movements)
      if (m.kind == MovementKind.abono && _inRange(m.date, from, to))
        m.amountCents,
  ].fold(0, (a, b) => a + b);
  final bought = [
    for (final p in purchases)
      if (_inRange(p.date, from, to)) p.totalCents,
  ].fold(0, (a, b) => a + b);

  var homeUse = 0, shrink = 0;
  for (final o in stockOuts) {
    if (!_inRange(o.date, from, to)) continue;
    switch (o.reason) {
      case OutReason.propio:
        homeUse += o.costCents;
      case OutReason.sobrante:
        break;
      case OutReason.noVendible || OutReason.faltante || OutReason.peso:
        shrink += o.costCents;
    }
  }

  final top = [
    for (final v in byProduct.values)
      ProductTotal(
        name: v.$1,
        unitShort: v.$2,
        quantity: v.$3,
        revenueCents: v.$4,
        profitCents: v.$5,
      ),
  ]..sort((a, b) => b.revenueCents.compareTo(a.revenueCents));

  final cats = byCategory.entries.map((e) => (e.key, e.value)).toList()
    ..sort((a, b) => b.$2.compareTo(a.$2));

  return ReportSummary(
    period: period,
    from: from,
    to: to,
    sales: inPeriod,
    revenueCents: revenue,
    costCents: cost,
    cashSalesCents: cash,
    creditSalesCents: credit,
    abonosCents: abonos,
    purchasesCents: bought,
    uncostedSales: uncosted,
    homeUseCents: homeUse,
    shrinkCents: shrink,
    byDay: days.reversed.toList(),
    topProducts: top,
    byCategory: cats,
  );
}

/// Valor del inventario a costo (lo que costó lo que queda en los lotes).
int inventoryValueCents(Iterable<Lot> lots) =>
    lots.fold(0, (s, l) => s + (l.remaining * l.unitCostCents).round());
