import 'package:flutter/foundation.dart';

import '../../../core/theme/caserito_theme_extensions.dart';
import '../../reportes/domain/reportes.dart' show DayTotal;

/// Resumen del día para la pantalla de Inicio.
@immutable
class DashboardSummary {
  const DashboardSummary({
    required this.storeName,
    required this.soldToday,
    required this.profitToday,
    required this.expensesToday,
    required this.salesCount,
    required this.salesDeltaPercent,
    required this.alerts,
    required this.topProducts,
    this.week = const [],
    this.isFictitious = false,
  });

  final String storeName;
  final double soldToday;
  final double profitToday;
  final double expensesToday;
  final int salesCount;

  /// Variación de ventas frente a ayer, en % (puede ser negativa). Nula si
  /// ayer no hubo ventas (no hay con qué comparar).
  final double? salesDeltaPercent;

  /// Ventas de los últimos 7 días (el último es hoy), para el gráfico.
  final List<DayTotal> week;
  final List<StockAlert> alerts;
  final List<TopProduct> topProducts;

  /// Datos de demostración (solo modo debug). La interfaz lo indica.
  final bool isFictitious;

  double get averageTicket => salesCount == 0 ? 0 : soldToday / salesCount;
  double get marginPercent =>
      soldToday == 0 ? 0 : profitToday / soldToday * 100;
}

/// Producto que requiere atención (stock bajo, agotado o por vencer).
@immutable
class StockAlert {
  const StockAlert({
    required this.productName,
    required this.detail,
    required this.status,
    this.statusLabel,
  });

  final String productName;
  final String detail;
  final StockStatus status;
  final String? statusLabel;
}

/// Producto entre los más vendidos del día.
@immutable
class TopProduct {
  const TopProduct({
    required this.name,
    required this.quantityLabel,
    required this.amount,
  });

  final String name;
  final String quantityLabel;
  final double amount;
}
