import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/demo_pin_verifier.dart';
import '../domain/pin_verifier.dart';
import '../../../data/datos_cargados.dart';
import '../../../data/tiendas.dart';

/// Reloj inyectable (para probar el bloqueo por intentos sin esperar).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final pinVerifierProvider = Provider<PinVerifier>(
  (ref) => kDebugMode ? const DemoPinVerifier() : const PinNoConfigurado(),
);

@immutable
class SessionState {
  const SessionState({
    this.unlocked = false,
    this.failedAttempts = 0,
    this.lockedUntil,
  });

  final bool unlocked;

  /// Intentos fallidos seguidos desde el último acceso correcto.
  final int failedAttempts;

  /// Si no es nulo, no se aceptan intentos hasta esa hora.
  final DateTime? lockedUntil;

  SessionState copyWith({
    bool? unlocked,
    int? failedAttempts,
    DateTime? lockedUntil,
    bool clearLock = false,
  }) => SessionState(
    unlocked: unlocked ?? this.unlocked,
    failedAttempts: failedAttempts ?? this.failedAttempts,
    lockedUntil: clearLock ? null : (lockedUntil ?? this.lockedUntil),
  );
}

/// Última vez que se usó la app. Se guarda: Android puede cerrar la app en
/// segundo plano y eso no cuenta como "mucho tiempo sin usarla".
class LastUseController extends Notifier<DateTime?> {
  @override
  DateTime? build() => ref.read(realLoadedDataProvider)?.lastUse;

  void mark() => state = ref.read(clockProvider)();
}

final lastUseProvider = NotifierProvider<LastUseController, DateTime?>(
  LastUseController.new,
);

/// Tiempo sin usar la app para volver a ver la entrada de la tiendita.
const introAfter = Duration(hours: 3);

/// Si toca mostrar la entrada (con el reloj atrasado, también).
bool shouldShowIntro(DateTime? lastUse, DateTime now) {
  if (lastUse == null) return true;
  final away = now.difference(lastUse);
  return away.isNegative || away >= introAfter;
}

/// Resultado de un intento de acceso.
enum UnlockResult { ok, wrongPin, lockedOut }

/// Sesión de la app: bloqueada hasta ingresar el PIN.
///
/// Protección contra adivinar el PIN: cada 5 intentos fallidos seguidos se
/// bloquea el teclado, 30 s la primera vez y el doble cada vez siguiente
/// (máximo 15 min).
class SessionController extends Notifier<SessionState> {
  static const maxAttempts = 5;
  static const baseLockout = Duration(seconds: 30);
  static const maxLockout = Duration(minutes: 15);

  // Solo para capturas en desarrollo: --dart-define=CASERITO_DEMO_DESBLOQUEADO=true
  // En lanzamiento kDebugMode es falso y esto no tiene efecto.
  static const _demoDesbloqueado = bool.fromEnvironment(
    'CASERITO_DEMO_DESBLOQUEADO',
  );

  @override
  SessionState build() {
    // El bloqueo por intentos fallidos sobrevive a cerrar la app.
    // Los intentos fallidos se guardan en la tienda real.
    final loaded = ref.read(realLoadedDataProvider);
    return SessionState(
      unlocked:
          (kDebugMode && _demoDesbloqueado) || ref.read(startUnlockedProvider),
      failedAttempts: loaded?.failedAttempts ?? 0,
      lockedUntil: loaded?.lockedUntil,
    );
  }

  /// Abre la sesión sin pedir PIN (justo después de crearlo).
  void unlockAfterSetup() {
    ref.read(lastUseProvider.notifier).mark();
    state = const SessionState(unlocked: true);
  }

  DateTime _now() => ref.read(clockProvider)();

  /// Tiempo que falta para poder intentar de nuevo (cero si no hay bloqueo).
  Duration remainingLockout() {
    final until = state.lockedUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<UnlockResult> tryUnlock(String pin) async {
    if (remainingLockout() > Duration.zero) return UnlockResult.lockedOut;

    final ok = await ref.read(pinVerifierProvider).verify(pin);
    if (ok) {
      ref.read(lastUseProvider.notifier).mark();
      state = const SessionState(unlocked: true);
      return UnlockResult.ok;
    }
    return _failed();
  }

  /// Comprueba el código de rescate (PIN olvidado). Comparte el bloqueo
  /// por intentos con el PIN. Si es correcto NO abre la sesión: primero
  /// hay que crear un PIN nuevo.
  Future<UnlockResult> tryRescue(String code) async {
    if (remainingLockout() > Duration.zero) return UnlockResult.lockedOut;
    final ok = await ref.read(pinVerifierProvider).verifyRescue(code);
    if (ok) {
      state = const SessionState();
      return UnlockResult.ok;
    }
    return _failed();
  }

  UnlockResult _failed() {
    final attempts = state.failedAttempts + 1;
    if (attempts % maxAttempts == 0) {
      final rounds = attempts ~/ maxAttempts; // 1, 2, 3...
      var lock = baseLockout * (1 << (rounds - 1));
      if (lock > maxLockout) lock = maxLockout;
      state = state.copyWith(
        failedAttempts: attempts,
        lockedUntil: _now().add(lock),
      );
      return UnlockResult.lockedOut;
    }
    state = state.copyWith(failedAttempts: attempts, clearLock: true);
    return UnlockResult.wrongPin;
  }

  /// Bloquea la app: con el botón "Bloquear" o, si [away], al volver
  /// después de un rato en otra app.
  void lock({bool away = false}) {
    if (!away) ref.read(lastUseProvider.notifier).mark();
    state = state.copyWith(unlocked: false);
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);
