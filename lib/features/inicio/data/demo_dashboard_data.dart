import '../../../core/theme/caserito_theme_extensions.dart';
import '../domain/dashboard_summary.dart';

/// DATOS FICTICIOS de demostración. Solo se usan en modo debug.
///
/// No forman parte del catálogo semilla: nombres, cantidades y montos son
/// inventados para ver el diseño y están marcados como "(ficticio)".
const demoDashboard = DashboardSummary(
  storeName: 'Bodega de demostración',
  soldToday: 482.50,
  profitToday: 96.10,
  expensesToday: 35.00,
  salesCount: 37,
  salesDeltaPercent: 12,
  isFictitious: true,
  alerts: [
    StockAlert(
      productName: 'Arroz extra (ficticio)',
      detail: '2.5 kg · mín. 10 kg',
      status: StockStatus.low,
    ),
    StockAlert(
      productName: 'Leche evaporada (ficticio)',
      detail: '0 unid.',
      status: StockStatus.out,
    ),
    StockAlert(
      productName: 'Yogur de fresa 1 L (ficticio)',
      detail: 'Lote L-0142 · 6 unid.',
      status: StockStatus.expiring,
      statusLabel: 'Vence en 3 días',
    ),
  ],
  topProducts: [
    TopProduct(
      name: 'Pan francés (ficticio)',
      quantityLabel: '120 unid.',
      amount: 36.00,
    ),
    TopProduct(
      name: 'Azúcar rubia (ficticio)',
      quantityLabel: '6.5 kg',
      amount: 29.25,
    ),
    TopProduct(
      name: 'Gaseosa 500 ml (ficticio)',
      quantityLabel: '9 unid.',
      amount: 22.50,
    ),
  ],
);
