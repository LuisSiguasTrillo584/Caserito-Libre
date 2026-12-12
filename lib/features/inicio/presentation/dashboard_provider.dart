import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../acceso/presentation/session_controller.dart';
import '../../compras/presentation/compras_controller.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../../ventas/presentation/historial_ventas.dart';
import '../domain/dashboard_summary.dart';
import '../domain/resumen_real.dart';

/// Resumen del día con los datos reales (ventas, compras, fiados e
/// inventario). En modo desarrollo esos datos son los ficticios de
/// demostración y la pantalla lo indica. Nulo si aún no hay ventas.
final dashboardProvider = Provider<DashboardSummary?>(
  (ref) => buildDashboard(
    now: ref.watch(clockProvider)(),
    sales: ref.watch(salesHistoryProvider),
    purchases: ref.watch(purchasesProvider).purchases,
    movements: ref.watch(fiadosProvider).movements,
    products: ref.watch(inventoryProvider),
  ),
);
