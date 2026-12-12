import 'package:flutter/foundation.dart';

import '../../compras/domain/compra.dart';
import 'carrito.dart';

/// Venta registrada.
@immutable
class Sale {
  const Sale({
    required this.id,
    required this.lines,
    required this.totalCents,
    required this.createdAt,
    this.receivedCents,
    this.fiadoCustomerId,
    this.costCents = 0,
    this.uncostedLines = 0,
    this.lotTakes = const {},
  });

  final String id;
  final List<CartLine> lines;
  final int totalCents;
  final DateTime createdAt;

  /// Efectivo recibido (para calcular el vuelto). Nulo si fue exacto.
  final int? receivedCents;

  /// Si se fió, a qué cliente.
  final String? fiadoCustomerId;

  /// Costo de lo vendido según los lotes (salida FEFO), en céntimos.
  final int costCents;

  /// Líneas con mercadería sin lote registrado (sin costo conocido).
  final int uncostedLines;

  /// Qué se sacó de cada lote, por presentación (para deshacer).
  final Map<String, List<LotTake>> lotTakes;

  /// Ganancia conocida (si hay líneas sin costo, es parcial).
  int get profitCents => totalCents - costCents;

  Sale withCost({
    required int costCents,
    required int uncostedLines,
    required Map<String, List<LotTake>> lotTakes,
  }) => Sale(
    id: id,
    lines: lines,
    totalCents: totalCents,
    createdAt: createdAt,
    receivedCents: receivedCents,
    fiadoCustomerId: fiadoCustomerId,
    costCents: costCents,
    uncostedLines: uncostedLines,
    lotTakes: lotTakes,
  );
}

/// Dónde se guardan las ventas.
///
/// La implementación real (Fase C, Drift/SQLite) descontará el stock por lote
/// con salida FEFO y calculará el costo de lo vendido desde el lote.
abstract interface class SalesRepository {
  Future<Sale> register(
    Cart cart, {
    int? receivedCents,
    String? fiadoCustomerId,
  });

  /// Anula una venta recién registrada (botón "Deshacer").
  Future<void> undo(String saleId);
}
