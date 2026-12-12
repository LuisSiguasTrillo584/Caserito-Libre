import '../domain/carrito.dart';
import '../domain/venta.dart';

/// Repositorio en memoria (solo debug): guarda las ventas mientras la app
/// está abierta. Se reemplaza por la base de datos en la Fase C.
class InMemorySalesRepository implements SalesRepository {
  final List<Sale> sales = [];
  var _seq = 0;

  @override
  Future<Sale> register(
    Cart cart, {
    int? receivedCents,
    String? fiadoCustomerId,
  }) async {
    final sale = Sale(
      id: 'demo-${++_seq}',
      lines: cart.lines,
      totalCents: cart.totalCents,
      createdAt: DateTime.now(),
      receivedCents: receivedCents,
      fiadoCustomerId: fiadoCustomerId,
    );
    sales.add(sale);
    return sale;
  }

  @override
  Future<void> undo(String saleId) async =>
      sales.removeWhere((s) => s.id == saleId);
}
