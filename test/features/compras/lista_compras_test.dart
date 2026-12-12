import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/app.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/compras/domain/lista_compras.dart';
import 'package:caserito/features/compras/presentation/lista_compras_controller.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';

const _arroz = ProductType(
  id: 't-arroz',
  name: 'Arroz extra',
  category: 'Abarrotes',
  presentations: [
    Presentation(
      id: 'p-arroz',
      label: 'A granel',
      unit: SaleUnit.kg,
      priceCents: 450,
      stock: 2.5,
      minStock: 10,
    ),
  ],
);

ProviderContainer _container() {
  final c = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 1, 10)),
    ],
  );
  final inv = c.read(inventoryProvider.notifier);
  for (final t in [...c.read(inventoryProvider)]) {
    inv.remove(t.id);
  }
  inv.upsert(_arroz);
  return c;
}

void main() {
  group('Cantidad sugerida', () {
    test('vuelve al doble del mínimo, al medio kilo hacia arriba', () {
      expect(suggestedQuantity(_arroz.presentations.first), 17.5);
    });
    test('por unidad redondea hacia arriba y nunca menos de 1', () {
      const p = Presentation(
        id: 'x',
        label: '',
        unit: SaleUnit.unidad,
        priceCents: 100,
        stock: 0,
        minStock: 0,
      );
      expect(suggestedQuantity(p), 1);
      expect(suggestedQuantity(p.copyWith(minStock: 6, stock: 2.4)), 10);
    });
  });

  group('Lista', () {
    test('se llena sola con lo que está en stock bajo', () {
      final c = _container();
      addTearDown(c.dispose);
      final items = c.read(shoppingListProvider).items;
      expect(items.single.name, 'Arroz extra a granel');
      expect(items.single.suggested, isTrue);
      expect(items.single.quantity, 17.5);
    });

    test('la sugerencia desaparece si el stock se recupera', () {
      final c = _container();
      addTearDown(c.dispose);
      c.read(inventoryProvider.notifier).adjustStock('p-arroz', 20);
      expect(c.read(shoppingListProvider).items, isEmpty);
    });

    test('quitar una sugerencia no la vuelve a sugerir hasta reponer', () {
      final c = _container();
      addTearDown(c.dispose);
      final ctrl = c.read(shoppingListProvider.notifier);
      ctrl.remove(c.read(shoppingListProvider).items.single.id);
      c.read(inventoryProvider.notifier).adjustStock('p-arroz', -0.5);
      expect(c.read(shoppingListProvider).items, isEmpty);
      // Se repone y vuelve a bajar: se sugiere de nuevo.
      c.read(inventoryProvider.notifier).adjustStock('p-arroz', 30);
      c.read(inventoryProvider.notifier).adjustStock('p-arroz', -30);
      expect(c.read(shoppingListProvider).items, hasLength(1));
    });

    test(
      'agregar texto libre, marcar, cambiar cantidad y quitar comprados',
      () {
        final c = _container();
        addTearDown(c.dispose);
        final ctrl = c.read(shoppingListProvider.notifier);
        ctrl.addFreeText('Bolsas');
        final bolsas = c
            .read(shoppingListProvider)
            .items
            .firstWhere((i) => i.name == 'Bolsas');
        ctrl.setQuantity(bolsas.id, 3);
        ctrl.toggle(bolsas.id);
        expect(c.read(pendingPurchasesProvider), 1);
        ctrl.clearChecked();
        expect(c.read(shoppingListProvider).items.map((i) => i.name), [
          'Arroz extra a granel',
        ]);
      },
    );

    test('agregar un producto que ya está suma la cantidad', () {
      final c = _container();
      addTearDown(c.dispose);
      final ctrl = c.read(shoppingListProvider.notifier);
      ctrl.addPresentation(_arroz, _arroz.presentations.first, quantity: 2.5);
      expect(c.read(shoppingListProvider).items.single.quantity, 20);
    });

    test('texto para compartir', () {
      final text = shoppingListText(const [
        ShoppingItem(id: '1', name: 'Arroz', quantity: 17.5, unitShort: 'kg'),
        ShoppingItem(
          id: '2',
          name: 'Bolsas',
          quantity: 3,
          unitShort: 'unid.',
          checked: true,
        ),
      ]);
      expect(text, contains('Arroz — 17.5 kg'));
      expect(text, isNot(contains('Bolsas')));
    });
  });

  for (final (name, size) in [
    ('móvil', const Size(390, 844)),
    ('tablet', const Size(820, 1100)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    testWidgets('lista de compras sin desbordes ($name)', (t) async {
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
      if (name == 'móvil') {
        await t.tap(find.bySemanticsLabel('Más').first);
        await t.pumpAndSettle();
      }
      await t.tap(find.bySemanticsLabel('Compras').first);
      await t.pumpAndSettle();
      expect(find.text('Lista de compras'), findsOneWidget);
      expect(find.text('Sugeridos por stock bajo'), findsOneWidget);
      expect(t.takeException(), isNull);

      // Agregar algo escrito y marcar la primera sugerencia.
      await t.enterText(find.byType(TextField).first, 'Velas');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(
        c.read(shoppingListProvider).items.any((i) => i.name == 'Velas'),
        isTrue,
      );
      await t.tap(
        find.bySemanticsLabel(RegExp(r'^Marcar como comprado')).first,
      );
      await t.pumpAndSettle();
      expect(find.text('Comprados'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
