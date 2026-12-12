import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../acceso/presentation/session_controller.dart';
import '../../compras/presentation/compras_controller.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../inventario/presentation/salidas_controller.dart';
import '../../ventas/presentation/historial_ventas.dart';
import '../domain/reportes.dart';

class ReportPeriodController extends Notifier<ReportPeriod> {
  @override
  ReportPeriod build() => ReportPeriod.semana;
  void set(ReportPeriod p) => state = p;
}

final reportPeriodProvider =
    NotifierProvider<ReportPeriodController, ReportPeriod>(
      ReportPeriodController.new,
    );

/// Resumen del periodo elegido.
final reportProvider = Provider<ReportSummary>(
  (ref) => buildReport(
    period: ref.watch(reportPeriodProvider),
    now: ref.watch(clockProvider)(),
    sales: ref.watch(salesHistoryProvider),
    purchases: ref.watch(purchasesProvider).purchases,
    movements: ref.watch(fiadosProvider).movements,
    stockOuts: ref.watch(stockOutsProvider),
  ),
);

/// Valor del inventario a costo (lotes).
final inventoryValueProvider = Provider<int>(
  (ref) => inventoryValueCents(ref.watch(lotsProvider)),
);
