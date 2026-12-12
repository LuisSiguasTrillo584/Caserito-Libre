import 'package:caserito/app.dart';
import 'package:caserito/features/acceso/presentation/bloqueo_automatico.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pide el PIN solo si pasó el tiempo elegido', () {
    final left = DateTime(2026, 12, 11, 10);
    expect(
      shouldAutoLock(left, left.add(const Duration(seconds: 90)), 2),
      false,
    );
    expect(shouldAutoLock(left, left.add(const Duration(minutes: 2)), 2), true);
    expect(
      shouldAutoLock(left, left.add(const Duration(minutes: 20)), 15),
      true,
    );
  });

  test('solo acepta las opciones previstas', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(autoLockProvider), defaultAutoLockMinutes);
    c.read(autoLockProvider.notifier).set(5);
    expect(c.read(autoLockProvider), 5);
    c.read(autoLockProvider.notifier).set(0); // "nunca" no existe
    expect(c.read(autoLockProvider), 5);
  });

  testWidgets('al volver después de 2 minutos, pide el PIN otra vez', (
    t,
  ) async {
    var now = DateTime(2026, 12, 11, 10);
    final c = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    addTearDown(c.dispose);
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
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
    expect(c.read(sessionProvider).unlocked, isTrue);

    void leave() {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    }

    void back() {
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    // Una salida corta (contestar un mensaje) no bloquea.
    leave();
    now = now.add(const Duration(seconds: 40));
    back();
    await t.pumpAndSettle();
    expect(c.read(sessionProvider).unlocked, isTrue);

    // Más de 2 minutos fuera: pide el PIN.
    leave();
    now = now.add(const Duration(minutes: 3));
    back();
    await t.pumpAndSettle();
    expect(c.read(sessionProvider).unlocked, isFalse);
    expect(find.text('Ingresa tu PIN'), findsOneWidget);
  });
}
