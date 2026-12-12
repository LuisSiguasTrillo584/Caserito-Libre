import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/datos_cargados.dart';
import '../../../data/tiendas.dart';
import '../../acceso/presentation/session_controller.dart';
import '../domain/carrito.dart';
import '../domain/producto_venta.dart';
import '../domain/venta.dart';
import 'venta_controller.dart';

/// Historial de ventas con su costo real (para Reportes).
///
/// En memoria hasta la Fase C. En debug arranca con ventas FICTICIAS de
/// los últimos 30 días (costo inventado ≈ 78 % del precio) para que los
/// reportes tengan algo que mostrar; se marcan como ficticias.
class SalesHistoryController extends Notifier<List<Sale>> {
  /// Hay ventas de demostración (para avisar en pantalla y en Excel).
  bool get hasFictitious => state.any((s) => s.id.startsWith('venta-demo'));

  @override
  List<Sale> build() {
    final loaded = ref.read(loadedDataProvider);
    if (loaded != null) return loaded.sales;
    if (!ref.read(demoDataProvider)) return const [];
    return _demo(ref.read(clockProvider)(), ref.read(saleCatalogProvider));
  }

  void add(Sale s) => state = [...state, s];

  void remove(String saleId) => state = [
    for (final s in state)
      if (s.id != saleId) s,
  ];

  static List<Sale> _demo(DateTime now, List<SaleProduct> catalog) {
    if (catalog.isEmpty) return const [];
    final rnd = math.Random(42);
    final sales = <Sale>[];
    var n = 0;
    final today = DateTime(now.year, now.month, now.day);
    for (var d = 29; d >= 0; d--) {
      final day = today.subtract(Duration(days: d));
      // Más movimiento los fines de semana.
      final weekend = day.weekday >= 6;
      final count = (weekend ? 14 : 9) + rnd.nextInt(6);
      for (var i = 0; i < count; i++) {
        final at = day.add(
          Duration(hours: 7 + rnd.nextInt(14), minutes: rnd.nextInt(60)),
        );
        if (at.isAfter(now)) continue;
        var cart = const Cart();
        final lines = 1 + rnd.nextInt(3);
        for (var l = 0; l < lines; l++) {
          final p = catalog[rnd.nextInt(catalog.length)];
          final q = p.unit.decimals
              ? [0.25, 0.5, 1.0][rnd.nextInt(3)]
              : (1 + rnd.nextInt(p.priceCents < 100 ? 8 : 2)).toDouble();
          cart = cart.add(p, q);
        }
        final cost = cart.lines.fold<int>(
          0,
          (s, l) => s + (l.totalCents * 0.78).round(),
        );
        sales.add(
          Sale(
            id: 'venta-demo-${n++}',
            lines: cart.lines,
            totalCents: cart.totalCents,
            createdAt: at,
            receivedCents: rnd.nextInt(10) == 0 ? null : cart.totalCents,
            fiadoCustomerId: rnd.nextInt(12) == 0 ? 'c-rosa' : null,
            costCents: cost,
          ),
        );
      }
    }
    sales.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return sales;
  }
}

final salesHistoryProvider =
    NotifierProvider<SalesHistoryController, List<Sale>>(
      SalesHistoryController.new,
    );
