import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/app.dart';

Future<void> _pumpApp(WidgetTester t, Size size) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(const ProviderScope(child: CaseritoApp()));
  await t.pumpAndSettle();
}

Future<void> _enterPin(WidgetTester t, String pin) async {
  for (final d in pin.split('')) {
    await t.tap(find.bySemanticsLabel(d).first);
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.pump(const Duration(milliseconds: 200));
  await t.pumpAndSettle();
}

void main() {
  for (final (name, size) in [
    ('móvil', const Size(390, 844)),
    ('tablet', const Size(800, 1100)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    testWidgets('acceso con PIN lleva a Inicio sin desbordes ($name)', (
      t,
    ) async {
      await _pumpApp(t, size);
      expect(find.text('Ingresa tu PIN'), findsOneWidget);
      expect(t.takeException(), isNull);

      await _enterPin(t, '1234');
      expect(find.text('Ingresa tu PIN'), findsNothing);
      expect(find.text('Vendido hoy'), findsOneWidget);
      expect(find.textContaining('ficticios'), findsWidgets);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('PIN incorrecto no deja pasar', (t) async {
    await _pumpApp(t, const Size(390, 844));
    await _enterPin(t, '9999');
    expect(find.text('Ingresa tu PIN'), findsOneWidget);
    expect(find.textContaining('Te quedan 4 intentos'), findsOneWidget);
  });

  testWidgets('Bloquear vuelve a la pantalla de PIN', (t) async {
    await _pumpApp(t, const Size(390, 844));
    await _enterPin(t, '1234');
    await t.tap(find.byTooltip('Bloquear (pedir PIN)'));
    await t.pumpAndSettle();
    expect(find.text('Ingresa tu PIN'), findsOneWidget);
  });

  testWidgets('Más permite cambiar la tipografía', (t) async {
    await _pumpApp(t, const Size(390, 844));
    await _enterPin(t, '1234');
    await t.tap(find.bySemanticsLabel('Más').first);
    await t.pumpAndSettle();
    // Las opciones están plegadas: se abre la de Tipografía.
    final pregunta = find.bySemanticsLabel(RegExp(r'^Tipografía: '));
    await t.scrollUntilVisible(pregunta, 300);
    await t.ensureVisible(pregunta);
    await t.pumpAndSettle();
    await t.tap(pregunta);
    await t.pumpAndSettle();
    final lexend = find.bySemanticsLabel(RegExp(r'^Tipografía Lexend'));
    await t.scrollUntilVisible(lexend, 300);
    // La barra inferior flota sobre la lista: se lleva la opción arriba.
    await t.ensureVisible(lexend);
    await t.pumpAndSettle();
    await t.tap(lexend);
    await t.pumpAndSettle();
    final ctx = t.element(find.text('Tipografía').first);
    expect(Theme.of(ctx).textTheme.bodyLarge?.fontFamily, 'Lexend');
  });

  testWidgets('escritorio: Ctrl+2 abre Inventario', (t) async {
    await _pumpApp(t, const Size(1440, 900));
    await _enterPin(t, '1234');
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.digit2);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
    expect(find.textContaining('por reponer'), findsOneWidget);
  });

  testWidgets('escritorio: Nueva venta muestra el panel lateral', (t) async {
    await _pumpApp(t, const Size(1440, 900));
    await _enterPin(t, '1234');
    await t.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.digit3);
    await t.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await t.pumpAndSettle();
    expect(find.text('Venta actual'), findsOneWidget);
    expect(find.text('Cobrar (F12)'), findsOneWidget);
  });
}
