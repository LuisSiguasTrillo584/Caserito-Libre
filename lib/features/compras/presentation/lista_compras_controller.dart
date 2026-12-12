import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/caserito_theme_extensions.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../inventario/domain/producto.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../domain/lista_compras.dart';
import '../../../data/datos_cargados.dart';

@immutable
class ShoppingState {
  const ShoppingState({this.items = const [], this.dismissed = const {}});

  final List<ShoppingItem> items;

  /// Presentaciones sugeridas que la dueña quitó a mano: no se vuelven a
  /// sugerir hasta que su stock se recupere.
  final Set<String> dismissed;

  ShoppingState copyWith({List<ShoppingItem>? items, Set<String>? dismissed}) =>
      ShoppingState(
        items: items ?? this.items,
        dismissed: dismissed ?? this.dismissed,
      );
}

/// Lista de compras. Se llena sola con lo que está en stock bajo o
/// agotado, y la dueña agrega lo que quiera. En memoria hasta la Fase C.
class ShoppingListController extends Notifier<ShoppingState> {
  static var _seq = 0;
  static String _id() => 'l-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  @override
  ShoppingState build() {
    // Cada vez que cambia el inventario, se actualizan las sugerencias.
    ref.listen(inventoryProvider, (_, inv) => state = _sync(state, inv));
    final loaded = ref.read(loadedDataProvider);
    final start = loaded == null
        ? const ShoppingState()
        : ShoppingState(
            items: loaded.shoppingItems,
            dismissed: loaded.dismissed,
          );
    return _sync(start, ref.read(inventoryProvider));
  }

  ShoppingState _sync(ShoppingState s, List<ProductType> inventory) {
    final now = ref.read(clockProvider)();
    final needing = <String, (ProductType, Presentation)>{};
    for (final t in inventory) {
      for (final p in t.presentations) {
        final st = t.statusOf(p, now);
        if (st == StockStatus.low || st == StockStatus.out) {
          needing[p.id] = (t, p);
        }
      }
    }
    // Lo descartado vuelve a poder sugerirse cuando se recupera el stock.
    final dismissed = {
      for (final id in s.dismissed)
        if (needing.containsKey(id)) id,
    };
    final items = [
      for (final i in s.items)
        // Una sugerencia sin marcar desaparece si el stock ya se recuperó.
        if (!(i.suggested &&
            !i.checked &&
            !needing.containsKey(i.presentationId)))
          i,
    ];
    final listed = {for (final i in items) i.presentationId};
    for (final MapEntry(key: pid, value: (t, p)) in needing.entries) {
      if (listed.contains(pid) || dismissed.contains(pid)) continue;
      items.add(
        ShoppingItem(
          id: _id(),
          name: t.saleNameFor(p),
          quantity: suggestedQuantity(p),
          unitShort: p.unit.short,
          presentationId: p.id,
          typeId: t.id,
          suggested: true,
        ),
      );
    }
    return ShoppingState(items: items, dismissed: dismissed);
  }

  /// Agrega una presentación del inventario (o suma si ya estaba).
  void addPresentation(ProductType t, Presentation p, {double quantity = 1}) {
    final existing = state.items.where((i) => i.presentationId == p.id);
    if (existing.isNotEmpty) {
      final i = existing.first;
      _replace(i.copyWith(quantity: i.quantity + quantity, checked: false));
      return;
    }
    state = state.copyWith(
      items: [
        ...state.items,
        ShoppingItem(
          id: _id(),
          name: t.saleNameFor(p),
          quantity: quantity,
          unitShort: p.unit.short,
          presentationId: p.id,
          typeId: t.id,
        ),
      ],
    );
  }

  /// Agrega algo que no está en el inventario ("bolsas", "foco").
  void addFreeText(String name, {double quantity = 1}) {
    final n = name.trim();
    if (n.isEmpty) return;
    state = state.copyWith(
      items: [
        ...state.items,
        ShoppingItem(
          id: _id(),
          name: n,
          quantity: quantity,
          unitShort: 'unid.',
        ),
      ],
    );
  }

  void toggle(String id) {
    final i = state.items.firstWhere((x) => x.id == id);
    _replace(i.copyWith(checked: !i.checked));
  }

  void setQuantity(String id, double q) {
    final i = state.items.firstWhere((x) => x.id == id);
    if (q <= 0) {
      remove(id);
      return;
    }
    _replace(i.copyWith(quantity: (q * 1000).round() / 1000));
  }

  /// Quita un renglón. Si era sugerido, no se vuelve a sugerir hasta que
  /// el stock se recupere.
  void remove(String id) {
    final i = state.items.firstWhere((x) => x.id == id);
    state = ShoppingState(
      items: [
        for (final x in state.items)
          if (x.id != id) x,
      ],
      dismissed: {
        ...state.dismissed,
        if (i.suggested && i.presentationId != null) i.presentationId!,
      },
    );
  }

  /// Quita de la lista lo que ya se registró como compra.
  void removeByPresentations(Set<String> presentationIds) {
    state = state.copyWith(
      items: [
        for (final i in state.items)
          if (!presentationIds.contains(i.presentationId)) i,
      ],
    );
  }

  /// Quita todo lo ya comprado.
  void clearChecked() {
    final checkedSuggested = {
      for (final i in state.items)
        if (i.checked && i.suggested && i.presentationId != null)
          i.presentationId!,
    };
    state = ShoppingState(
      items: [
        for (final i in state.items)
          if (!i.checked) i,
      ],
      // Lo comprado pero aún no registrado no se re-sugiere enseguida.
      dismissed: {...state.dismissed, ...checkedSuggested},
    );
  }

  void _replace(ShoppingItem item) => state = state.copyWith(
    items: [for (final x in state.items) x.id == item.id ? item : x],
  );
}

final shoppingListProvider =
    NotifierProvider<ShoppingListController, ShoppingState>(
      ShoppingListController.new,
    );

/// Cuántos renglones faltan comprar (para avisos).
final pendingPurchasesProvider = Provider<int>(
  (ref) =>
      ref.watch(shoppingListProvider).items.where((i) => !i.checked).length,
);
