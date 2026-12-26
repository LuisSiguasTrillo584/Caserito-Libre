import 'dart:io';

import 'package:caserito/app.dart';
import 'package:caserito/core/router/app_router.dart';
import 'package:caserito/data/tiendas.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/inventario/presentation/widgets/estante.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Presentation _p(double stock, double min, {String label = 'A granel'}) =>
    Presentation(
      id: 'x-$label',
      label: label,
      unit: SaleUnit.kg,
      priceCents: 450,
      stock: stock,
      minStock: min,
    );

/// Letras reales de la app: la de relleno de las pruebas es mucho más ancha y
/// daría desbordes que en el celular no existen.
Future<void> _loadFonts() async {
  for (final (family, files) in [
    (
      'AtkinsonHyperlegible',
      ['AtkinsonHyperlegible-Regular', 'AtkinsonHyperlegible-Bold'],
    ),
    ('PlusJakartaSans', ['PlusJakartaSans-Variable']),
    ('PlayfairDisplay', ['PlayfairDisplay-Variable']),
  ]) {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('assets/fonts/$f.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}

Future<ProviderContainer> _open(
  WidgetTester t, {
  double textScale = 1,
  void Function(InventoryController)? prepare,
}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final c = ProviderContainer();
  addTearDown(c.dispose);
  prepare?.call(c.read(inventoryProvider.notifier));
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
  await t.tap(find.bySemanticsLabel('Inventario').first);
  await t.pumpAndSettle();
  return c;
}

/// Lleva [f] al centro, lejos de la barra inferior.
Future<void> _center(WidgetTester t, Finder f) async {
  await t.scrollUntilVisible(
    f,
    200,
    scrollable: find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        )
        .hitTestable()
        .first,
  );
  await Scrollable.ensureVisible(t.element(f.first), alignment: 0.4);
  await t.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  group('Nivel del envase', () {
    test('el mínimo queda a un tercio y lleno es tres veces el mínimo', () {
      expect(fillLevel(_p(10, 10)), closeTo(1 / 3, 0.001));
      expect(fillLevel(_p(30, 10)), 1);
      expect(fillLevel(_p(500, 10)), 1);
    });
    test('agotado se ve vacío; casi nada se nota un poquito', () {
      expect(fillLevel(_p(0, 10)), 0);
      expect(fillLevel(_p(0.1, 10)), 0.06);
    });
    test('sin stock mínimo no se inventa un nivel', () {
      expect(fillLevel(_p(5, 0)), isNull);
    });
  });

  group('Textos', () {
    test('la cantidad no se separa de su unidad', () {
      expect(joinUnits('Bolsa 5 kg'), 'Bolsa 5\u00A0kg');
      expect(joinUnits('A granel'), 'A granel');
      expect(stockQuantityText(_p(2.5, 10)), '2.5\u00A0kg');
      expect(stockQuantityText(_p(0, 10)), 'Agotado');
      expect(stockQuantityText(_p(48, 10), tolerance: 1), contains('±'));
    });
    test('vencimiento con palabras', () {
      final now = DateTime(2026, 12, 24, 22);
      expect(expiryText(DateTime(2026, 12, 24), now), 'Vence hoy');
      expect(expiryText(DateTime(2026, 12, 25), now), 'Vence mañana');
      expect(
        expiryText(DateTime(2026, 12, 27, 1), now),
        'Vence en 3\u00A0días',
      );
      expect(expiryText(DateTime(2026, 12, 23), now), 'Ya pasó su fecha');
    });
  });

  testWidgets('primero lo que toca comprar, luego los cajones', (t) async {
    await _open(t);
    expect(find.text('Para la próxima compra'), findsOneWidget);
    expect(find.text('Leche evaporada (ficticio)'), findsOneWidget);
    expect(find.text('Agotado'), findsOneWidget);
    expect(find.text('Arroz extra (ficticio)'), findsOneWidget);
    expect(find.text('Por agotarse'), findsOneWidget);
    // Con buen stock no aparece hasta abrir su cajón.
    expect(find.text('Avena (ficticio)'), findsNothing);
  });

  testWidgets('un cajón se abre, muestra su estante y se cierra', (t) async {
    await _open(t);
    await _center(t, find.text('Limpieza'));
    await t.tap(find.text('Limpieza'));
    await t.pumpAndSettle();
    expect(find.text('Detergente (ficticio)'), findsOneWidget);
    await t.tap(find.text('Limpieza'));
    await t.pumpAndSettle();
    expect(find.text('Detergente (ficticio)'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('los tres filtros siguen y buscan en toda la bodega', (t) async {
    final c = await _open(t);
    c.read(inventoryFilterProvider.notifier).setCategory('Limpieza');
    await t.pumpAndSettle();
    for (final (label, name) in [
      ('Por reponer', 'Arroz extra (ficticio)'),
      ('Por vencer', 'Yogur de fresa (ficticio)'),
      ('Agotados', 'Leche evaporada (ficticio)'),
    ]) {
      final chip = find.widgetWithText(FilterChip, label);
      await t.ensureVisible(chip);
      await t.pumpAndSettle();
      await t.tap(chip);
      await t.pumpAndSettle();
      expect(find.text('Para la próxima compra'), findsNothing);
      expect(find.text(name), findsOneWidget);
    }
    // Tocar el filtro otra vez vuelve al inicio del inventario.
    await t.tap(find.widgetWithText(FilterChip, 'Agotados'));
    await t.pumpAndSettle();
    expect(find.text('Para la próxima compra'), findsOneWidget);
  });

  testWidgets('el botón lleva a la lista de compras', (t) async {
    await _open(t);
    await _center(t, find.text('Ver lista de compras'));
    await t.tap(find.text('Ver lista de compras'));
    await t.pumpAndSettle();
    expect(find.text('Para la próxima compra'), findsNothing);
    expect(find.text('Lista de compras'), findsWidgets);
    expect(t.takeException(), isNull);
  });

  testWidgets('con todo en orden lo dice con calma', (t) async {
    await _open(
      t,
      prepare: (inv) => inv
        ..remove('t-arroz')
        ..remove('t-leche'),
    );
    expect(find.text('Por ahora tienes suficiente de todo.'), findsOneWidget);
  });

  for (final scale in [1.35, 2.0]) {
    testWidgets('peor caso con letra x$scale: nada se desborda', (t) async {
      final c = await _open(
        t,
        textScale: scale,
        prepare: (inv) {
          for (var i = 0; i < 6; i++) {
            inv.upsert(
              ProductType(
                id: 't-largo-$i',
                name: 'Arroz extra añejo graneadito del norte seleccionado $i',
                category: 'Abarrotes',
                presentations: [
                  _p(1250.755, 3000, label: 'Saco grande 49.5 kg'),
                  _p(3, 0, label: 'Suelto'),
                ],
              ),
            );
          }
        },
      );
      expect(t.takeException(), isNull);
      expect(find.textContaining('más'), findsWidgets);
      for (final cat in c.read(categoriesProvider)) {
        c.read(inventoryFilterProvider.notifier).setCategory(cat);
        await t.pumpAndSettle();
        await _center(t, find.text(cat));
        await t.drag(find.text(cat), const Offset(0, -400));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    });
  }

  for (final still in [false, true]) {
    testWidgets(
      'los cajones se cierran siempre y nada salta (quietos: $still)',
      (t) async {
        if (still) {
          t.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
        }
        t.view.physicalSize = const Size(411, 890);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final c = ProviderContainer(
          overrides: [
            isPracticeProvider.overrideWithValue(true),
            startUnlockedProvider.overrideWithValue(true),
          ],
        );
        addTearDown(c.dispose);
        await t.pumpWidget(
          UncontrolledProviderScope(container: c, child: const CaseritoApp()),
        );
        await t.pumpAndSettle();
        c.read(routerProvider).go('/inventario');
        await t.pumpAndSettle();

        final first = find.text('Abarrotes');
        final second = find.text('Bebidas');
        String? open() => c.read(inventoryFilterProvider).category;
        final list = find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .hitTestable()
            .first;
        double y(Finder f) => t.getTopLeft(f).dy;

        await _center(t, first);
        final start = y(first);
        await t.tap(first);
        await t.pump();
        expect(y(first), moreOrLessEquals(start, epsilon: 1));

        // Muy abajo en la lista, el título sigue a la mano y la cierra.
        await t.drag(list, const Offset(0, -500));
        await t.pumpAndSettle();
        expect(first.hitTestable(), findsOneWidget);
        await t.tap(first);
        await t.pumpAndSettle();
        expect(open(), isNull);
        expect(find.byType(ProductList), findsNothing);
        expect(first.hitTestable(), findsOneWidget);

        // Abrir otra con la primera abierta: el título tocado no se mueve.
        await t.tap(first);
        await t.pumpAndSettle();
        for (
          var i = 0;
          i < 20 && second.hitTestable().evaluate().isEmpty;
          i++
        ) {
          await t.drag(list, const Offset(0, -150));
          await t.pumpAndSettle();
        }
        final before = y(second);
        await t.tap(second);
        for (var i = 0; i < 5; i++) {
          await t.pump(const Duration(milliseconds: 60));
          expect(y(second), moreOrLessEquals(before, epsilon: 1));
        }
        await t.pumpAndSettle();
        expect(open(), 'Bebidas');
        expect(find.byType(ProductList), findsOneWidget);
        // Los productos empiezan debajo de su título, sin taparse.
        expect(t.getTopLeft(find.byType(ProductList)).dy, greaterThan(before));
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('el aviso de fechas cuenta, sin señalar un producto', (t) async {
    await _open(t);
    final notice = find.text('Revisa las fechas');
    await _center(t, notice);
    expect(notice, findsOneWidget);
    expect(
      find.textContaining(RegExp(r'^\d+ productos? (vence|vencen) pronto$')),
      findsOneWidget,
    );
  });
}
