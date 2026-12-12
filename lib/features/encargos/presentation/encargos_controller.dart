import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../acceso/presentation/session_controller.dart';
import '../domain/encargo.dart';
import '../../../data/datos_cargados.dart';
import '../../../data/datos_practica.dart';
import '../../../data/tiendas.dart';

/// Encargos de clientes. En memoria hasta la Fase C; en debug arranca con
/// encargos FICTICIOS de demostración.
class EncargosController extends Notifier<List<Encargo>> {
  static var _seq = 0;
  static String newId() =>
      'e-${DateTime.now().microsecondsSinceEpoch}-${_seq++}';

  @override
  List<Encargo> build() {
    final loaded = ref.read(loadedDataProvider);
    if (loaded != null) return loaded.encargos;
    final now = ref.read(clockProvider)();
    if (ref.read(isPracticeProvider)) return buildPracticeEncargos(now);
    return kDebugMode ? _demo(now) : const [];
  }

  DateTime _now() => ref.read(clockProvider)();

  Encargo? byId(String id) {
    for (final e in state) {
      if (e.id == id) return e;
    }
    return null;
  }

  void upsert(Encargo e) {
    final exists = state.any((x) => x.id == e.id);
    state = exists
        ? [for (final x in state) x.id == e.id ? e : x]
        : [...state, e];
  }

  void markReady(String id) => _set(id, EncargoStatus.listo);

  void markPending(String id) => _set(id, EncargoStatus.pendiente);

  void markDelivered(String id, {String? saleId}) {
    final e = byId(id);
    if (e == null) return;
    upsert(
      e.copyWith(
        status: EncargoStatus.entregado,
        saleId: saleId,
        closedAt: _now(),
      ),
    );
  }

  /// Vuelve a "listo" (al deshacer una entrega).
  void reopen(String id) {
    final e = byId(id);
    if (e == null) return;
    upsert(
      e.copyWith(
        status: EncargoStatus.listo,
        clearSale: true,
        clearClosed: true,
      ),
    );
  }

  void cancel(String id) {
    final e = byId(id);
    if (e == null) return;
    upsert(e.copyWith(status: EncargoStatus.cancelado, closedAt: _now()));
  }

  /// Borra el encargo y sus datos (nombre y celular de quien encargó).
  void delete(String id) => state = [
    for (final e in state)
      if (e.id != id) e,
  ];

  void _set(String id, EncargoStatus s) {
    final e = byId(id);
    if (e != null) upsert(e.copyWith(status: s));
  }

  static List<Encargo> _demo(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return [
      Encargo(
        id: 'e-demo-1',
        customerName: 'Rosa',
        customerId: 'c-rosa',
        isFictitious: true,
        createdAt: now.subtract(const Duration(hours: 5)),
        due: today.add(const Duration(hours: 17)),
        note: 'Pasa a recogerlo saliendo del trabajo',
        items: const [
          EncargoItem(
            name: 'Huevos Cartón 30 unid.',
            quantity: 1,
            unitShort: 'unid.',
            presentationId: 'f-huevo-30',
            typeId: 't-huevos',
          ),
          EncargoItem(
            name: 'Pan francés',
            quantity: 20,
            unitShort: 'unid.',
            presentationId: 'f-pan',
            typeId: 't-pan',
          ),
        ],
      ),
      Encargo(
        id: 'e-demo-2',
        customerName: 'Don Julio',
        customerId: 'c-julio',
        isFictitious: true,
        status: EncargoStatus.listo,
        createdAt: now.subtract(const Duration(days: 1)),
        due: today.add(const Duration(days: 1, hours: 9)),
        items: const [
          EncargoItem(
            name: 'Gaseosa 3 L',
            quantity: 2,
            unitShort: 'unid.',
            presentationId: 'f-gaseosa-3',
            typeId: 't-gaseosa',
          ),
          EncargoItem(name: 'Balón de gas', quantity: 1, unitShort: 'unid.'),
        ],
      ),
      Encargo(
        id: 'e-demo-3',
        customerName: 'Señora Marta',
        phone: '91234****', // ejemplo: últimos números ocultos
        isFictitious: true,
        createdAt: now.subtract(const Duration(days: 2)),
        due: today.subtract(const Duration(hours: 4)),
        items: const [
          EncargoItem(
            name: 'Leche evaporada Lata 400 g',
            quantity: 6,
            unitShort: 'unid.',
            presentationId: 'f-leche',
            typeId: 't-leche',
          ),
        ],
      ),
    ];
  }
}

final encargosProvider = NotifierProvider<EncargosController, List<Encargo>>(
  EncargosController.new,
);

/// Encargos abiertos agrupados por fecha (atrasados primero).
final openEncargosProvider = Provider<List<(DueGroup, List<Encargo>)>>((ref) {
  final now = ref.watch(clockProvider)();
  final open = ref.watch(encargosProvider).where((e) => e.status.isOpen);
  final groups = <DueGroup, List<Encargo>>{};
  for (final e in open) {
    groups.putIfAbsent(dueGroupOf(e, now), () => []).add(e);
  }
  for (final list in groups.values) {
    list.sort((a, b) {
      final da = a.due, db = b.due;
      if (da == null || db == null) return a.createdAt.compareTo(b.createdAt);
      return da.compareTo(db);
    });
  }
  return [
    for (final g in DueGroup.values)
      if (groups[g] != null) (g, groups[g]!),
  ];
});

/// Cuántos encargos hay para hoy o atrasados (para avisos).
final encargosTodayProvider = Provider<int>((ref) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(encargosProvider)
      .where(
        (e) =>
            e.status.isOpen &&
            {DueGroup.atrasados, DueGroup.hoy}.contains(dueGroupOf(e, now)),
      )
      .length;
});
