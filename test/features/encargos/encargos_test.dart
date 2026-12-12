import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/app.dart';
import 'package:caserito/core/router/app_router.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/encargos/domain/encargo.dart';
import 'package:caserito/features/encargos/presentation/encargos_controller.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';

final _now = DateTime(2026, 12, 2, 10);

Encargo _e(
  String id, {
  DateTime? due,
  EncargoStatus s = EncargoStatus.pendiente,
}) => Encargo(
  id: id,
  customerName: 'Ana',
  items: const [EncargoItem(name: 'Pan', quantity: 2, unitShort: 'unid.')],
  createdAt: _now,
  due: due,
  status: s,
);

void main() {
  group('Fechas', () {
    test('grupos: atrasados, hoy, mañana, más adelante, sin fecha', () {
      expect(
        dueGroupOf(_e('a', due: DateTime(2026, 12, 2, 8)), _now),
        DueGroup.atrasados,
      );
      expect(
        dueGroupOf(_e('b', due: DateTime(2026, 12, 2, 17)), _now),
        DueGroup.hoy,
      );
      expect(
        dueGroupOf(_e('c', due: DateTime(2026, 12, 3, 9)), _now),
        DueGroup.manana,
      );
      expect(
        dueGroupOf(_e('d', due: DateTime(2026, 12, 9)), _now),
        DueGroup.despues,
      );
      expect(dueGroupOf(_e('e'), _now), DueGroup.sinFecha);
    });

    test('etiquetas en palabras', () {
      expect(dueLabel(DateTime(2026, 12, 2, 17), _now), 'Hoy 5:00 p. m.');
      expect(dueLabel(DateTime(2026, 12, 3, 9), _now), 'Mañana 9:00 a. m.');
      expect(dueLabel(DateTime(2026, 12, 2, 12), _now), 'Hoy 12:00 p. m.');
    });

    test('solo un encargo abierto puede estar atrasado', () {
      final pasado = DateTime(2026, 12, 1);
      expect(_e('x', due: pasado).isLateAt(_now), isTrue);
      expect(
        _e('y', due: pasado, s: EncargoStatus.entregado).isLateAt(_now),
        isFalse,
      );
    });
  });

  test('validación', () {
    final malo = Encargo(
      id: 'm',
      customerName: ' ',
      phone: '12345',
      items: const [],
      createdAt: _now,
    );
    final errores = validateEncargo(malo);
    expect(errores, contains('Escribe quién lo encarga.'));
    expect(errores, contains('Agrega al menos un producto.'));
    expect(errores.any((e) => e.contains('9 números')), isTrue);
  });

  test('estados: listo, entregado, reabrir, cancelar y borrar', () {
    final c = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    addTearDown(c.dispose);
    final ctrl = c.read(encargosProvider.notifier);
    ctrl.upsert(_e('z'));
    ctrl.markReady('z');
    expect(ctrl.byId('z')!.status, EncargoStatus.listo);
    ctrl.markDelivered('z', saleId: 's1');
    expect(ctrl.byId('z')!.saleId, 's1');
    expect(ctrl.byId('z')!.closedAt, _now);
    ctrl.reopen('z');
    expect(ctrl.byId('z')!.status, EncargoStatus.listo);
    expect(ctrl.byId('z')!.saleId, isNull);
    ctrl.cancel('z');
    expect(ctrl.byId('z')!.status.isOpen, isFalse);
    ctrl.delete('z');
    expect(ctrl.byId('z'), isNull);
  });

  test('agrupa los abiertos y cuenta los de hoy', () {
    final c = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => _now)],
    );
    addTearDown(c.dispose);
    final ctrl = c.read(encargosProvider.notifier);
    for (final e in [...c.read(encargosProvider)]) {
      ctrl.delete(e.id);
    }
    ctrl.upsert(_e('1', due: DateTime(2026, 12, 2, 8)));
    ctrl.upsert(_e('2', due: DateTime(2026, 12, 2, 18)));
    ctrl.upsert(_e('3', due: DateTime(2026, 12, 3, 9)));
    ctrl.upsert(_e('4', s: EncargoStatus.entregado));
    final groups = c.read(openEncargosProvider);
    expect(groups.map((g) => g.$1), [
      DueGroup.atrasados,
      DueGroup.hoy,
      DueGroup.manana,
    ]);
    expect(c.read(encargosTodayProvider), 2);
  });

  test('mensaje de aviso', () {
    final msg = readyMessage(_e('w'));
    expect(msg, contains('Ana'));
    expect(msg, contains('listo'));
  });

  Future<ProviderContainer> openApp(WidgetTester t, Size size) async {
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
    return c;
  }

  for (final (name, size) in [
    ('móvil', const Size(390, 844)),
    ('tablet', const Size(820, 1100)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    testWidgets('encargos y detalle sin desbordes ($name)', (t) async {
      final c = await openApp(t, size);
      c.read(routerProvider).go('/encargos');
      await t.pumpAndSettle();
      expect(find.textContaining('Atrasados'), findsOneWidget);
      expect(t.takeException(), isNull);
      c.read(routerProvider).go('/encargos/e-demo-2');
      await t.pumpAndSettle();
      expect(find.text('Entregar y cobrar'), findsOneWidget);
      expect(t.takeException(), isNull);
      c.read(routerProvider).go('/encargos/nuevo');
      await t.pumpAndSettle();
      expect(find.text('¿Para quién?'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('entregar y cobrar descuenta stock; deshacer lo devuelve', (
    t,
  ) async {
    final c = await openApp(t, const Size(390, 900));
    double stock3L() => c
        .read(inventoryProvider)
        .firstWhere((x) => x.id == 't-gaseosa')
        .presentations
        .firstWhere((p) => p.id == 'f-gaseosa-3')
        .stock;
    final before = stock3L();
    c.read(routerProvider).go('/encargos/e-demo-2');
    await t.pumpAndSettle();
    await t.tap(find.text('Entregar y cobrar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Monto exacto · registrar'));
    await t.pumpAndSettle();
    expect(stock3L(), before - 2);
    expect(
      c.read(encargosProvider.notifier).byId('e-demo-2')!.status,
      EncargoStatus.entregado,
    );
    await t.tap(find.text('Deshacer'));
    await t.pumpAndSettle();
    expect(stock3L(), before);
    expect(
      c.read(encargosProvider.notifier).byId('e-demo-2')!.status,
      EncargoStatus.listo,
    );
  });

  testWidgets('anotar un encargo nuevo', (t) async {
    final c = await openApp(t, const Size(390, 900));
    c.read(routerProvider).go('/encargos/nuevo');
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Nombre *'), 'Lucía');
    final consent = find.byType(Checkbox);
    await t.ensureVisible(consent);
    await t.pumpAndSettle();
    await t.tap(consent);
    await t.enterText(
      find.widgetWithText(TextField, 'O escribe algo que no vendes'),
      'Torta de chocolate',
    );
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    final scroll = find
        .descendant(
          of: find.byType(ListView).last,
          matching: find.byType(Scrollable),
        )
        .first;
    await t.scrollUntilVisible(find.text('Mañana'), 200, scrollable: scroll);
    await t.tap(find.text('Mañana'));
    await t.pumpAndSettle();
    final save = find.text('Anotar encargo');
    await t.scrollUntilVisible(save, 200, scrollable: scroll);
    await t.tap(save);
    await t.pumpAndSettle();
    final lucia = c
        .read(encargosProvider)
        .firstWhere((e) => e.customerName == 'Lucía');
    expect(lucia.items.single.name, 'Torta de chocolate');
    expect(lucia.due!.day, DateTime.now().add(const Duration(days: 1)).day);
    expect(find.text('Encargo'), findsWidgets);
  });
}
