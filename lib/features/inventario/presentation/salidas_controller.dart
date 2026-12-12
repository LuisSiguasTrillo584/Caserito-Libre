import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/datos_cargados.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../compras/domain/compra.dart';
import '../../compras/presentation/compras_controller.dart';
import '../domain/salida.dart';
import 'inventario_controller.dart';

/// Lo necesario para deshacer una salida: qué se sacó de cada lote.
class StockOutReceipt {
  const StockOutReceipt(this.out, this.takes);
  final StockOut out;
  final List<LotTake> takes;
}

/// Lo necesario para deshacer "Se acabó": la salida anotada (si hubo) y lo
/// que tenían los lotes que se cerraron.
class CloseReceipt {
  const CloseReceipt(this.presentationId, this.out, this.takes);
  final String presentationId;
  final StockOutReceipt? out;
  final List<LotTake> takes;
}

/// Salidas de mercadería que no son ventas: consumo de la casa, lo que ya
/// no está para vender, diferencias de conteo o de peso.
class StockOutsController extends Notifier<List<StockOut>> {
  @override
  List<StockOut> build() => ref.read(loadedDataProvider)?.stockOuts ?? const [];

  /// Saca [quantity] del stock (de los lotes que vencen primero) y lo
  /// anota con su motivo y lo que costó. Devuelve el recibo para deshacer,
  /// o nulo si la presentación no existe o la cantidad no es positiva.
  StockOutReceipt? register({
    required String presentationId,
    required double quantity,
    required OutReason reason,
    String? note,
  }) {
    if (quantity <= 0) return null;
    final found = ref
        .read(inventoryProvider.notifier)
        .findPresentation(presentationId);
    if (found == null) return null;
    final (type, p) = found;
    final lots = ref.read(lotsProvider.notifier);
    final avg = averageCostCents(ref.read(lotsProvider), presentationId);
    final plan = lots.consume(presentationId, quantity);
    ref.read(inventoryProvider.notifier).adjustStock(presentationId, -quantity);
    final cost =
        plan.takes.fold<int>(0, (s, t) => s + t.costCents) +
        (plan.missing * (avg ?? 0)).round();
    final out = StockOut(
      id: LotsController.newId('salida'),
      date: ref.read(clockProvider)(),
      presentationId: presentationId,
      typeId: type.id,
      productName: '${type.name} ${p.label}',
      unitShort: p.unit.short,
      quantity: quantity,
      costCents: cost,
      reason: reason,
      note: note == null || note.trim().isEmpty ? null : note.trim(),
    );
    state = [out, ...state];
    return StockOutReceipt(out, plan.takes);
  }

  /// Anota lo que sobró (entró de más) y lo suma al stock, sin lote.
  StockOut? registerSurplus({
    required String presentationId,
    required double quantity,
  }) {
    if (quantity <= 0) return null;
    final found = ref
        .read(inventoryProvider.notifier)
        .findPresentation(presentationId);
    if (found == null) return null;
    final (type, p) = found;
    ref.read(inventoryProvider.notifier).adjustStock(presentationId, quantity);
    final out = StockOut(
      id: LotsController.newId('salida'),
      date: ref.read(clockProvider)(),
      presentationId: presentationId,
      typeId: type.id,
      productName: '${type.name} ${p.label}',
      unitShort: p.unit.short,
      quantity: -quantity,
      costCents: 0,
      reason: OutReason.sobrante,
    );
    state = [out, ...state];
    return out;
  }

  /// El saco (o bulto) se terminó: el stock queda en cero y sus lotes se
  /// cierran. Si según lo anotado quedaba algo, se registra con [reason]
  /// (obligatorio en ese caso); si se vendió de más, se anota lo que sobró.
  /// Nulo si la presentación no existe o falta el motivo.
  CloseReceipt? closeOut({required String presentationId, OutReason? reason}) {
    final found = ref
        .read(inventoryProvider.notifier)
        .findPresentation(presentationId);
    if (found == null) return null;
    final stock = found.$2.stock;
    StockOutReceipt? out;
    if (stock > 0) {
      if (reason == null) return null;
      out = register(
        presentationId: presentationId,
        quantity: stock,
        reason: reason,
      );
    } else if (stock < 0) {
      final s = registerSurplus(
        presentationId: presentationId,
        quantity: -stock,
      );
      if (s != null) out = StockOutReceipt(s, const []);
    }
    final closed = ref.read(lotsProvider.notifier).closeAll(presentationId);
    return CloseReceipt(presentationId, out, closed);
  }

  /// Deshace "Se acabó": vuelve el stock y los lotes como estaban.
  void undoClose(CloseReceipt r) {
    if (r.takes.isNotEmpty) {
      ref.read(lotsProvider.notifier).restore(r.presentationId, r.takes);
    }
    final out = r.out;
    if (out != null) undo(out);
  }

  /// Deshace una salida: devuelve la mercadería a sus lotes y al stock.
  void undo(StockOutReceipt r) {
    if (!state.any((o) => o.id == r.out.id)) return;
    ref.read(lotsProvider.notifier).restore(r.out.presentationId, r.takes);
    ref
        .read(inventoryProvider.notifier)
        .adjustStock(r.out.presentationId, r.out.quantity);
    state = [
      for (final o in state)
        if (o.id != r.out.id) o,
    ];
  }
}

final stockOutsProvider = NotifierProvider<StockOutsController, List<StockOut>>(
  StockOutsController.new,
);
