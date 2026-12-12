import 'package:caserito/app.dart';
import 'package:caserito/features/acceso/domain/codigo_rescate.dart';
import 'package:caserito/features/acceso/domain/pin_verifier.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// PIN y código en memoria (el real usa hash; aquí solo importa el flujo).
class _MemoryVerifier extends PinVerifier {
  _MemoryVerifier({this.pin, this.rescue});

  String? pin;
  String? rescue;
  int created = 0;

  @override
  bool get isConfigured => pin != null;
  @override
  int get length => 4;
  @override
  bool get canChange => true;
  @override
  Future<bool> verify(String p) async => p == pin;
  @override
  Future<void> setPin(String p) async => pin = p;
  @override
  bool get hasRescue => rescue != null;
  @override
  Future<String> createRescueCode() async {
    created++;
    return rescue = 'HJKM-${created}ACD'.replaceAll('1', '3');
  }

  @override
  Future<bool> verifyRescue(String code) async =>
      rescue != null &&
      normalizeRescueCode(code) == normalizeRescueCode(rescue!);
}

Future<ProviderContainer> _start(
  WidgetTester t,
  _MemoryVerifier v, {
  double text = 1,
}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final c = ProviderContainer(
    overrides: [pinVerifierProvider.overrideWithValue(v)],
  );
  addTearDown(c.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(container: c, child: const CaseritoApp()),
  );
  await t.pumpAndSettle();
  return c;
}

Future<void> _typePin(WidgetTester t, String pin) async {
  for (final d in pin.split('')) {
    await t.tap(find.bySemanticsLabel(d).first);
    await t.pump(const Duration(milliseconds: 50));
  }
  await t.pump(const Duration(milliseconds: 300));
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pumpAndSettle();
  await t.tap(f.first);
  await t.pumpAndSettle();
}

void main() {
  for (final text in [1.0, 1.35]) {
    testWidgets('PIN olvidado: código, PIN nuevo y código nuevo ($text)', (
      t,
    ) async {
      final v = _MemoryVerifier(pin: '2580', rescue: 'KD7M-R4PX');
      final c = await _start(t, v, text: text);

      await _tap(t, find.text('¿Olvidaste tu PIN?'));
      expect(t.takeException(), isNull);

      // Un código equivocado avisa sin abrir.
      await t.enterText(find.byType(TextField), 'kd7m-r4pa');
      await _tap(t, find.text('Comprobar'));
      expect(find.textContaining('no es el correcto'), findsOneWidget);
      expect(c.read(sessionProvider).unlocked, isFalse);

      // El correcto, escrito en minúsculas y sin guion.
      await t.enterText(find.byType(TextField), 'kd7mr4px');
      await _tap(t, find.text('Comprobar'));
      expect(find.text('Crea tu nuevo PIN'), findsOneWidget);
      expect(c.read(sessionProvider).unlocked, isFalse);

      await _typePin(t, '3691');
      await _typePin(t, '3691');
      expect(v.pin, '3691');

      // El código usado se reemplaza por uno nuevo para anotar.
      expect(find.text('Anota tu código de rescate'), findsOneWidget);
      expect(v.rescue, isNot('KD7M-R4PX'));
      expect(t.takeException(), isNull);
      await _tap(t, find.text('Ya lo anoté en un papel'));
      await _tap(t, find.text('Listo'));
      expect(c.read(sessionProvider).unlocked, isTrue);
      expect(find.text('Así va tu bodega'), findsOneWidget);
    });
  }

  testWidgets('al crear el PIN por primera vez se muestra el código', (
    t,
  ) async {
    final v = _MemoryVerifier();
    final c = await _start(t, v);
    await _tap(t, find.byType(Checkbox));
    await _typePin(t, '3691');
    await _typePin(t, '3691');
    expect(find.text('Anota tu código de rescate'), findsOneWidget);
    expect(c.read(sessionProvider).unlocked, isFalse);
    // "Listo" no responde hasta confirmar que se anotó.
    await _tap(t, find.text('Listo'));
    expect(c.read(sessionProvider).unlocked, isFalse);
    await _tap(t, find.text('Ya lo anoté en un papel'));
    await _tap(t, find.text('Listo'));
    expect(c.read(sessionProvider).unlocked, isTrue);
    expect(v.hasRescue, isTrue);
  });

  testWidgets('sin código de rescate, explica qué se puede hacer', (t) async {
    final v = _MemoryVerifier(pin: '2580');
    await _start(t, v);
    await _tap(t, find.text('¿Olvidaste tu PIN?'));
    expect(
      find.text('Este equipo no tiene código de rescate.'),
      findsOneWidget,
    );
    expect(find.text('Comprobar'), findsNothing);
  });
}
