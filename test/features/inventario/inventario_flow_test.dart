import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/app.dart';
import 'package:caserito/features/compras/domain/compra.dart';
import 'package:caserito/features/compras/presentation/compras_controller.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/inventario/presentation/producto_form_page.dart';
import 'package:caserito/features/inventario/domain/salida.dart';
import 'package:caserito/features/inventario/presentation/salidas_controller.dart';
import 'package:caserito/core/widgets/widgets.dart';
import 'package:caserito/features/ventas/presentation/venta_controller.dart';

late ProviderContainer _c;

/// El desplazamiento propio del formulario (no la lista de abajo).
final _formScroll = find
    .descendant(
      of: find.byType(ProductoFormPage),
      matching: find.byType(Scrollable),
    )
    .first;

/// Lleva [f] a la vista del formulario (entero, no solo un borde).
Future<void> _show(WidgetTester t, Finder f) async {
  await t.scrollUntilVisible(f, 200, scrollable: _formScroll);
  await t.ensureVisible(f.first);
  await t.pumpAndSettle();
}

Future<void> _openInventory(WidgetTester t, Size size) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  _c = ProviderContainer();
  addTearDown(_c.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(container: _c, child: const CaseritoApp()),
  );
  await t.pumpAndSettle();
  for (final d in '1234'.split('')) {
    await t.tap(find.bySemanticsLabel(d).first);
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.pump(const Duration(milliseconds: 300));
  await t.pumpAndSettle();
  final nav = find.bySemanticsLabel('Inventario');
  await t.tap(nav.first);
  await t.pumpAndSettle();
}

void main() {
  for (final (name, size) in [
    ('móvil', const Size(390, 844)),
    ('tablet', const Size(820, 1100)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    testWidgets('inventario y ficha sin desbordes ($name)', (t) async {
      await _openInventory(t, size);
      expect(find.textContaining('por reponer'), findsOneWidget);
      expect(t.takeException(), isNull);

      // Busca y abre la ficha de Huevos (3 presentaciones).
      await t.enterText(find.byType(TextField).first, 'huevos');
      await t.pumpAndSettle();
      final huevos = find.text('Huevos (ficticio)');
      await t.ensureVisible(huevos.first);
      await t.tap(huevos.first);
      await t.pumpAndSettle();
      expect(find.text('Ficha del producto'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('búsqueda sin resultados no ofrece crear producto', (t) async {
    await _openInventory(t, const Size(390, 844));
    await t.enterText(find.byType(TextField).first, 'zzzz');
    await t.pumpAndSettle();
    expect(find.text('Sin resultados'), findsOneWidget);
    expect(find.text('Agrega tu primer producto'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('las tarjetas muestran cuánto queda', (t) async {
    await _openInventory(t, const Size(390, 844));
    expect(find.textContaining('Stock:'), findsWidgets);
    // Las tarjetas ya no muestran precios: solo el stock.
    expect(find.textContaining('S/'), findsNothing);
  });

  testWidgets('desde la ficha se registra una compra de ese producto', (
    t,
  ) async {
    await _openInventory(t, const Size(390, 900));
    await t.enterText(find.byType(TextField).first, 'huevos');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Huevos (ficticio)').first);
    await t.tap(find.text('Huevos (ficticio)').first);
    await t.pumpAndSettle();
    final buy = find.text('Registrar compra');
    await t.scrollUntilVisible(
      buy.first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Que la barra inferior no lo tape.
    await t.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await t.pumpAndSettle();
    await t.tap(buy.first);
    await t.pumpAndSettle();
    expect(find.textContaining('Huevos'), findsWidgets);
    expect(find.text('Pagaste en total'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('sacar del stock para la casa y deshacer', (t) async {
    await _openInventory(t, const Size(390, 900));
    await t.enterText(find.byType(TextField).first, 'huevos');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Huevos (ficticio)').first);
    await t.tap(find.text('Huevos (ficticio)').first);
    await t.pumpAndSettle();
    final type = _c
        .read(inventoryProvider)
        .firstWhere((x) => x.name.startsWith('Huevos'));
    final p = type.presentations.first;
    double stock() =>
        _c.read(inventoryProvider.notifier).findPresentation(p.id)!.$2.stock;
    final before = stock();

    final out = find.text('Sacar del stock');
    await t.scrollUntilVisible(
      out.first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await t.pumpAndSettle();
    await t.tap(out.first);
    await t.pumpAndSettle();
    expect(find.text('¿Por qué sale?'), findsOneWidget);
    expect(find.text('Para mi casa'), findsOneWidget);
    expect(t.takeException(), isNull);

    await t.enterText(find.widgetWithText(TextField, '¿Cuánto sacas?'), '2');
    await t.pumpAndSettle();
    final confirm = find.widgetWithText(PrimaryButton, 'Sacar del stock');
    await t.ensureVisible(confirm);
    await t.pumpAndSettle();
    await t.tap(confirm);
    await t.pumpAndSettle();
    expect(stock(), before - 2);
    expect(_c.read(stockOutsProvider).single.reason, OutReason.propio);
    expect(find.textContaining('Listo: salieron 2'), findsOneWidget);

    await t.tap(find.text('Deshacer'));
    await t.pumpAndSettle();
    expect(stock(), before);
    expect(_c.read(stockOutsProvider), isEmpty);
    expect(t.takeException(), isNull);
  });

  testWidgets('se acabó el saco: pregunta qué pasó con lo que quedaba', (
    t,
  ) async {
    await _openInventory(t, const Size(390, 900));
    await t.enterText(find.byType(TextField).first, 'azucar');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Azúcar rubia (ficticio)').first);
    await t.tap(find.text('Azúcar rubia (ficticio)').first);
    await t.pumpAndSettle();
    final p = _c
        .read(inventoryProvider)
        .firstWhere((x) => x.name.startsWith('Azúcar'))
        .presentations
        .first;
    double stock() =>
        _c.read(inventoryProvider.notifier).findPresentation(p.id)!.$2.stock;
    final before = stock();

    final close = find.text('Se acabó el saco');
    await t.scrollUntilVisible(
      close.first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // Al centro, lejos de la barra inferior.
    await Scrollable.ensureVisible(t.element(close.first), alignment: 0.4);
    await t.pumpAndSettle();
    await t.tap(close.first);
    await t.pumpAndSettle();
    expect(find.text('¿Se acabó el saco?'), findsOneWidget);
    expect(find.text('Diferencia de peso'), findsOneWidget);
    expect(t.takeException(), isNull);

    // Sin elegir motivo, avisa.
    await t.tap(find.widgetWithText(PrimaryButton, 'Sí, se acabó'));
    await t.pumpAndSettle();
    expect(find.text('Elige qué pasó con lo que quedaba.'), findsOneWidget);

    await t.tap(find.text('Para mi casa'));
    await t.pumpAndSettle();
    final ok = find.widgetWithText(PrimaryButton, 'Sí, se acabó');
    await t.ensureVisible(ok);
    await t.pumpAndSettle();
    await t.tap(ok);
    await t.pumpAndSettle();
    expect(stock(), 0);
    expect(_c.read(stockOutsProvider).single.reason, OutReason.propio);

    await t.tap(find.text('Deshacer'));
    await t.pumpAndSettle();
    expect(stock(), before);
    expect(t.takeException(), isNull);
  });

  testWidgets('crear producto con 2 presentaciones lo agrega a la venta', (
    t,
  ) async {
    await _openInventory(t, const Size(390, 900));
    await t.tap(find.bySemanticsLabel('Nuevo producto').first);
    await t.pumpAndSettle();
    expect(find.text('Nuevo producto'), findsWidgets);

    await t.enterText(
      find.widgetWithText(TextField, 'Nombre del producto *'),
      'Galletas de soda',
    );
    final golosinas = find.widgetWithText(ChoiceChip, 'Golosinas');
    await t.scrollUntilVisible(golosinas, 200, scrollable: _formScroll);
    await t.pumpAndSettle();
    await t.tap(golosinas.first);
    await t.pumpAndSettle();

    final sizes = find.widgetWithText(TextField, 'Tamaño o forma');
    await t.scrollUntilVisible(sizes, 200, scrollable: _formScroll);
    await t.enterText(sizes.first, 'Paquete');
    await t.enterText(
      find.widgetWithText(TextField, 'Precio por unidad *'),
      '1,20',
    );
    await t.pumpAndSettle();

    final add = find.bySemanticsLabel('Agregar presentación');
    await t.scrollUntilVisible(add, 300, scrollable: _formScroll);
    await t.tap(add);
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextField, 'Tamaño o forma').last,
      'Six pack',
    );
    await t.enterText(
      find.widgetWithText(TextField, 'Precio por unidad *').last,
      '6.50',
    );
    await t.pumpAndSettle();

    final save = find.text('Guardar producto');
    await t.scrollUntilVisible(save, 300, scrollable: _formScroll);
    await t.ensureVisible(save);
    await t.pumpAndSettle();
    await t.tap(save);
    await t.pumpAndSettle();

    final created = _c
        .read(inventoryProvider)
        .firstWhere((p) => p.name == 'Galletas de soda');
    expect(created.category, 'Golosinas');
    expect(created.presentations.map((p) => p.priceCents), [120, 650]);
    expect(
      _c.read(saleCatalogProvider).map((p) => p.name),
      containsAll(['Galletas de soda Paquete', 'Galletas de soda Six pack']),
    );
    expect(find.text('Ficha del producto'), findsOneWidget);
  });

  testWidgets('un fresco con costo entra como lote con su vencimiento', (
    t,
  ) async {
    await _openInventory(t, const Size(390, 900));
    await t.tap(find.bySemanticsLabel('Nuevo producto').first);
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextField, 'Nombre del producto *'),
      'Lechuga',
    );
    final frescos = find.widgetWithText(ChoiceChip, 'Frescos');
    await _show(t, frescos);
    await t.tap(frescos.first);
    await t.pumpAndSettle();

    // Frescos sugiere "Fresco": pide cuántos días dura.
    final dura = find.widgetWithText(TextField, 'Dura unos *');
    await _show(t, dura);
    await t.enterText(dura, '4');
    await t.pumpAndSettle();

    final price = find.widgetWithText(TextField, 'Precio por unidad *');
    await _show(t, price);
    await t.enterText(price, '1.50');
    await t.enterText(
      find.widgetWithText(TextField, 'Te costó por unidad'),
      '1.00',
    );
    await t.pumpAndSettle();
    expect(
      find.text('Ganas S/ 0.50 por unidad (33 % del precio).'),
      findsOneWidget,
    );
    await _show(t, find.widgetWithText(TextField, 'Stock actual'));
    await t.enterText(find.widgetWithText(TextField, 'Stock actual'), '10');
    await t.pumpAndSettle();
    expect(find.textContaining('Lo de hoy vence el'), findsOneWidget);

    final save = find.text('Guardar producto');
    await t.scrollUntilVisible(save, 300, scrollable: _formScroll);
    await t.ensureVisible(save);
    await t.pumpAndSettle();
    await t.tap(save);
    await t.pumpAndSettle();

    final created = _c
        .read(inventoryProvider)
        .firstWhere((p) => p.name == 'Lechuga');
    expect(created.expiryKind, ExpiryKind.fresh);
    expect(created.shelfLifeDays, 4);
    final lot = _c
        .read(lotsProvider)
        .singleWhere((l) => l.presentationId == created.presentations.first.id);
    final today = DateTime.now();
    expect(lot.unitCostCents, 100);
    expect(lot.remaining, 10);
    final due = DateTime(today.year, today.month, today.day + 4);
    expect(lot.expiry, due);
    expect(find.text('Vencimiento'), findsOneWidget);
    expect(find.textContaining(formatDate(due)), findsOneWidget);

    // Al comprar más, la fecha ya viene calculada (hoy + 4 días).
    final buy = find.text('Registrar compra');
    await t.scrollUntilVisible(
      buy.first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await t.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await t.pumpAndSettle();
    await t.tap(buy.first);
    await t.pumpAndSettle();
    expect(find.widgetWithText(TextField, formatDate(due)), findsOneWidget);
  });

  testWidgets('avisa si se vende más barato de lo que costó', (t) async {
    await _openInventory(t, const Size(390, 900));
    await t.tap(find.bySemanticsLabel('Nuevo producto').first);
    await t.pumpAndSettle();
    final price = find.widgetWithText(TextField, 'Precio por unidad *');
    await _show(t, price);
    await t.enterText(price, '1.00');
    await t.enterText(
      find.widgetWithText(TextField, 'Te costó por unidad'),
      '1.20',
    );
    await t.pumpAndSettle();
    expect(
      find.text(
        'Lo vendes más barato de lo que te costó: pierdes S/ 0.20 por unidad.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('guardar sin datos muestra los errores', (t) async {
    await _openInventory(t, const Size(390, 900));
    await t.tap(find.bySemanticsLabel('Nuevo producto').first);
    await t.pumpAndSettle();
    final save = find.text('Guardar producto');
    await t.scrollUntilVisible(save, 300, scrollable: _formScroll);
    await t.ensureVisible(save);
    await t.pumpAndSettle();
    await t.tap(save);
    await t.pumpAndSettle();
    expect(
      find.textContaining('Escribe el nombre del producto'),
      findsOneWidget,
    );
    expect(find.textContaining('Elige una categoría'), findsOneWidget);
  });

  testWidgets('escritorio: Ctrl+N abre Nuevo producto', (t) async {
    await _openInventory(t, const Size(1440, 900));
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.keyN);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
    expect(
      find.widgetWithText(TextField, 'Nombre del producto *'),
      findsOneWidget,
    );
  });
}
