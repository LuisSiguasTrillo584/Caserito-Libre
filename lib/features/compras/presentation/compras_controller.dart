import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../acceso/presentation/session_controller.dart';
import '../../inventario/domain/producto.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../domain/compra.dart';
import '../../../data/datos_cargados.dart';
import '../../../data/datos_practica.dart';
import '../../../data/tiendas.dart';

/// Lotes de mercadería. En debug se crean lotes FICTICIOS para el stock de
/// demostración (costo inventado ≈ 78 % del precio). En memoria hasta la
/// Fase C (base de datos).
class LotsController extends Notifier<List<Lot>> {
  static var _seq = 0;
  static String newId(String p) =>
      '$p-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  @override
  List<Lot> build() {
    final loaded = ref.read(loadedDataProvider);
    if (loaded != null) return loaded.lots;
    if (!ref.read(demoDataProvider)) return const [];
    final now = ref.read(clockProvider)();
    return [
      for (final t in ref.read(inventoryProvider))
        for (final p in t.presentations)
          if (p.stock > 0)
            Lot(
              id: 'lote-demo-${p.id}',
              presentationId: p.id,
              quantity: p.stock,
              remaining: p.stock,
              unitCostCents: (p.priceCents * 0.78).round(),
              receivedAt: now.subtract(const Duration(days: 10)),
              expiry:
                  p.nearestExpiry ??
                  (_perishable(t) ? now.add(const Duration(days: 20)) : null),
            ),
    ];
  }

  static bool _perishable(ProductType t) =>
      const {'Lácteos', 'Frescos'}.contains(t.category);

  List<Lot> lotsOf(String presentationId) => fefoOrder(
    state.where((l) => l.presentationId == presentationId && l.remaining > 0),
  );

  void addLot(Lot lot) {
    state = [...state, lot];
    _syncExpiry(lot.presentationId);
  }

  /// Saca [quantity] de los lotes en orden FEFO. Devuelve qué se sacó de
  /// cada lote y cuánto no tenía lote (stock anterior sin costo).
  ({List<LotTake> takes, double missing}) consume(
    String presentationId,
    double quantity,
  ) {
    final plan = planFefo(state, presentationId, quantity);
    final byId = {for (final t in plan.takes) t.lotId: t.quantity};
    state = [
      for (final l in state)
        byId.containsKey(l.id)
            ? l.copyWith(
                remaining: ((l.remaining - byId[l.id]!) * 1000).round() / 1000,
              )
            : l,
    ];
    _syncExpiry(presentationId);
    return plan;
  }

  /// Devuelve a sus lotes lo sacado (al deshacer una venta).
  void restore(String presentationId, List<LotTake> takes) {
    final byId = {for (final t in takes) t.lotId: t.quantity};
    state = [
      for (final l in state)
        byId.containsKey(l.id)
            ? l.copyWith(
                remaining: ((l.remaining + byId[l.id]!) * 1000).round() / 1000,
              )
            : l,
    ];
    _syncExpiry(presentationId);
  }

  /// Deja en cero los lotes de una presentación (el saco se terminó).
  /// Devuelve lo que tenían, para poder deshacer con [restore].
  List<LotTake> closeAll(String presentationId) {
    final takes = [
      for (final l in state)
        if (l.presentationId == presentationId && l.remaining > 0)
          LotTake(l.id, l.remaining, l.unitCostCents),
    ];
    if (takes.isEmpty) return const [];
    final ids = {for (final t in takes) t.lotId};
    state = [
      for (final l in state) ids.contains(l.id) ? l.copyWith(remaining: 0) : l,
    ];
    _syncExpiry(presentationId);
    return takes;
  }

  /// El inventario muestra "por vencer" según el lote que vence primero y
  /// todavía tiene mercadería.
  void _syncExpiry(String presentationId) {
    final next = lotsOf(presentationId).where((l) => l.expiry != null);
    ref
        .read(inventoryProvider.notifier)
        .setNearestExpiry(
          presentationId,
          next.isEmpty ? null : next.first.expiry,
        );
  }
}

final lotsProvider = NotifierProvider<LotsController, List<Lot>>(
  LotsController.new,
);

@immutable
class PurchasesState {
  const PurchasesState({this.purchases = const [], this.unitMemory = const {}});

  final List<Purchase> purchases;

  /// Cómo se compró cada presentación la última vez.
  final Map<String, PurchaseUnitMemory> unitMemory;
}

/// Compras registradas.
class PurchasesController extends Notifier<PurchasesState> {
  @override
  PurchasesState build() {
    final loaded = ref.read(loadedDataProvider);
    if (loaded == null && ref.read(isPracticeProvider)) {
      return PurchasesState(
        purchases: buildPracticePurchases(ref.read(clockProvider)()),
      );
    }
    return loaded == null
        ? const PurchasesState()
        : PurchasesState(
            purchases: loaded.purchases,
            unitMemory: loaded.unitMemory,
          );
  }

  /// Registra la compra: crea un lote por renglón (con su costo y
  /// vencimiento) y suma el stock. Devuelve la compra guardada.
  Purchase register({required List<PurchaseLine> lines, String? supplier}) {
    final now = ref.read(clockProvider)();
    final purchase = Purchase(
      id: LotsController.newId('compra'),
      date: now,
      supplier: supplier == null || supplier.trim().isEmpty
          ? null
          : supplier.trim(),
      lines: lines,
    );
    final lots = ref.read(lotsProvider.notifier);
    final inv = ref.read(inventoryProvider.notifier);
    for (final l in lines) {
      inv.adjustStock(l.presentationId, l.saleQuantity);
      lots.addLot(
        Lot(
          id: LotsController.newId('lote'),
          presentationId: l.presentationId,
          quantity: l.saleQuantity,
          remaining: l.saleQuantity,
          unitCostCents: l.unitCostCents,
          receivedAt: now,
          expiry: l.expiry,
          purchaseId: purchase.id,
          tolerance: l.tolerance,
        ),
      );
    }
    state = PurchasesState(
      purchases: [purchase, ...state.purchases],
      unitMemory: {
        ...state.unitMemory,
        for (final l in lines)
          l.presentationId: PurchaseUnitMemory(l.purchaseUnit, l.factor),
      },
    );
    return purchase;
  }
}

final purchasesProvider = NotifierProvider<PurchasesController, PurchasesState>(
  PurchasesController.new,
);
