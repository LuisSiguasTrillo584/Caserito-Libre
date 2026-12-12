import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/formatting/soles.dart';
import '../../inventario/domain/producto.dart';

/// Un renglón de la lista de compras.
///
/// Puede venir sugerido por el inventario (stock bajo o agotado) o
/// agregarlo la dueña: ligado a un producto o como texto libre ("bolsas").
@immutable
class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitShort,
    this.presentationId,
    this.typeId,
    this.suggested = false,
    this.checked = false,
    this.note,
  });

  final String id;
  final String name;

  /// Cantidad a comprar (en la unidad de venta del producto).
  final double quantity;
  final String unitShort;

  /// Presentación del inventario (nula si es texto libre).
  final String? presentationId;
  final String? typeId;

  /// Lo agregó la app porque el stock está bajo o agotado.
  final bool suggested;

  /// Ya se compró.
  final bool checked;
  final String? note;

  ShoppingItem copyWith({double? quantity, bool? checked, String? note}) =>
      ShoppingItem(
        id: id,
        name: name,
        quantity: quantity ?? this.quantity,
        unitShort: unitShort,
        presentationId: presentationId,
        typeId: typeId,
        suggested: suggested,
        checked: checked ?? this.checked,
        note: note ?? this.note,
      );
}

/// Cuánto conviene comprar para volver a un stock cómodo: el doble del
/// mínimo menos lo que queda. Por unidad se redondea hacia arriba; a granel,
/// al medio kilo (o litro) hacia arriba. Nunca menos de 1.
double suggestedQuantity(Presentation p) {
  final target = math.max(p.minStock * 2, 1.0);
  final need = math.max(target - p.stock, 1.0);
  return p.unit.decimals ? (need * 2).ceilToDouble() / 2 : need.ceilToDouble();
}

/// Texto de la lista para compartir (WhatsApp, notas): lo pendiente primero.
String shoppingListText(List<ShoppingItem> items) {
  final pending = items.where((i) => !i.checked).toList();
  if (pending.isEmpty) return 'Lista de compras: no falta nada.';
  final lines = [
    'Lista de compras (${pending.length}):',
    for (final i in pending)
      '• ${i.name} — ${formatQuantity(i.quantity)} ${i.unitShort}'
          '${i.note != null && i.note!.isNotEmpty ? ' (${i.note})' : ''}',
  ];
  return lines.join('\n');
}
