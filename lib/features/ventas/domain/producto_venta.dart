import 'package:flutter/foundation.dart';

import '../../../core/theme/caserito_theme_extensions.dart';

/// Unidad en la que se vende un producto.
///
/// Las de peso o volumen admiten decimales (venta a granel). La unidad de
/// compra y el factor de conversión se modelan en Inventario (Fase C).
enum SaleUnit {
  unidad('unid.', decimals: false),
  kg('kg', decimals: true),
  litro('L', decimals: true),
  metro('m', decimals: true);

  const SaleUnit(this.short, {required this.decimals});

  final String short;

  /// Admite cantidades con decimales (2.5 kg).
  final bool decimals;
}

/// Producto tal como lo necesita la pantalla de venta.
///
/// Los montos se guardan en céntimos (enteros) para que nunca haya errores
/// de redondeo como 0.1 + 0.2 = 0.30000000000000004.
@immutable
class SaleProduct {
  const SaleProduct({
    required this.id,
    required this.name,
    required this.unit,
    required this.priceCents,
    required this.stock,
    this.barcode,
    this.category,
    this.status = StockStatus.normal,
    this.typeId,
  });

  final String id;
  final String name;
  final SaleUnit unit;

  /// Precio por unidad de venta, en céntimos (S/ 4.50 = 450).
  final int priceCents;

  /// Stock disponible en la unidad de venta.
  final double stock;
  final String? barcode;
  final String? category;
  final StockStatus status;

  /// Tipo de producto al que pertenece (para mostrar su foto o
  /// ilustración).
  final String? typeId;

  @override
  bool operator ==(Object other) => other is SaleProduct && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
