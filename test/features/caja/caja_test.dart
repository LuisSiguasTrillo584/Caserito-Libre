import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/caja/domain/caja.dart';
import 'package:caserito/features/caja/presentation/caja_controller.dart';
import 'package:caserito/features/caja/presentation/caja_page.dart';
import 'package:caserito/features/compras/domain/compra.dart';
import 'package:caserito/features/fiados/domain/fiado.dart';
import 'package:caserito/features/ventas/domain/venta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 12, 11);
DateTime _at(int h, [int m = 0]) => _today.add(Duration(hours: h, minutes: m));

Sale _sale(String id, int cents, DateTime at, {String? fiado}) => Sale(
  id: id,
  lines: const [],
  totalCents: cents,
  createdAt: at,
  fiadoCustomerId: fiado,
);

CashMove _move(String id, CashMoveKind k, int cents, DateTime at) =>
    CashMove(id: id, date: at, kind: k, amountCents: cents);

CashClose _close(String id, DateTime at, {int counted = 0, int left = 0}) =>
    CashClose(
      id: id,
      from: DateTime(at.year, at.month, at.day),
      closedAt: at,
      openingCents: 0,
      cashSalesCents: 0,
      abonosCents: 0,
      purchasesCents: 0,
      inCents: 0,
      outCents: 0,
      countedCents: counted,
      leftCents: left,
    );

void main() {
  group('caja de hoy', () {
    test('suma ventas al contado y cobros; resta compras y lo sacado', () {
      final p = currentCashPeriod(
        now: _at(18),
        moves: [
          _move('a', CashMoveKind.apertura, 5000, _at(7)),
          _move('s', CashMoveKind.saque, 1200, _at(12)),
          _move('p', CashMoveKind.puse, 300, _at(13)),
        ],
        closes: const [],
        sales: [
          _sale('v1', 1000, _at(8)),
          _sale('v2', 2550, _at(9)),
          _sale('v3', 800, _at(10), fiado: 'c1'), // fiado: no entra plata
          _sale('ayer', 9999, _today.subtract(const Duration(hours: 2))),
        ],
        movements: [
          CreditMovement(
            id: 'm1',
            customerId: 'c1',
            kind: MovementKind.abono,
            amountCents: 700,
            date: _at(11),
          ),
          CreditMovement(
            id: 'm2',
            customerId: 'c1',
            kind: MovementKind.fiado,
            amountCents: 800,
            date: _at(10),
          ),
        ],
        purchases: [Purchase(id: 'c', date: _at(9), lines: const [])],
      );
      expect(p.openingCents, 5000);
      expect(p.openingSet, isTrue);
      expect(p.cashSalesCents, 3550);
      expect(p.cashSalesCount, 2);
      expect(p.abonosCents, 700);
      expect(p.outCents, 1200);
      expect(p.inCents, 300);
      // 50 + 35.50 + 7 − 12 + 3 = 83.50
      expect(p.expectedCents, 8350);
      expect(p.moves.map((m) => m.id), ['p', 's']);
    });

    test('sin apertura, empieza con lo que se dejó en el último cierre', () {
      final p = currentCashPeriod(
        now: _at(9),
        moves: const [],
        closes: [
          _close('ayer', _today.subtract(const Duration(hours: 3)), left: 4000),
        ],
        sales: const [],
        movements: const [],
        purchases: const [],
      );
      expect(p.openingCents, 4000);
      expect(p.openingSet, isFalse);
      expect(p.from, _today);
      expect(p.lastClose, isNull);
    });

    test('después de cerrar hoy, cuenta solo lo que vino después', () {
      final p = currentCashPeriod(
        now: _at(20),
        moves: [_move('a', CashMoveKind.apertura, 5000, _at(7))],
        closes: [_close('c', _at(18), counted: 9000, left: 3000)],
        sales: [_sale('antes', 1000, _at(17)), _sale('despues', 450, _at(19))],
        movements: const [],
        purchases: const [],
      );
      expect(p.from, _at(18));
      expect(p.openingCents, 3000);
      expect(p.cashSalesCents, 450);
      expect(p.lastClose?.id, 'c');
    });

    test('la última apertura reemplaza a la anterior', () {
      final p = currentCashPeriod(
        now: _at(12),
        moves: [
          _move('a1', CashMoveKind.apertura, 5000, _at(7)),
          _move('a2', CashMoveKind.apertura, 6000, _at(8)),
        ],
        closes: const [],
        sales: const [],
        movements: const [],
        purchases: const [],
      );
      expect(p.openingCents, 6000);
    });

    test('si las compras no salen de la caja, no se restan', () {
      final purchase = Purchase(
        id: 'c',
        date: _at(9),
        lines: [
          PurchaseLine(
            presentationId: 'x',
            productName: 'Azúcar',
            purchaseUnit: 'Saco',
            factor: 50,
            purchaseQuantity: 1,
            totalCostCents: 2000,
            saleUnitShort: 'kg',
          ),
        ],
      );
      final p = currentCashPeriod(
        now: _at(12),
        moves: const [],
        closes: const [],
        sales: const [],
        movements: const [],
        purchases: [purchase],
        settings: const CashSettings(includePurchases: false),
      );
      expect(p.purchasesCents, 0);
      final q = currentCashPeriod(
        now: _at(12),
        moves: const [],
        closes: const [],
        sales: const [],
        movements: const [],
        purchases: [purchase],
      );
      expect(q.purchasesCents, 2000);
      expect(q.expectedCents, -2000);
    });
  });

  group('resultado del conteo', () {
    test('dentro de la diferencia aceptada, cuadra', () {
      expect(cashResultOf(0, 50), CashResult.cuadra);
      expect(cashResultOf(-50, 50), CashResult.cuadra);
      expect(cashResultOf(51, 50), CashResult.sobra);
      expect(cashResultOf(-200, 50), CashResult.falta);
    });

    test('textos amables', () {
      expect(cashResultText(0, 50), 'Cuadra justo');
      expect(cashResultText(-350, 50), 'Hay S/ 3.50 menos de lo esperado');
      expect(cashResultText(200, 50), 'Hay S/ 2.00 más de lo esperado');
    });

    test('contar billetes y monedas', () {
      expect(countTotalCents({10000: 1, 2000: 2, 50: 3, 10: 1}), 14160);
    });
  });

  group('controlador', () {
    ProviderContainer container() => ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => _at(18))],
    );

    test('abrir, sacar, deshacer y cerrar', () {
      final c = container();
      addTearDown(c.dispose);
      final ctrl = c.read(cashProvider.notifier);
      // En desarrollo hay ventas ficticias de hoy: se mide la diferencia.
      int expected() => c.read(cashPeriodProvider).expectedCents;
      final sales = c.read(cashPeriodProvider).cashSalesCents;
      ctrl.open(5000);
      expect(expected(), 5000 + sales);
      final out = ctrl.move(CashMoveKind.saque, 1000, note: ' Luz ')!;
      expect(out.note, 'Luz');
      expect(expected(), 4000 + sales);
      ctrl.undoMove(out.id);
      expect(expected(), 5000 + sales);

      final close = ctrl.close(countedCents: 4900 + sales, leftCents: 3000)!;
      expect(close.expectedCents, 5000 + sales);
      expect(close.differenceCents, -100);
      // Cerrada: la caja siguiente empieza con lo que se dejó.
      expect(c.read(cashPeriodProvider).openingCents, 3000);
      ctrl.undoClose(close.id);
      expect(c.read(cashProvider).closes, isEmpty);
    });

    test('rechaza montos inválidos', () {
      final c = container();
      addTearDown(c.dispose);
      final ctrl = c.read(cashProvider.notifier);
      expect(ctrl.move(CashMoveKind.saque, 0), isNull);
      expect(ctrl.open(-1), isNull);
      expect(ctrl.close(countedCents: -5, leftCents: 0), isNull);
      ctrl.setTolerance(-1);
      expect(
        c.read(cashProvider).settings.toleranceCents,
        CashSettings.defaultToleranceCents,
      );
    });
  });
}
