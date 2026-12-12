import 'package:flutter/foundation.dart';

import '../../compras/domain/compra.dart';
import '../../fiados/domain/fiado.dart';
import '../../ventas/domain/venta.dart';

/// Movimiento de plata en la caja que no es una venta ni un cobro.
enum CashMoveKind {
  /// Con cuánto empezó la caja del día.
  apertura('Empecé con'),

  /// Salió plata de la caja (para pagar la luz, para la casa…).
  saque('Saqué plata'),

  /// Entró plata a la caja que no es venta (más sencillo, por ejemplo).
  puse('Puse plata');

  const CashMoveKind(this.label);
  final String label;

  static CashMoveKind fromName(String name) => values.firstWhere(
    (k) => k.name == name,
    orElse: () => CashMoveKind.saque,
  );
}

@immutable
class CashMove {
  const CashMove({
    required this.id,
    required this.date,
    required this.kind,
    required this.amountCents,
    this.note,
  });

  final String id;
  final DateTime date;
  final CashMoveKind kind;

  /// Siempre positivo: el tipo dice si entra o sale.
  final int amountCents;
  final String? note;
}

/// Cierre de caja: la foto de lo que debía haber y lo que se contó.
@immutable
class CashClose {
  const CashClose({
    required this.id,
    required this.from,
    required this.closedAt,
    required this.openingCents,
    required this.cashSalesCents,
    required this.abonosCents,
    required this.purchasesCents,
    required this.inCents,
    required this.outCents,
    required this.countedCents,
    required this.leftCents,
  });

  final String id;

  /// Desde cuándo se contó (inicio del día o el cierre anterior de hoy).
  final DateTime from;
  final DateTime closedAt;
  final int openingCents;
  final int cashSalesCents;
  final int abonosCents;
  final int purchasesCents;
  final int inCents;
  final int outCents;

  /// Lo que había al contar.
  final int countedCents;

  /// Lo que se dejó en la caja para el día siguiente.
  final int leftCents;

  int get expectedCents =>
      openingCents +
      cashSalesCents +
      abonosCents -
      purchasesCents +
      inCents -
      outCents;

  /// Positivo: había más de lo esperado. Negativo: había menos.
  int get differenceCents => countedCents - expectedCents;
}

/// Cómo salió el conteo.
enum CashResult { cuadra, sobra, falta }

/// Dentro de [toleranceCents] se considera que cuadra (monedas de
/// redondeo, un sencillo que se dio de más…).
CashResult cashResultOf(int differenceCents, int toleranceCents) {
  if (differenceCents.abs() <= toleranceCents) return CashResult.cuadra;
  return differenceCents > 0 ? CashResult.sobra : CashResult.falta;
}

/// Decisiones del negocio sobre la caja (las toma el dueño o la dueña).
@immutable
class CashSettings {
  const CashSettings({
    this.toleranceCents = defaultToleranceCents,
    this.includePurchases = true,
  });

  /// Diferencia sugerida que se acepta como "cuadra": 50 céntimos.
  static const defaultToleranceCents = 50;

  final int toleranceCents;

  /// Si las compras se pagan con plata de la caja.
  final bool includePurchases;

  CashSettings copyWith({int? toleranceCents, bool? includePurchases}) =>
      CashSettings(
        toleranceCents: toleranceCents ?? this.toleranceCents,
        includePurchases: includePurchases ?? this.includePurchases,
      );
}

/// La caja de hoy, desde que empezó (o desde el último cierre de hoy).
@immutable
class CashPeriod {
  const CashPeriod({
    required this.from,
    required this.openingCents,
    required this.openingSet,
    required this.cashSalesCents,
    required this.cashSalesCount,
    required this.abonosCents,
    required this.purchasesCents,
    required this.inCents,
    required this.outCents,
    required this.moves,
    this.lastClose,
  });

  final DateTime from;
  final int openingCents;

  /// Si la persona escribió con cuánto empezó (si no, se toma lo que dejó
  /// en el último cierre).
  final bool openingSet;
  final int cashSalesCents;
  final int cashSalesCount;
  final int abonosCents;
  final int purchasesCents;
  final int inCents;
  final int outCents;

  /// Plata que se sacó o se puso en este periodo (sin la apertura).
  final List<CashMove> moves;

  /// El último cierre de hoy, si ya se cerró una vez.
  final CashClose? lastClose;

  int get expectedCents =>
      openingCents +
      cashSalesCents +
      abonosCents -
      purchasesCents +
      inCents -
      outCents;
}

DateTime _dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

/// El último cierre (por fecha), o nulo.
CashClose? lastCloseOf(List<CashClose> closes) {
  CashClose? last;
  for (final c in closes) {
    if (last == null || c.closedAt.isAfter(last.closedAt)) last = c;
  }
  return last;
}

/// Calcula la caja de hoy. Cada día empieza de nuevo: con lo que se
/// escribió al abrir o, si no, con lo que se dejó en el último cierre.
CashPeriod currentCashPeriod({
  required DateTime now,
  required List<CashMove> moves,
  required List<CashClose> closes,
  required List<Sale> sales,
  required List<CreditMovement> movements,
  required List<Purchase> purchases,
  CashSettings settings = const CashSettings(),
}) {
  final today = _dayStart(now);
  final last = lastCloseOf(closes);
  final closedToday = last != null && !last.closedAt.isBefore(today);
  final from = closedToday ? last.closedAt : today;
  // Lo que pasó justo en el instante del cierre ya quedó en ese cierre.
  bool inPeriod(DateTime d) =>
      (closedToday ? d.isAfter(from) : !d.isBefore(from)) && !d.isAfter(now);

  CashMove? opening;
  var inCents = 0, outCents = 0;
  final periodMoves = <CashMove>[];
  for (final m in moves) {
    if (!inPeriod(m.date)) continue;
    switch (m.kind) {
      case CashMoveKind.apertura:
        if (opening == null || !m.date.isBefore(opening.date)) opening = m;
      case CashMoveKind.saque:
        outCents += m.amountCents;
        periodMoves.add(m);
      case CashMoveKind.puse:
        inCents += m.amountCents;
        periodMoves.add(m);
    }
  }
  periodMoves.sort((a, b) => b.date.compareTo(a.date));

  var cash = 0, count = 0;
  for (final s in sales) {
    if (s.fiadoCustomerId == null && inPeriod(s.createdAt)) {
      cash += s.totalCents;
      count++;
    }
  }
  var abonos = 0;
  for (final m in movements) {
    if (m.kind == MovementKind.abono && inPeriod(m.date)) {
      abonos += m.amountCents;
    }
  }
  var bought = 0;
  if (settings.includePurchases) {
    for (final p in purchases) {
      if (inPeriod(p.date)) bought += p.totalCents;
    }
  }

  return CashPeriod(
    from: from,
    openingCents: opening?.amountCents ?? last?.leftCents ?? 0,
    openingSet: opening != null,
    cashSalesCents: cash,
    cashSalesCount: count,
    abonosCents: abonos,
    purchasesCents: bought,
    inCents: inCents,
    outCents: outCents,
    moves: periodMoves,
    lastClose: closedToday ? last : null,
  );
}

/// Billetes y monedas del Perú, de mayor a menor (en céntimos), para contar
/// la caja tocando en lugar de sumar de cabeza.
const peruDenominations = [
  20000,
  10000,
  5000,
  2000,
  1000,
  500,
  200,
  100,
  50,
  20,
  10,
];

/// Total de un conteo por billetes y monedas.
int countTotalCents(Map<int, int> counts) =>
    counts.entries.fold(0, (s, e) => s + e.key * e.value);
