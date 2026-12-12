import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/datos_cargados.dart';
import '../../../data/tiendas.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../compras/presentation/compras_controller.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../ventas/presentation/historial_ventas.dart';
import '../domain/caja.dart';

@immutable
class CashState {
  const CashState({
    this.moves = const [],
    this.closes = const [],
    this.settings = const CashSettings(),
  });

  final List<CashMove> moves;
  final List<CashClose> closes;
  final CashSettings settings;

  CashState copyWith({
    List<CashMove>? moves,
    List<CashClose>? closes,
    CashSettings? settings,
  }) => CashState(
    moves: moves ?? this.moves,
    closes: closes ?? this.closes,
    settings: settings ?? this.settings,
  );
}

/// La caja: con cuánto se empezó, la plata que se sacó o se puso, y los
/// cierres (conteos) de cada día.
class CashController extends Notifier<CashState> {
  @override
  CashState build() {
    final loaded = ref.read(loadedDataProvider);
    // Tienda de práctica: la caja empezó el día con S/ 200 de sencillo.
    if (loaded == null && ref.read(isPracticeProvider)) {
      final now = ref.read(clockProvider)();
      return CashState(
        moves: [
          CashMove(
            id: 'caja-practica-apertura',
            date: DateTime(now.year, now.month, now.day, 7),
            kind: CashMoveKind.apertura,
            amountCents: 20000,
          ),
        ],
      );
    }
    return CashState(
      moves: loaded?.cashMoves ?? const [],
      closes: loaded?.cashCloses ?? const [],
      settings: loaded?.cashSettings ?? const CashSettings(),
    );
  }

  DateTime _now() => ref.read(clockProvider)();

  /// Anota con cuánto empieza la caja (reemplaza lo anotado antes hoy).
  CashMove? open(int amountCents) =>
      _add(CashMoveKind.apertura, amountCents, null);

  /// Anota plata que sale o entra a la caja sin ser venta.
  CashMove? move(CashMoveKind kind, int amountCents, {String? note}) {
    if (kind == CashMoveKind.apertura) return open(amountCents);
    if (amountCents <= 0) return null;
    return _add(kind, amountCents, note);
  }

  CashMove? _add(CashMoveKind kind, int amountCents, String? note) {
    if (amountCents < 0) return null;
    final m = CashMove(
      id: LotsController.newId('caja'),
      date: _now(),
      kind: kind,
      amountCents: amountCents,
      note: note == null || note.trim().isEmpty ? null : note.trim(),
    );
    state = state.copyWith(moves: [m, ...state.moves]);
    return m;
  }

  void undoMove(String id) => state = state.copyWith(
    moves: [
      for (final m in state.moves)
        if (m.id != id) m,
    ],
  );

  /// Cierra la caja con lo que se contó y lo que se deja para mañana.
  CashClose? close({required int countedCents, required int leftCents}) {
    if (countedCents < 0 || leftCents < 0) return null;
    // Se calcula aquí (no con cashPeriodProvider, que depende de este
    // controlador) para no crear una dependencia circular.
    final p = currentCashPeriod(
      now: _now(),
      moves: state.moves,
      closes: state.closes,
      sales: ref.read(salesHistoryProvider),
      movements: ref.read(fiadosProvider).movements,
      purchases: ref.read(purchasesProvider).purchases,
      settings: state.settings,
    );
    final c = CashClose(
      id: LotsController.newId('cierre'),
      from: p.from,
      closedAt: _now(),
      openingCents: p.openingCents,
      cashSalesCents: p.cashSalesCents,
      abonosCents: p.abonosCents,
      purchasesCents: p.purchasesCents,
      inCents: p.inCents,
      outCents: p.outCents,
      countedCents: countedCents,
      leftCents: leftCents,
    );
    state = state.copyWith(closes: [c, ...state.closes]);
    return c;
  }

  void undoClose(String id) => state = state.copyWith(
    closes: [
      for (final c in state.closes)
        if (c.id != id) c,
    ],
  );

  void setTolerance(int cents) {
    if (cents < 0) return;
    state = state.copyWith(
      settings: state.settings.copyWith(toleranceCents: cents),
    );
  }

  void setIncludePurchases(bool value) => state = state.copyWith(
    settings: state.settings.copyWith(includePurchases: value),
  );
}

final cashProvider = NotifierProvider<CashController, CashState>(
  CashController.new,
);

/// La caja de hoy, siempre al día con las ventas, cobros y compras.
final cashPeriodProvider = Provider<CashPeriod>((ref) {
  final cash = ref.watch(cashProvider);
  return currentCashPeriod(
    now: ref.watch(clockProvider)(),
    moves: cash.moves,
    closes: cash.closes,
    sales: ref.watch(salesHistoryProvider),
    movements: ref.watch(fiadosProvider).movements,
    purchases: ref.watch(purchasesProvider).purchases,
    settings: cash.settings,
  );
});
