import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/features/acceso/domain/pin_verifier.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';

class _FakeVerifier extends PinVerifier {
  @override
  bool get isConfigured => true;
  @override
  int get length => 4;
  @override
  Future<bool> verify(String pin) async => pin == '2580';
  @override
  bool get hasRescue => true;
  @override
  Future<bool> verifyRescue(String code) async => code == 'KD7M-R4PX';
}

void main() {
  late DateTime now;
  late ProviderContainer c;

  setUp(() {
    now = DateTime(2026, 12, 1, 9);
    c = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => now),
        pinVerifierProvider.overrideWithValue(_FakeVerifier()),
      ],
    );
  });
  tearDown(() => c.dispose());

  SessionController ctrl() => c.read(sessionProvider.notifier);

  test('empieza bloqueada y abre con el PIN correcto', () async {
    expect(c.read(sessionProvider).unlocked, isFalse);
    expect(await ctrl().tryUnlock('2580'), UnlockResult.ok);
    expect(c.read(sessionProvider).unlocked, isTrue);
  });

  test(
    '5 intentos fallidos bloquean 30 s y luego se puede reintentar',
    () async {
      for (var i = 0; i < 4; i++) {
        expect(await ctrl().tryUnlock('0000'), UnlockResult.wrongPin);
      }
      expect(await ctrl().tryUnlock('0000'), UnlockResult.lockedOut);
      // Bloqueado: ni el PIN correcto entra.
      expect(await ctrl().tryUnlock('2580'), UnlockResult.lockedOut);
      expect(ctrl().remainingLockout(), const Duration(seconds: 30));

      now = now.add(const Duration(seconds: 31));
      expect(ctrl().remainingLockout(), Duration.zero);
      expect(await ctrl().tryUnlock('2580'), UnlockResult.ok);
      expect(c.read(sessionProvider).failedAttempts, 0);
    },
  );

  test('el segundo bloqueo dura el doble', () async {
    for (var i = 0; i < 5; i++) {
      await ctrl().tryUnlock('0000');
    }
    now = now.add(const Duration(seconds: 31));
    for (var i = 0; i < 5; i++) {
      await ctrl().tryUnlock('0000');
    }
    expect(ctrl().remainingLockout(), const Duration(seconds: 60));
  });

  test('bloquear vuelve a pedir el PIN', () async {
    await ctrl().tryUnlock('2580');
    ctrl().lock();
    expect(c.read(sessionProvider).unlocked, isFalse);
  });

  test(
    'el código de rescate no abre la sesión y comparte el bloqueo',
    () async {
      for (var i = 0; i < 4; i++) {
        expect(await ctrl().tryRescue('XXXX-XXXX'), UnlockResult.wrongPin);
      }
      expect(await ctrl().tryRescue('XXXX-XXXX'), UnlockResult.lockedOut);
      // Bloqueado: ni el código correcto pasa.
      expect(await ctrl().tryRescue('KD7M-R4PX'), UnlockResult.lockedOut);
      now = now.add(const Duration(seconds: 31));
      expect(await ctrl().tryRescue('KD7M-R4PX'), UnlockResult.ok);
      expect(c.read(sessionProvider).unlocked, isFalse);
      expect(c.read(sessionProvider).failedAttempts, 0);
    },
  );
}
