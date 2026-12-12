import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/compras/domain/compra.dart';
import 'package:caserito/features/compras/presentation/compras_controller.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/domain/salida.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/inventario/presentation/salidas_controller.dart';
import 'package:caserito/features/reportes/domain/reportes.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 3, 10);

const _type = ProductType(
  id: 't-arroz',
  name: 'Arroz',
  category: 'Abarrotes',
  presentations: [
    Presentation(
      id: 'p-arroz',
      label: 'a granel',
      unit: SaleUnit.kg,
      priceCents: 420,
      stock: 10,
    ),
  ],
);

ProviderContainer _container() {
  final c = ProviderContainer(
    overrides: [clockProvider.overrideWithValue(() => _now)],
  );
  // Los lotes de demostración se crean al leerlos: primero, antes del
  // producto de prueba, para que no le inventen uno.
  final lots = c.read(lotsProvider.notifier);
  c.read(inventoryProvider.notifier).upsert(_type);
  lots.addLot(
    Lot(
      id: 'l1',
      presentationId: 'p-arroz',
      quantity: 4,
      remaining: 4,
      unitCostCents: 300,
      receivedAt: _now.subtract(const Duration(days: 5)),
    ),
  );
  lots.addLot(
    Lot(
      id: 'l2',
      presentationId: 'p-arroz',
      quantity: 6,
      remaining: 6,
      unitCostCents: 350,
      receivedAt: _now,
    ),
  );
  return c;
}

double _stock(ProviderContainer c) =>
    c.read(inventoryProvider.notifier).findPresentation('p-arroz')!.$2.stock;

void main() {
  test('sacar para la casa baja el stock y anota su costo', () {
    final c = _container();
    addTearDown(c.dispose);
    final r = c
        .read(stockOutsProvider.notifier)
        .register(
          presentationId: 'p-arroz',
          quantity: 5,
          reason: OutReason.propio,
        );
    expect(r, isNotNull);
    expect(_stock(c), 5);
    // 4 kg a S/ 3.00 y 1 kg a S/ 3.50 (los lotes en orden).
    expect(r!.out.costCents, 4 * 300 + 350);
    expect(r.out.productName, 'Arroz a granel');
    expect(c.read(stockOutsProvider), hasLength(1));
  });

  test('deshacer devuelve el stock y los lotes', () {
    final c = _container();
    addTearDown(c.dispose);
    final ctrl = c.read(stockOutsProvider.notifier);
    final r = ctrl.register(
      presentationId: 'p-arroz',
      quantity: 5,
      reason: OutReason.noVendible,
    )!;
    ctrl.undo(r);
    expect(_stock(c), 10);
    expect(c.read(stockOutsProvider), isEmpty);
    final remaining = {
      for (final l in c.read(lotsProvider))
        if (l.presentationId == 'p-arroz') l.id: l.remaining,
    };
    expect(remaining, {'l1': 4, 'l2': 6});
    // Deshacer dos veces no suma de más.
    ctrl.undo(r);
    expect(_stock(c), 10);
  });

  test('no registra cantidades cero ni productos que no existen', () {
    final c = _container();
    addTearDown(c.dispose);
    final ctrl = c.read(stockOutsProvider.notifier);
    expect(
      ctrl.register(
        presentationId: 'p-arroz',
        quantity: 0,
        reason: OutReason.propio,
      ),
      isNull,
    );
    expect(
      ctrl.register(presentationId: 'x', quantity: 1, reason: OutReason.propio),
      isNull,
    );
    expect(c.read(stockOutsProvider), isEmpty);
  });

  test('el reporte suma lo de la casa y lo demás por separado', () {
    StockOut out(OutReason r, int cost, {int daysAgo = 0}) => StockOut(
      id: '$r-$cost',
      date: _now.subtract(Duration(days: daysAgo)),
      presentationId: 'p',
      productName: 'X',
      unitShort: 'kg',
      quantity: 1,
      costCents: cost,
      reason: r,
    );
    final report = buildReport(
      period: ReportPeriod.hoy,
      now: _now,
      sales: const [],
      purchases: const [],
      movements: const [],
      stockOuts: [
        out(OutReason.propio, 500),
        out(OutReason.propio, 200, daysAgo: 3),
        out(OutReason.noVendible, 300),
        out(OutReason.faltante, 100),
        out(OutReason.sobrante, 0),
      ],
    );
    expect(report.homeUseCents, 500);
    expect(report.shrinkCents, 400);
  });

  group('Saco de peso aproximado', () {
    test('la compra guarda el ± de todos los sacos en el lote', () {
      const line = PurchaseLine(
        presentationId: 'p-arroz',
        productName: 'Arroz',
        purchaseUnit: 'Saco',
        factor: 50,
        purchaseQuantity: 3,
        totalCostCents: 45000,
        saleUnitShort: 'kg',
        tolerancePerUnit: 1,
      );
      expect(line.tolerance, 3);
      final c = _container();
      addTearDown(c.dispose);
      c.read(purchasesProvider.notifier).register(lines: [line]);
      expect(openTolerance(c.read(lotsProvider), 'p-arroz'), 3);
      expect(_stock(c), 160);
    });

    test('el stock se muestra aproximado', () {
      const p = Presentation(
        id: 'p',
        label: 'a granel',
        unit: SaleUnit.kg,
        priceCents: 420,
        stock: 48.5,
      );
      expect(p.stockTextWith(tolerance: 1), 'Quedan ≈ 48.5 kg (± 1 kg)');
      expect(p.stockTextWith(), 'Quedan 48.5 kg');
    });

    test('un ± muy grande para el saco no se acepta', () {
      final bad = Purchase(
        id: 'c',
        date: _now,
        lines: const [
          PurchaseLine(
            presentationId: 'p',
            productName: 'Arroz',
            purchaseUnit: 'Saco',
            factor: 50,
            purchaseQuantity: 1,
            totalCostCents: 15000,
            saleUnitShort: 'kg',
            tolerancePerUnit: 30,
          ),
        ],
      );
      expect(validatePurchase(bad, _now).join(), contains('muy grande'));
    });
  });

  group('Se acabó el saco', () {
    test('si quedaba algo, se anota con su motivo y los lotes se cierran', () {
      final c = _container();
      addTearDown(c.dispose);
      final ctrl = c.read(stockOutsProvider.notifier);
      expect(ctrl.closeOut(presentationId: 'p-arroz'), isNull);
      final r = ctrl.closeOut(
        presentationId: 'p-arroz',
        reason: OutReason.peso,
      )!;
      expect(_stock(c), 0);
      expect(r.out!.out.quantity, 10);
      expect(r.out!.out.reason, OutReason.peso);
      expect(
        c
            .read(lotsProvider)
            .where((l) => l.presentationId == 'p-arroz')
            .every((l) => l.remaining == 0),
        isTrue,
      );
      ctrl.undoClose(r);
      expect(_stock(c), 10);
      expect(c.read(stockOutsProvider), isEmpty);
      expect(
        {
          for (final l in c.read(lotsProvider))
            if (l.presentationId == 'p-arroz') l.id: l.remaining,
        },
        {'l1': 4, 'l2': 6},
      );
    });

    test('si se vendió de más, se anota lo que sobró', () {
      final c = _container();
      addTearDown(c.dispose);
      c.read(inventoryProvider.notifier).adjustStock('p-arroz', -10.8);
      c.read(lotsProvider.notifier).closeAll('p-arroz');
      final ctrl = c.read(stockOutsProvider.notifier);
      final r = ctrl.closeOut(presentationId: 'p-arroz')!;
      expect(_stock(c), 0);
      expect(r.out!.out.reason, OutReason.sobrante);
      expect(r.out!.out.quantity, closeTo(-0.8, 1e-9));
      ctrl.undoClose(r);
      expect(_stock(c), closeTo(-0.8, 1e-9));
    });

    test('si cuadra justo, solo cierra los lotes', () {
      final c = _container();
      addTearDown(c.dispose);
      c.read(inventoryProvider.notifier).adjustStock('p-arroz', -10);
      final r = c
          .read(stockOutsProvider.notifier)
          .closeOut(presentationId: 'p-arroz')!;
      expect(r.out, isNull);
      expect(r.takes, hasLength(2));
      expect(c.read(stockOutsProvider), isEmpty);
    });
  });
}
