import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/app.dart';
import 'package:caserito/features/fiados/presentation/fiados_controller.dart';

late ProviderContainer _c;

Future<void> _openApp(WidgetTester t, Size size) async {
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
}

Future<void> _go(WidgetTester t, String label) async {
  await t.ensureVisible(find.bySemanticsLabel(label).first);
  await t.pumpAndSettle();
  await t.tap(find.bySemanticsLabel(label).first);
  await t.pumpAndSettle();
}

void main() {
  for (final (name, size) in [
    ('móvil', const Size(390, 844)),
    ('tablet', const Size(820, 1100)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    testWidgets('fiados y cuenta del cliente sin desbordes ($name)', (t) async {
      await _openApp(t, size);
      if (name == 'móvil') {
        await _go(t, 'Más');
      }
      await _go(t, 'Fiados');
      expect(find.text('Por cobrar'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.tap(find.text('Don Julio (ficticio)').first);
      await t.pumpAndSettle();
      expect(find.text('Cuenta del cliente'), findsOneWidget);
      expect(find.text('Historial'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('abono deja al cliente al día', (t) async {
    await _openApp(t, const Size(390, 900));
    await _go(t, 'Más');
    await _go(t, 'Fiados');
    await t.enterText(find.byType(TextField).first, 'luis');
    await t.pumpAndSettle();
    await t.tap(find.text('Luis (ficticio)').first);
    await t.pumpAndSettle();
    final abono = find.text('Registrar abono');
    await t.scrollUntilVisible(
      abono,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await t.tap(abono);
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel(RegExp(r'^Paga todo')));
    await t.pumpAndSettle();
    await t.tap(find.textContaining('Registrar abono ·'));
    await t.pumpAndSettle();
    expect(_c.read(fiadosProvider.notifier).accountOf('c-luis')!.owes, isFalse);
    expect(find.textContaining('quedó al día'), findsOneWidget);
  });

  testWidgets('fiar desde la venta', (t) async {
    await _openApp(t, const Size(390, 900));
    await _go(t, 'Vender');
    await t.tap(find.bySemanticsLabel(RegExp(r'^Pan francés')).first);
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Cobrar').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Fiar a un cliente'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Buscar cliente'), 'rosa');
    await t.pumpAndSettle();
    await t.tap(find.text('Rosa (ficticio)'));
    await t.pumpAndSettle();
    final rosa = _c.read(fiadosProvider.notifier).accountOf('c-rosa')!;
    expect(rosa.movements.last.amountCents, 30);
    expect(find.textContaining('Fiado a Rosa'), findsOneWidget);
  });

  testWidgets('crear cliente nuevo al fiar', (t) async {
    await _openApp(t, const Size(390, 900));
    await _go(t, 'Vender');
    await t.tap(find.bySemanticsLabel(RegExp(r'^Pan francés')).first);
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Cobrar').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Fiar a un cliente'));
    await t.pumpAndSettle();
    await t.enterText(
      find.widgetWithText(TextField, 'Buscar cliente'),
      'Marta',
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Nuevo cliente: "Marta"'));
    await t.pumpAndSettle();
    // Sin la casilla de permiso no se guarda.
    await t.tap(find.text('Guardar cliente'));
    await t.pumpAndSettle();
    expect(find.textContaining('casilla de permiso'), findsOneWidget);
    await t.tap(find.byType(Checkbox));
    await t.pumpAndSettle();
    await t.tap(find.text('Guardar cliente'));
    await t.pumpAndSettle();
    final marta = _c
        .read(accountsProvider)
        .firstWhere((a) => a.customer.name == 'Marta');
    expect(marta.balanceCents, 30);
  });
}
