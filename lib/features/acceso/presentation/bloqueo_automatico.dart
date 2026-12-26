import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/datos_cargados.dart';
import 'session_controller.dart';

/// Minutos que el dueño o la dueña puede elegir. Sin "nunca": dejar la caja
/// abierta para siempre no es una opción segura.
const autoLockOptions = [1, 2, 5, 15];

/// Valor sugerido.
const defaultAutoLockMinutes = 2;

/// Si pasó suficiente tiempo fuera de la app como para pedir el PIN.
bool shouldAutoLock(DateTime leftAt, DateTime now, int minutes) =>
    now.difference(leftAt) >= Duration(minutes: minutes);

/// Cuántos minutos fuera de la app antes de pedir el PIN otra vez.
class AutoLockController extends Notifier<int> {
  @override
  int build() =>
      ref.read(realLoadedDataProvider)?.autoLockMinutes ??
      defaultAutoLockMinutes;

  void set(int minutes) {
    if (autoLockOptions.contains(minutes)) state = minutes;
  }
}

final autoLockProvider = NotifierProvider<AutoLockController, int>(
  AutoLockController.new,
);

/// Vigila cuándo la app sale de la pantalla (otra app, botón de inicio,
/// pantalla apagada) y, si vuelve después del tiempo elegido, la bloquea:
/// así nadie ve las cuentas en un celular que se quedó abierto.
class AutoLockGuard extends ConsumerStatefulWidget {
  const AutoLockGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AutoLockGuard> createState() => _AutoLockGuardState();
}

class _AutoLockGuardState extends ConsumerState<AutoLockGuard>
    with WidgetsBindingObserver {
  DateTime? _leftAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = ref.read(clockProvider)();
    switch (state) {
      case AppLifecycleState.hidden || AppLifecycleState.paused:
        if (_leftAt != null) return;
        _leftAt = now;
        if (ref.read(sessionProvider).unlocked) {
          ref.read(lastUseProvider.notifier).mark();
        }
      case AppLifecycleState.resumed:
        final left = _leftAt;
        _leftAt = null;
        if (left == null) return;
        final session = ref.read(sessionProvider);
        if (session.unlocked &&
            shouldAutoLock(left, now, ref.read(autoLockProvider))) {
          ref.read(sessionProvider.notifier).lock(away: true);
        }
      case AppLifecycleState.inactive || AppLifecycleState.detached:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
