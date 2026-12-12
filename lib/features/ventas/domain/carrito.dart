import 'package:flutter/foundation.dart';

import 'producto_venta.dart';

/// Redondea una cantidad a 3 decimales (gramos) para evitar arrastrar
/// errores de coma flotante.
double roundQty(double q) => (q * 1000).round() / 1000;

/// Línea del carrito: un producto y su cantidad.
@immutable
class CartLine {
  const CartLine({required this.product, required this.quantity});

  final SaleProduct product;
  final double quantity;

  /// Importe de la línea en céntimos, redondeado al céntimo.
  int get totalCents => (product.priceCents * quantity).round();

  /// La cantidad pedida supera el stock registrado.
  bool get exceedsStock => quantity > product.stock + 1e-9;

  CartLine copyWith({double? quantity}) =>
      CartLine(product: product, quantity: quantity ?? this.quantity);
}

/// Carrito de una venta. Inmutable: cada cambio devuelve uno nuevo.
@immutable
class Cart {
  const Cart([this.lines = const []]);

  final List<CartLine> lines;

  bool get isEmpty => lines.isEmpty;
  int get totalCents => lines.fold(0, (sum, l) => sum + l.totalCents);

  /// Cantidad de productos distintos.
  int get itemCount => lines.length;

  CartLine? lineFor(SaleProduct p) {
    for (final l in lines) {
      if (l.product == p) return l;
    }
    return null;
  }

  /// Suma [quantity] al producto (lo agrega al final si no estaba).
  Cart add(SaleProduct p, [double quantity = 1]) {
    if (quantity <= 0) return this;
    final existing = lineFor(p);
    if (existing == null) {
      return Cart([
        ...lines,
        CartLine(product: p, quantity: roundQty(quantity)),
      ]);
    }
    return setQuantity(p, existing.quantity + quantity);
  }

  /// Fija la cantidad. Cero o menos quita la línea. Si el producto no admite
  /// decimales, se redondea al entero más cercano (mínimo 1).
  Cart setQuantity(SaleProduct p, double quantity) {
    var q = roundQty(quantity);
    if (!p.unit.decimals && q > 0) q = q.roundToDouble().clamp(1, 1e9);
    if (q <= 0) return remove(p);
    if (lineFor(p) == null) {
      return Cart([...lines, CartLine(product: p, quantity: q)]);
    }
    return Cart([
      for (final l in lines)
        if (l.product == p) l.copyWith(quantity: q) else l,
    ]);
  }

  Cart remove(SaleProduct p) => Cart([
    for (final l in lines)
      if (l.product != p) l,
  ]);
}

/// Vuelto en céntimos. Nulo si lo recibido no alcanza.
int? changeCents({required int totalCents, required int receivedCents}) {
  final change = receivedCents - totalCents;
  return change < 0 ? null : change;
}

/// Billetes y montos sugeridos para cobrar rápido: el monto exacto y los
/// billetes peruanos que lo cubren (10, 20, 50, 100, 200).
List<int> suggestedCashCents(int totalCents) {
  const bills = [1000, 2000, 5000, 10000, 20000];
  final result = <int>[totalCents];
  for (final b in bills) {
    if (b > totalCents && result.length < 4) result.add(b);
  }
  return result;
}
