import 'package:flutter/foundation.dart';

/// Por qué sale mercadería sin venderse. Los textos son amables: ninguno
/// acusa a nadie.
enum OutReason {
  /// La dueña o su familia lo usó o lo consumió.
  propio('Para mi casa', 'Lo usé o lo consumí en casa.'),

  /// Venció o se dañó y ya no se puede vender.
  noVendible('Ya no está para vender', 'Venció o se dañó.'),

  /// El conteo no cuadra: no está en el estante.
  faltante('No está en el estante', 'El conteo no cuadra.'),

  /// El saco o bulto trajo un poco menos de lo que decía.
  peso('Diferencia de peso', 'El saco o bulto trajo un poco menos.'),

  /// El saco o bulto trajo un poco más: se vendió más de lo anotado.
  sobrante('Sobró', 'El saco o bulto trajo un poco más.');

  const OutReason(this.label, this.detail);
  final String label;
  final String detail;

  static OutReason fromName(String name) =>
      values.where((r) => r.name == name).firstOrNull ?? faltante;

  /// Las que se eligen al sacar algo del stock a mano.
  static const manual = [propio, noVendible, faltante];

  /// Las que se eligen al terminar un saco que todavía "debería" tener algo.
  static const closing = [propio, noVendible, faltante, peso];
}

/// Una salida de stock que no es venta. [quantity] es lo que salió; si es
/// negativa, es lo que sobró (entró de más). [costCents] es lo que costó
/// esa mercadería (según sus lotes).
@immutable
class StockOut {
  const StockOut({
    required this.id,
    required this.date,
    required this.presentationId,
    required this.productName,
    required this.unitShort,
    required this.quantity,
    required this.costCents,
    required this.reason,
    this.typeId,
    this.note,
  });

  final String id;
  final DateTime date;
  final String presentationId;
  final String? typeId;
  final String productName;
  final String unitShort;
  final double quantity;
  final int costCents;
  final OutReason reason;
  final String? note;
}
