import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/theme/caserito_theme.dart';
import 'package:caserito/features/ventas/presentation/nueva_venta_page.dart';
import 'package:caserito/features/ventas/presentation/venta_controller.dart';

late ProviderContainer _container;

Future<void> _pumpPage(WidgetTester t, Size size) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  _container = ProviderContainer();
  addTearDown(_container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: _container,
      child: MaterialApp(
        theme: CaseritoTheme.light(),
        home: const Scaffold(body: NuevaVentaPage()),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Finder _tile(String name) => find.bySemanticsLabel(RegExp('^$name'));

void main() {
  testWidgets('móvil: 3 productos y cobro exacto en 5 toques', (t) async {
    await _pumpPage(t, const Size(390, 844));
    var taps = 0;
    Future<void> tap(Finder f) async {
      await t.tap(f.first);
      taps++;
      await t.pumpAndSettle();
    }

    await tap(_tile('Pan francés'));
    await tap(_tile('Gaseosa 500 ml'));
    await tap(_tile('Pan francés'));
    // 2 panes (S/ 0.60) + gaseosa (S/ 2.50) = S/ 3.10
    expect(_container.read(saleControllerProvider).totalCents, 310);
    expect(find.text('S/ 3.10'), findsWidgets);

    await tap(find.widgetWithText(FilledButton, 'Cobrar'));
    await tap(find.text('Monto exacto · registrar'));

    expect(taps, 5);
    expect(_container.read(saleControllerProvider).isEmpty, isTrue);
    expect(find.textContaining('Venta registrada · S/ 3.10'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('móvil: producto a granel con atajo de ½ kg', (t) async {
    await _pumpPage(t, const Size(390, 844));
    await t.enterText(find.byType(TextField).first, 'azucar granel');
    await t.pumpAndSettle();
    await t.tap(_tile('Azúcar rubia a granel').first);
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('½ kg'));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Agregar 0.5 kg · S/ 2.25'));
    await t.pumpAndSettle();
    expect(_container.read(saleControllerProvider).totalCents, 225);
  });

  testWidgets('cobro con billete muestra el vuelto', (t) async {
    await _pumpPage(t, const Size(390, 844));
    // Como haría la dueña: busca y toca.
    await t.enterText(find.byType(TextField).first, 'aceite');
    await t.pumpAndSettle();
    await t.tap(_tile('Aceite vegetal 1 L').first); // S/ 10.50
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Cobrar').first);
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Paga con S/ 20.00'));
    await t.pumpAndSettle();
    expect(find.text('Vuelto'), findsOneWidget);
    expect(find.text('S/ 9.50'), findsOneWidget);
    await t.tap(find.text('Registrar venta'));
    await t.pumpAndSettle();
    expect(find.textContaining('Vuelto S/ 9.50'), findsOneWidget);
  });

  testWidgets('escritorio: buscar + Enter agrega, código y F12 cobra', (
    t,
  ) async {
    await _pumpPage(t, const Size(1280, 860));
    // Teclado: escribir y Enter agrega el primer resultado.
    await t.enterText(find.byType(TextField).first, 'gaseosa');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    // Lector de códigos: escribe el código y Enter.
    await t.enterText(find.byType(TextField).first, '7750000000055');
    await t.testTextInput.receiveAction(TextInputAction.search);
    await t.pumpAndSettle();
    expect(_container.read(saleControllerProvider).itemCount, 2);
    expect(_container.read(saleControllerProvider).totalCents, 570);

    await t.sendKeyEvent(LogicalKeyboardKey.f12);
    await t.pumpAndSettle();
    expect(find.text('Monto exacto · registrar'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('búsqueda sin resultados muestra estado vacío', (t) async {
    await _pumpPage(t, const Size(390, 844));
    await t.enterText(find.byType(TextField).first, 'zzzz');
    await t.pumpAndSettle();
    expect(find.text('Sin resultados'), findsOneWidget);
  });

  for (final (name, size) in [
    ('móvil', const Size(360, 740)),
    ('tablet', const Size(800, 1100)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    testWidgets('sin desbordes con carrito lleno ($name)', (t) async {
      await _pumpPage(t, size);
      final ctrl = _container.read(saleControllerProvider.notifier);
      for (final p in _container.read(saleCatalogProvider)) {
        ctrl.add(p, p.unit.decimals ? 1.25 : 3);
      }
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }
}
