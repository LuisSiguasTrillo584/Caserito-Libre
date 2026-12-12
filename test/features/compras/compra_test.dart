import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/app.dart';
import 'package:caserito/core/router/app_router.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/compras/domain/compra.dart';
import 'package:caserito/features/compras/presentation/compras_controller.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:caserito/features/ventas/presentation/venta_controller.dart';

final _now = DateTime(2026, 12, 1, 10);

Lot _lot(String id, double qty, int cost, {DateTime? expiry, int day = 1}) =>
    Lot(
      id: id,
      presentationId: 'p',
      quantity: qty,
      remaining: qty,
      unitCostCents: cost,
      receivedAt: DateTime(2026, 11, day),
      expiry: expiry,
    );

const _yogur = ProductType(
  id: 't-y',
  name: 'Yogur',
  category: 'Lácteos',
  presentations: [
    Presentation(
      id: 'p-y',
      label: '1 L',
      unit: SaleUnit.unidad,
      priceCents: 690,
      stock: 0,
      minStock: 2,
    ),
  ],
);

ProviderContainer _container() {
  final c = ProviderContainer(
    overrides: [clockProvider.overrideWithValue(() => _now)],
  );
  final inv = c.read(inventoryProvider.notifier);
  for (final t in [...c.read(inventoryProvider)]) {
    inv.remove(t.id);
  }
  inv.upsert(_yogur);
  // Sin lotes de demostración.
  c.read(lotsProvider.notifier);
  return c;
}

void main() {
  group('FEFO', () {
    test('sale primero lo que vence antes; sin vencimiento al final', () {
      final order = fefoOrder([
        _lot('sin', 5, 100),
        _lot('tarde', 5, 100, expiry: DateTime(2027, 2, 1)),
        _lot('pronto', 5, 100, expiry: DateTime(2026, 12, 5)),
      ]).map((l) => l.id);
      expect(order, ['pronto', 'tarde', 'sin']);
    });

    test('a igual vencimiento, sale primero lo que llegó antes', () {
      final e = DateTime(2026, 12, 20);
      final order = fefoOrder([
        _lot('nuevo', 1, 1, expiry: e, day: 20),
        _lot('viejo', 1, 1, expiry: e, day: 2),
      ]).map((l) => l.id);
      expect(order, ['viejo', 'nuevo']);
    });

    test('reparte entre lotes y calcula el costo real', () {
      final plan = planFefo(
        [
          _lot('a', 2, 500, expiry: DateTime(2026, 12, 3)),
          _lot('b', 10, 550, expiry: DateTime(2026, 12, 30)),
        ],
        'p',
        5,
      );
      expect(plan.takes.map((t) => (t.lotId, t.quantity)), [
        ('a', 2.0),
        ('b', 3.0),
      ]);
      expect(plan.takes.fold(0, (s, t) => s + t.costCents), 2650);
      expect(plan.missing, 0);
    });

    test('lo que no tiene lote queda sin costo', () {
      final plan = planFefo([_lot('a', 1, 500)], 'p', 3);
      expect(plan.missing, 2);
    });

    test('costo promedio y margen', () {
      final avg = averageCostCents([_lot('a', 2, 400), _lot('b', 2, 500)], 'p');
      expect(avg, 450);
      expect(marginPercent(450, 600), closeTo(25, 0.01));
    });
  });

  group('Renglón de compra', () {
    test('2 sacos de 50 kg por S/ 380 = 100 kg a S/ 3.80', () {
      const l = PurchaseLine(
        presentationId: 'p',
        productName: 'Arroz',
        purchaseUnit: 'Saco',
        factor: 50,
        purchaseQuantity: 2,
        totalCostCents: 38000,
        saleUnitShort: 'kg',
      );
      expect(l.saleQuantity, 100);
      expect(l.unitCostCents, 380);
    });

    test('validación', () {
      final errores = validatePurchase(
        Purchase(
          id: 'x',
          date: _now,
          lines: [
            PurchaseLine(
              presentationId: 'p',
              productName: 'Yogur',
              purchaseUnit: 'unid.',
              factor: 1,
              purchaseQuantity: 0,
              totalCostCents: 0,
              saleUnitShort: 'unid.',
              expiry: DateTime(2026, 11, 1),
            ),
          ],
        ),
        _now,
      );
      expect(errores, contains('Falta la cantidad comprada.'));
      expect(errores, contains('Falta cuánto pagaste.'));
      expect(errores, contains('La fecha de vencimiento ya pasó.'));
    });

    test('fecha del empaque', () {
      expect(parseExpiry('15/03/27'), DateTime(2027, 3, 15));
      expect(parseExpiry('5-1-2027'), DateTime(2027, 1, 5));
      expect(parseExpiry('31/02/27'), isNull);
      expect(parseExpiry('hola'), isNull);
    });
  });

  group('Compra y venta conectadas', () {
    test('registrar compra suma stock, crea lote y marca vencimiento', () {
      final c = _container();
      addTearDown(c.dispose);
      c
          .read(purchasesProvider.notifier)
          .register(
            supplier: 'Mayorista',
            lines: [
              PurchaseLine(
                presentationId: 'p-y',
                productName: 'Yogur 1 L',
                purchaseUnit: 'Caja',
                factor: 12,
                purchaseQuantity: 1,
                totalCostCents: 6000,
                saleUnitShort: 'unid.',
                expiry: _now.add(const Duration(days: 5)),
              ),
            ],
          );
      final p = c.read(inventoryProvider).single.presentations.single;
      expect(p.stock, 12);
      expect(p.nearestExpiry, _now.add(const Duration(days: 5)));
      expect(
        c.read(lotsProvider.notifier).lotsOf('p-y').single.unitCostCents,
        500,
      );
      expect(c.read(purchasesProvider).unitMemory['p-y']!.factor, 12);
    });

    test(
      'vender sale FEFO con costo real; deshacer devuelve al lote',
      () async {
        final c = _container();
        addTearDown(c.dispose);
        final compras = c.read(purchasesProvider.notifier);
        PurchaseLine line(int cost, int days) => PurchaseLine(
          presentationId: 'p-y',
          productName: 'Yogur 1 L',
          purchaseUnit: 'unid.',
          factor: 1,
          purchaseQuantity: 4,
          totalCostCents: cost * 4,
          saleUnitShort: 'unid.',
          expiry: _now.add(Duration(days: days)),
        );
        compras.register(lines: [line(550, 20)]);
        compras.register(lines: [line(500, 4)]); // vence antes
        final sale = c.read(saleControllerProvider.notifier);
        final yogur = c.read(saleCatalogProvider).single;
        sale.add(yogur, 5);
        final s = await sale.checkout();
        // 4 del lote que vence antes a S/ 5.00 + 1 del otro a S/ 5.50.
        expect(s!.costCents, 2550);
        expect(s.profitCents, 690 * 5 - 2550);
        expect(s.uncostedLines, 0);
        final lots = c.read(lotsProvider.notifier).lotsOf('p-y');
        expect(lots.single.remaining, 3);
        await sale.undoLast();
        expect(
          c.read(lotsProvider.notifier).lotsOf('p-y').map((l) => l.remaining),
          [4.0, 4.0],
        );
      },
    );
  });

  for (final (name, size) in [
    ('móvil', const Size(390, 900)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    testWidgets('registrar compra completa ($name)', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await t.pumpWidget(
        UncontrolledProviderScope(container: c, child: const CaseritoApp()),
      );
      await t.pumpAndSettle();
      for (final d in '1234'.split('')) {
        await t.tap(find.bySemanticsLabel(d).first);
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.pump(const Duration(milliseconds: 300));
      await t.pumpAndSettle();
      c.read(routerProvider).go('/compras/registrar');
      await t.pumpAndSettle();
      expect(find.text('Agrega lo que compraste'), findsOneWidget);

      await t.tap(find.text('Agregar producto'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, 'arroz granel');
      await t.pumpAndSettle();
      await t.tap(find.text('Arroz extra a granel (ficticio)'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);

      await t.tap(find.bySemanticsLabel('Por bulto'));
      await t.pumpAndSettle();
      await t.enterText(
        find.widgetWithText(TextField, '¿Cuántos kg trae cada saco?'),
        '50',
      );
      await t.enterText(find.widgetWithText(TextField, 'Cantidad'), '2');
      await t.enterText(
        find.widgetWithText(TextField, 'Pagaste en total'),
        '380',
      );
      await t.pumpAndSettle();
      expect(find.textContaining('te sale a S/ 3.80 por kg'), findsOneWidget);
      expect(find.textContaining('ganas S/ 0.70 por kg'), findsOneWidget);

      final save = find.widgetWithText(FilledButton, 'Registrar compra');
      await t.scrollUntilVisible(
        save,
        300,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.tap(save);
      await t.pumpAndSettle();
      final arroz = c
          .read(inventoryProvider)
          .firstWhere((x) => x.id == 't-arroz')
          .presentations
          .first;
      expect(arroz.stock, 102.5);
      expect(find.textContaining('Compra registrada'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
