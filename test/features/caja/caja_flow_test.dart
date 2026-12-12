import 'package:caserito/app.dart';
import 'package:caserito/features/caja/domain/caja.dart';
import 'package:caserito/features/caja/presentation/caja_controller.dart';
import 'package:caserito/features/caja/presentation/caja_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

late ProviderContainer _c;

Future<void> _openCash(WidgetTester t, Size size, {double text = 1}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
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
  // La tarjeta "En caja" de Inicio lleva a la caja.
  final tile = find.text('En caja');
  // Al centro de la pantalla: que no quede bajo la barra de abajo.
  await Scrollable.ensureVisible(t.element(tile), alignment: 0.4);
  await t.pumpAndSettle();
  await t.tap(tile);
  await t.pumpAndSettle();
  expect(find.text('Caja de hoy'), findsOneWidget);
}

Future<void> _tapVisible(WidgetTester t, Finder f) async {
  // La lista se arma a medida que se desliza: con letra grande, lo de
  // abajo todavía no existe hasta bajar.
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      f,
      150,
      scrollable: find
          .descendant(
            of: find.byType(CajaPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
  }
  await Scrollable.ensureVisible(t.element(f.first), alignment: 0.4);
  await t.pumpAndSettle();
  await t.tap(f.first);
  await t.pumpAndSettle();
}

void main() {
  for (final (name, size, text) in [
    ('móvil', const Size(390, 844), 1.0),
    ('móvil con letra grande', const Size(390, 844), 1.35),
    ('escritorio', const Size(1440, 900), 1.0),
  ]) {
    testWidgets('sacar plata, contar y cerrar la caja ($name)', (t) async {
      await _openCash(t, size, text: text);
      expect(t.takeException(), isNull);
      final before = _c.read(cashPeriodProvider).expectedCents;

      // Saqué plata: S/ 10 para la luz.
      await _tapVisible(t, find.text('Saqué plata'));
      await t.enterText(find.byType(TextField).first, '10');
      await t.enterText(find.byType(TextField).last, 'Luz');
      await t.pumpAndSettle();
      await _tapVisible(t, find.text('Guardar'));
      expect(_c.read(cashPeriodProvider).expectedCents, before - 1000);
      expect(
        _c.read(cashProvider).moves.where((m) => m.note == 'Luz'),
        hasLength(1),
      );

      // Se va el aviso con "Deshacer" (tapa el pie de la pantalla).
      await t.pump(const Duration(seconds: 7));
      await t.pumpAndSettle();

      // Contar: escribir el total, con S/ 2 menos de lo esperado.
      final expected = _c.read(cashPeriodProvider).expectedCents;
      await _tapVisible(t, find.text('Contar y cerrar caja'));
      final counted = (expected - 200) / 100;
      await t.enterText(
        find.byType(TextField).first,
        counted.toStringAsFixed(2),
      );
      await t.pumpAndSettle();
      expect(find.text('Hay S/ 2.00 menos de lo esperado'), findsOneWidget);
      expect(t.takeException(), isNull);
      await _tapVisible(t, find.text('Cerrar caja'));

      final closes = _c.read(cashProvider).closes;
      expect(closes, hasLength(1));
      expect(closes.single.differenceCents, -200);
      expect(cashResultOf(closes.single.differenceCents, 50), CashResult.falta);
      expect(find.textContaining('Caja cerrada'), findsOneWidget);

      // Deshacer el cierre.
      await t.tap(find.text('Deshacer'));
      await t.pumpAndSettle();
      expect(_c.read(cashProvider).closes, isEmpty);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('contar por billetes y monedas', (t) async {
    await _openCash(t, const Size(390, 844));
    await _tapVisible(t, find.text('Contar y cerrar caja'));
    await _tapVisible(t, find.text('Billetes y monedas'));
    await _tapVisible(t, find.byTooltip('Uno más de S/\u00A020'));
    await _tapVisible(t, find.byTooltip('Uno más de S/\u00A020'));
    await _tapVisible(t, find.byTooltip('Uno más de 50 céntimos'));
    expect(find.text('Total contado: S/ 40.50'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
