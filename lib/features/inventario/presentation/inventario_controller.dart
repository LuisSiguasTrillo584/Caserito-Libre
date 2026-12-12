import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/formatting/texto.dart';
import '../../../core/theme/caserito_theme_extensions.dart';
import '../../acceso/presentation/session_controller.dart';
import '../data/demo_inventario.dart';
import '../data/productos_ejemplo.dart';
import '../domain/producto.dart';
import '../../../data/datos_cargados.dart';
import '../../../data/datos_practica.dart';
import '../../../data/tiendas.dart';

/// Inventario: tipos de producto con sus presentaciones.
///
/// Se guarda en la base local (Drift). Una instalación nueva arranca con
/// productos de ejemplo; después la dueña los edita o los borra.
class InventoryController extends Notifier<List<ProductType>> {
  // Solo para capturas en desarrollo: --dart-define=CASERITO_EJEMPLOS=true
  // muestra los productos de ejemplo de una instalación nueva.
  static const _verEjemplos = bool.fromEnvironment('CASERITO_EJEMPLOS');

  @override
  List<ProductType> build() {
    final loaded = ref.read(loadedDataProvider);
    if (loaded != null) return loaded.inventory;
    final now = ref.read(clockProvider)();
    // Tienda de práctica: los productos de ejemplo, con casos para
    // aprender (agotados, por reponer, por vencer).
    if (ref.read(isPracticeProvider)) return buildPracticeInventory(now);
    // Tienda real nueva: vacía (los ejemplos viven en la práctica). En
    // desarrollo, el inventario ficticio.
    if (kDebugMode && !_verEjemplos) return buildDemoInventory(now);
    return _verEjemplos ? buildExampleInventory() : const [];
  }

  ProductType? byId(String id) {
    for (final t in state) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Crea o reemplaza un tipo de producto.
  /// Busca una presentación y su producto.
  (ProductType, Presentation)? findPresentation(String presentationId) {
    for (final t in state) {
      for (final p in t.presentations) {
        if (p.id == presentationId) return (t, p);
      }
    }
    return null;
  }

  void upsert(ProductType type) {
    final exists = state.any((t) => t.id == type.id);
    state = exists
        ? [for (final t in state) t.id == type.id ? type : t]
        : [...state, type];
  }

  /// Hay productos de ejemplo en el inventario.
  bool get hasExamples => state.any(isExampleProduct);

  /// Agrega los productos de ejemplo que falten. Devuelve los agregados.
  List<ProductType> addExamples() {
    final have = {for (final t in state) t.id};
    final added = [
      for (final t in buildExampleInventory())
        if (!have.contains(t.id)) t,
    ];
    if (added.isNotEmpty) state = [...state, ...added];
    return added;
  }

  /// Quita todos los productos de ejemplo (no toca los de la dueña).
  /// Devuelve los quitados, para poder deshacer.
  List<ProductType> removeExamples() {
    final removed = state.where(isExampleProduct).toList();
    if (removed.isNotEmpty) {
      state = [
        for (final t in state)
          if (!isExampleProduct(t)) t,
      ];
    }
    return removed;
  }

  /// Vuelve a poner productos quitados (deshacer).
  void restoreTypes(List<ProductType> types) {
    final have = {for (final t in state) t.id};
    state = [
      ...state,
      for (final t in types)
        if (!have.contains(t.id)) t,
    ];
  }

  void remove(String id) => state = [
    for (final t in state)
      if (t.id != id) t,
  ];

  /// Suma (o resta, con [delta] negativo) stock a una presentación.
  /// Se usa al vender y al deshacer una venta.
  void adjustStock(String presentationId, double delta) {
    state = [
      for (final t in state)
        t.presentations.any((p) => p.id == presentationId)
            ? t.copyWith(
                presentations: [
                  for (final p in t.presentations)
                    p.id == presentationId
                        ? p.copyWith(
                            stock: ((p.stock + delta) * 1000).round() / 1000,
                          )
                        : p,
                ],
              )
            : t,
    ];
  }

  /// Actualiza el vencimiento más próximo (lo calcula el control de lotes).
  void setNearestExpiry(String presentationId, DateTime? expiry) {
    state = [
      for (final t in state)
        t.presentations.any((p) => p.id == presentationId)
            ? t.copyWith(
                presentations: [
                  for (final p in t.presentations)
                    p.id == presentationId
                        ? p.copyWith(
                            nearestExpiry: expiry,
                            clearExpiry: expiry == null,
                          )
                        : p,
                ],
              )
            : t,
    ];
  }

  /// ¿Algún otro producto ya usa este código de barras?
  bool barcodeInUse(String code, {String? exceptPresentationId}) => state.any(
    (t) => t.presentations.any(
      (p) => p.barcode == code && p.id != exceptPresentationId,
    ),
  );

  /// Identificador nuevo (local; la base de datos lo reemplazará).
  static var _seq = 0;
  static String newId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';
}

final inventoryProvider =
    NotifierProvider<InventoryController, List<ProductType>>(
      InventoryController.new,
    );

/// Categorías presentes, en orden alfabético.
final categoriesProvider = Provider<List<String>>((ref) {
  final set = {for (final t in ref.watch(inventoryProvider)) t.category};
  return set.toList()..sort();
});

/// Filtro rápido por estado.
enum InventoryFilter { todos, porReponer, porVencer, agotados }

class InventoryFilterState {
  const InventoryFilterState({
    this.query = '',
    this.category,
    this.filter = InventoryFilter.todos,
  });

  final String query;

  /// Categoría elegida (nula = todas).
  final String? category;
  final InventoryFilter filter;

  InventoryFilterState copyWith({
    String? query,
    String? category,
    bool clearCategory = false,
    InventoryFilter? filter,
  }) => InventoryFilterState(
    query: query ?? this.query,
    category: clearCategory ? null : (category ?? this.category),
    filter: filter ?? this.filter,
  );
}

class InventoryFilterController extends Notifier<InventoryFilterState> {
  @override
  InventoryFilterState build() => const InventoryFilterState();

  void setQuery(String q) => state = state.copyWith(query: q);
  void setCategory(String? c) => state = c == null
      ? state.copyWith(clearCategory: true)
      : state.copyWith(category: c);
  void setFilter(InventoryFilter f) => state = state.copyWith(filter: f);
}

final inventoryFilterProvider =
    NotifierProvider<InventoryFilterController, InventoryFilterState>(
      InventoryFilterController.new,
    );

bool _matchesFilter(ProductType t, InventoryFilter f, DateTime now) {
  final statuses = {for (final p in t.presentations) t.statusOf(p, now)};
  return switch (f) {
    InventoryFilter.todos => true,
    InventoryFilter.porReponer =>
      statuses.contains(StockStatus.low) || statuses.contains(StockStatus.out),
    InventoryFilter.porVencer => statuses.contains(StockStatus.expiring),
    InventoryFilter.agotados => statuses.contains(StockStatus.out),
  };
}

/// La búsqueda es general: si hay texto, busca en todas las categorías
/// (nombre, presentación, categoría o código de barras) y no aplica el
/// filtro de categoría.
bool matchesQuery(ProductType t, String query) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return true;
  if (t.presentations.any((p) => p.barcode == q)) return true;
  final haystack = normalizeForSearch(
    [t.name, t.category, for (final p in t.presentations) p.label].join(' '),
  );
  return q.split(RegExp(r'\s+')).every(haystack.contains);
}

/// Productos visibles agrupados por categoría (secciones).
final inventorySectionsProvider =
    Provider<List<(String category, List<ProductType> items)>>((ref) {
      final all = ref.watch(inventoryProvider);
      final f = ref.watch(inventoryFilterProvider);
      final now = ref.watch(clockProvider)();
      final searching = f.query.trim().isNotEmpty;
      final visible = [
        for (final t in all)
          if (matchesQuery(t, f.query) &&
              _matchesFilter(t, f.filter, now) &&
              (searching || f.category == null || t.category == f.category))
            t,
      ];
      final byCat = <String, List<ProductType>>{};
      for (final t in visible) {
        byCat.putIfAbsent(t.category, () => []).add(t);
      }
      final cats = byCat.keys.toList()..sort();
      return [
        for (final c in cats)
          (c, byCat[c]!..sort((a, b) => a.name.compareTo(b.name))),
      ];
    });

/// Resumen: cuántos tipos hay y cuántos necesitan reponerse.
final inventorySummaryProvider = Provider<({int types, int toRestock})>((ref) {
  final all = ref.watch(inventoryProvider);
  final now = ref.watch(clockProvider)();
  return (
    types: all.length,
    toRestock: all
        .where((t) => _matchesFilter(t, InventoryFilter.porReponer, now))
        .length,
  );
});
