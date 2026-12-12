import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/texto.dart';
import '../../../core/formatting/soles.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../compras/domain/compra.dart';
import '../../compras/presentation/compras_controller.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../data/demo_catalogo_venta.dart';
import '../domain/carrito.dart';
import '../domain/producto_venta.dart';
import '../domain/venta.dart';
import 'historial_ventas.dart';

/// Productos disponibles para vender: cada presentación del inventario.
/// Una sola fuente de verdad: lo que se registra en Inventario aparece en
/// la venta.
final saleCatalogProvider = Provider<List<SaleProduct>>((ref) {
  final now = ref.watch(clockProvider)();
  return [
    for (final t in ref.watch(inventoryProvider)) ...t.toSaleProducts(now),
  ];
});

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => InMemorySalesRepository(),
);

/// Texto escrito en el buscador de la venta.
class SaleQueryController extends Notifier<String> {
  @override
  String build() => '';
  void set(String q) => state = q;
  void clear() => state = '';
}

final saleQueryProvider = NotifierProvider<SaleQueryController, String>(
  SaleQueryController.new,
);

/// Resultado de la búsqueda (sin tildes ni mayúsculas, por nombre, categoría
/// o código). Sin texto, muestra todo el catálogo.
final saleResultsProvider = Provider<List<SaleProduct>>((ref) {
  final all = ref.watch(saleCatalogProvider);
  final q = normalizeForSearch(ref.watch(saleQueryProvider));
  if (q.isEmpty) return all;
  final words = q.split(RegExp(r'\s+'));
  return [
    for (final p in all)
      if (p.barcode == q ||
          words.every(
            (w) =>
                normalizeForSearch(p.name).contains(w) ||
                normalizeForSearch(p.category ?? '').contains(w),
          ))
        p,
  ];
});

/// Carrito de la venta en curso.
class SaleController extends Notifier<Cart> {
  /// Última venta registrada (para "Deshacer").
  Sale? lastSale;
  Cart? _cartBeforeLastSale;

  // Solo para capturas en desarrollo: --dart-define=CASERITO_DEMO_CARRITO=true
  // precarga 3 productos ficticios. En lanzamiento no tiene efecto.
  static const _demoCarrito = bool.fromEnvironment('CASERITO_DEMO_CARRITO');

  @override
  Cart build() {
    if (!(kDebugMode && _demoCarrito)) return const Cart();
    final byId = {for (final p in ref.read(saleCatalogProvider)) p.id: p};
    var cart = const Cart();
    for (final (id, q) in [
      ('f-pan', 4.0),
      ('f-gaseosa', 1.0),
      ('f-azucar', 0.5),
    ]) {
      final p = byId[id];
      if (p != null) cart = cart.add(p, q);
    }
    return cart;
  }

  void add(SaleProduct p, [double quantity = 1]) =>
      state = state.add(p, quantity);

  void setQuantity(SaleProduct p, double quantity) =>
      state = state.setQuantity(p, quantity);

  void remove(SaleProduct p) => state = state.remove(p);

  void clear() => state = const Cart();

  /// Busca por código de barras exacto (lector USB o Bluetooth, que escribe
  /// el código y presiona Enter). Devuelve el producto si lo agregó.
  SaleProduct? addByBarcode(String code) {
    final c = code.trim();
    for (final p in ref.read(saleCatalogProvider)) {
      if (p.barcode == c) {
        add(p);
        return p;
      }
    }
    return null;
  }

  /// Registra la venta y deja el carrito vacío para la siguiente.
  Future<Sale?> checkout({int? receivedCents, String? fiadoCustomerId}) async {
    if (state.isEmpty) return null;
    final cart = state;
    final sale = await registerCart(
      cart,
      receivedCents: receivedCents,
      fiadoCustomerId: fiadoCustomerId,
    );
    lastSale = sale;
    _cartBeforeLastSale = cart;
    state = const Cart();
    return sale;
  }

  /// Registra la venta de un carrito cualquiera, sin tocar la venta en
  /// curso (por ejemplo, al entregar un encargo).
  Future<Sale> registerCart(
    Cart cart, {
    int? receivedCents,
    String? fiadoCustomerId,
  }) async {
    final sale = await ref
        .read(salesRepositoryProvider)
        .register(
          cart,
          receivedCents: receivedCents,
          fiadoCustomerId: fiadoCustomerId,
        );
    // Descuenta del inventario y saca de los lotes en orden FEFO (primero
    // lo que vence antes). El costo de lo vendido sale de esos lotes.
    final inv = ref.read(inventoryProvider.notifier);
    final lots = ref.read(lotsProvider.notifier);
    var cost = 0;
    var uncosted = 0;
    final takes = <String, List<LotTake>>{};
    for (final l in cart.lines) {
      inv.adjustStock(l.product.id, -l.quantity);
      final plan = lots.consume(l.product.id, l.quantity);
      takes[l.product.id] = plan.takes;
      cost += plan.takes.fold(0, (s, t) => s + t.costCents);
      if (plan.missing > 0) uncosted++;
    }
    // Fiado: se anota en el cuaderno del cliente.
    if (fiadoCustomerId != null) {
      ref
          .read(fiadosProvider.notifier)
          .addFiado(
            fiadoCustomerId,
            sale.totalCents,
            detail: _detailOf(cart),
            saleId: sale.id,
          );
    }
    final costed = sale.withCost(
      costCents: cost,
      uncostedLines: uncosted,
      lotTakes: takes,
    );
    ref.read(salesHistoryProvider.notifier).add(costed);
    return costed;
  }

  /// Anula una venta: devuelve stock y lotes, y quita su fiado si lo hubo.
  Future<void> reverseSale(Sale sale) async {
    await ref.read(salesRepositoryProvider).undo(sale.id);
    final inv = ref.read(inventoryProvider.notifier);
    final lots = ref.read(lotsProvider.notifier);
    for (final l in sale.lines) {
      inv.adjustStock(l.product.id, l.quantity);
      lots.restore(l.product.id, sale.lotTakes[l.product.id] ?? const []);
    }
    if (sale.fiadoCustomerId != null) {
      ref.read(fiadosProvider.notifier).removeBySale(sale.id);
    }
    ref.read(salesHistoryProvider.notifier).remove(sale.id);
  }

  /// Anula la última venta y devuelve sus productos al carrito.
  Future<void> undoLast() async {
    final sale = lastSale;
    if (sale == null) return;
    await reverseSale(sale);
    state = _cartBeforeLastSale ?? const Cart();
    lastSale = null;
    _cartBeforeLastSale = null;
  }
}

/// "4 × Pan francés, 1 × Gaseosa 500 ml" (para el cuaderno de fiados).
String _detailOf(Cart cart) {
  final parts = [
    for (final l in cart.lines)
      '${formatQuantity(l.quantity)}${l.product.unit.decimals ? ' ${l.product.unit.short}' : ' ×'} '
          '${l.product.name.replaceAll(' (ficticio)', '')}',
  ];
  final text = parts.join(', ');
  return text.length > 140 ? '${text.substring(0, 137)}…' : text;
}

final saleControllerProvider = NotifierProvider<SaleController, Cart>(
  SaleController.new,
);
