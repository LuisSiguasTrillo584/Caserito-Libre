import '../../../core/formatting/soles.dart';
import '../../../core/theme/caserito_theme_extensions.dart';
import '../../compras/domain/compra.dart';
import '../../fiados/domain/fiado.dart';
import '../../inventario/domain/producto.dart';
import '../../reportes/domain/reportes.dart';
import '../../ventas/domain/venta.dart';
import 'dashboard_summary.dart';

/// Resumen del día con los datos reales de la bodega (ventas, compras,
/// fiados e inventario). Nulo si todavía no hay ninguna venta.
DashboardSummary? buildDashboard({
  required DateTime now,
  required List<Sale> sales,
  required List<Purchase> purchases,
  required List<CreditMovement> movements,
  required List<ProductType> products,
  String storeName = 'Mi bodega',
}) {
  if (sales.isEmpty) return null;
  ReportSummary report(ReportPeriod p) => buildReport(
    period: p,
    now: now,
    sales: sales,
    purchases: purchases,
    movements: movements,
  );
  final today = report(ReportPeriod.hoy);
  final yesterday = report(ReportPeriod.ayer);
  final week = report(ReportPeriod.semana);

  final double? delta = yesterday.revenueCents == 0
      ? null
      : (today.revenueCents - yesterday.revenueCents) /
            yesterday.revenueCents *
            100;

  return DashboardSummary(
    storeName: storeName,
    soldToday: today.revenueCents / 100,
    profitToday: today.profitCents / 100,
    expensesToday: today.purchasesCents / 100,
    salesCount: today.salesCount,
    salesDeltaPercent: delta,
    week: week.byDay,
    alerts: stockAlerts(products, now),
    topProducts: [
      for (final p in today.topProducts.take(5))
        TopProduct(
          name: p.name,
          quantityLabel: '${formatQuantity(p.quantity)} ${p.unitShort}',
          amount: p.revenueCents / 100,
        ),
    ],
    isFictitious: sales.any((s) => s.id.startsWith('venta-demo')),
  );
}

/// Productos que necesitan atención: agotados, por vencer y con stock bajo
/// (en ese orden), como máximo [limit].
List<StockAlert> stockAlerts(
  List<ProductType> products,
  DateTime now, {
  int limit = 5,
}) {
  final out = <StockAlert>[];
  final expiring = <StockAlert>[];
  final low = <StockAlert>[];
  for (final t in products) {
    for (final p in t.presentations) {
      final name = t.presentations.length > 1
          ? '${t.displayName} ${p.label}'
          : t.displayName;
      final stock = '${formatQuantity(p.stock)} ${p.unit.short}';
      switch (t.statusOf(p, now)) {
        case StockStatus.out:
          out.add(
            StockAlert(
              productName: name,
              detail: stock,
              status: StockStatus.out,
            ),
          );
        case StockStatus.expiring:
          final days = p.nearestExpiry!
              .difference(DateTime(now.year, now.month, now.day))
              .inDays;
          expiring.add(
            StockAlert(
              productName: name,
              detail: stock,
              status: StockStatus.expiring,
              statusLabel: days < 0
                  ? 'Vencido'
                  : days == 0
                  ? 'Vence hoy'
                  : days == 1
                  ? 'Vence mañana'
                  : 'Vence en $days días',
            ),
          );
        case StockStatus.low:
          low.add(
            StockAlert(
              productName: name,
              detail:
                  '$stock · mín. ${formatQuantity(p.minStock)} ${p.unit.short}',
              status: StockStatus.low,
            ),
          );
        case StockStatus.normal:
          break;
      }
    }
  }
  return [...out, ...expiring, ...low].take(limit).toList();
}
