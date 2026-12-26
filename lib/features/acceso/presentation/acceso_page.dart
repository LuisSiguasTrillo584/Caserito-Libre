import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/fechas.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/neu/neu_surface.dart';
import '../../../core/widgets/neu/caserito_background.dart';
import '../../../core/widgets/illustrations/tiendita.dart';
import '../../../core/widgets/pin_pad.dart';
import '../../../core/widgets/caserito_logo.dart';
import '../../legal/hoja_legal.dart';
import '../data/demo_pin_verifier.dart';
import '../data/pin_seguro.dart';
import '../domain/pin_verifier.dart';
import 'codigo_rescate_widgets.dart';
import 'session_controller.dart';

/// Acceso con PIN. Pantalla limpia: marca, saludo y teclado.
/// En escritorio, el teclado va dentro de una tarjeta en relieve y también
/// acepta los números del teclado físico.
class AccesoPage extends ConsumerStatefulWidget {
  const AccesoPage({super.key});

  @override
  ConsumerState<AccesoPage> createState() => _AccesoPageState();
}

class _AccesoPageState extends ConsumerState<AccesoPage>
    with SingleTickerProviderStateMixin {
  /// Al empezar o tras horas sin usar la app: la tiendita se abre al centro,
  /// sube despacio y recién aparece el teclado. Nulo: todo en su sitio.
  AnimationController? _intro;
  bool _opening = false;
  bool _introReady = false;
  final _storeKey = GlobalKey();

  /// Del lugar de la tiendita al centro de la pantalla.
  Offset _toCenter = Offset.zero;
  Timer? _ticker;
  Duration _remaining = Duration.zero;

  /// Primer uso: el PIN escrito la primera vez (falta repetirlo).
  String? _firstPin;
  String? _setupMessage;

  /// Primer uso: aceptó los términos y el aviso de privacidad.
  bool _accepted = false;

  /// Primer uso: el código de rescate recién creado, para anotarlo.
  String? _newRescue;

  Widget _setupPad(BuildContext context, PinVerifier verifier) {
    final theme = Theme.of(context);
    final repeating = _firstPin != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          repeating
              ? 'Escríbelo otra vez para confirmar.'
              : 'Te damos la bienvenida a Caserito. Crea un PIN de 4 números para '
                    'proteger tu caja. No lo compartas con nadie.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: CaseritoSpacing.md),
        if (!repeating) ...[
          LegalAcceptance(
            value: _accepted,
            onChanged: (v) => setState(() => _accepted = v),
          ),
        ],
        SizedBox(
          height: 44,
          child: Center(
            child: Text(
              _setupMessage ?? '',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        // Sin aceptar, el teclado se ve pero no responde.
        IgnorePointer(
          ignoring: !_accepted,
          child: AnimatedOpacity(
            opacity: _accepted ? 1 : 0.4,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : CaseritoMotion.base,
            child: PinPad(
              enabled: _accepted,
              key: ValueKey(repeating ? 'repetir' : 'crear'),
              title: repeating ? 'Repite tu PIN' : 'Crea tu PIN',
              errorText: ' ',
              onCompleted: (pin) async {
                if (!repeating) {
                  if (isWeakPin(pin)) {
                    setState(
                      () => _setupMessage =
                          'Ese PIN es muy fácil de adivinar. Elige otro.',
                    );
                    return false;
                  }
                  setState(() {
                    _firstPin = pin;
                    _setupMessage = null;
                  });
                  return true;
                }
                if (pin != _firstPin) {
                  setState(() {
                    _firstPin = null;
                    _setupMessage = 'No coinciden. Créalo de nuevo.';
                  });
                  return false;
                }
                await verifier.setPin(pin);
                // Antes de entrar, el código de rescate para anotarlo.
                final code = await verifier.createRescueCode();
                if (!mounted) return true;
                setState(() => _newRescue = code);
                return true;
              },
            ),
          ),
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _opening = shouldShowIntro(
      ref.read(lastUseProvider),
      ref.read(clockProvider)(),
    );
    _refreshLock();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_introReady) return;
    _introReady = true;
    // En pantallas anchas la tiendita ya está grande y al centro de su panel;
    // con "quitar animaciones", todo aparece en su sitio.
    if (!_opening ||
        screenSizeOf(context) != ScreenSize.mobile ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final intro = _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3100),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final store = _storeKey.currentContext?.findRenderObject();
      if (!mounted || store is! RenderBox) return;
      final screen = MediaQuery.sizeOf(context).center(Offset.zero);
      setState(
        () => _toCenter =
            screen - store.localToGlobal(store.size.center(Offset.zero)),
      );
      intro.forward();
    });
  }

  /// Quien tiene prisa toca la pantalla y pasa directo al teclado.
  void _skipIntro() {
    final intro = _intro;
    if (intro == null || !intro.isAnimating || intro.value > 0.85) return;
    intro.animateTo(
      1,
      duration: const Duration(milliseconds: 350),
      curve: CaseritoMotion.out,
    );
  }

  /// La tiendita: aparece al centro y un poco más grande, y sube.
  Widget _store() {
    final store = Tiendita(
      height: 132,
      motion: _opening ? TienditaMotion.opening : TienditaMotion.none,
    );
    final intro = _intro;
    if (intro == null) return store;
    final fade = CurvedAnimation(
      parent: intro,
      curve: const Interval(0, 0.1, curve: Curves.easeOut),
    );
    final climb = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.47, 0.86, curve: Curves.easeInOutCubic),
    );
    return AnimatedBuilder(
      key: _storeKey,
      animation: intro,
      child: store,
      builder: (context, child) => Opacity(
        opacity: fade.value,
        child: Transform.translate(
          offset: _toCenter * (1 - climb.value),
          child: Transform.scale(
            scale: 1 + 0.35 * (1 - climb.value),
            child: child,
          ),
        ),
      ),
    );
  }

  /// El saludo y el teclado: aparecen poco a poco cuando la tiendita ya
  /// casi llegó. Se pueden tocar apenas se ven.
  Widget _reveal(Widget child) {
    final intro = _intro;
    if (intro == null) return child;
    final show = CurvedAnimation(
      parent: intro,
      curve: const Interval(0.72, 1, curve: Curves.easeInOut),
    );
    return AnimatedBuilder(
      animation: show,
      child: child,
      builder: (context, child) => IgnorePointer(
        ignoring: show.value < 0.1,
        child: Opacity(
          opacity: show.value,
          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - show.value)),
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _intro?.dispose();
    _ticker?.cancel();
    super.dispose();
  }

  /// Actualiza la cuenta regresiva del bloqueo por intentos.
  void _refreshLock() {
    final left = ref.read(sessionProvider.notifier).remainingLockout();
    setState(() => _remaining = left);
    _ticker?.cancel();
    if (left > Duration.zero) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        final l = ref.read(sessionProvider.notifier).remainingLockout();
        setState(() => _remaining = l);
        if (l == Duration.zero) _ticker?.cancel();
      });
    }
  }

  Future<bool> _submit(String pin) async {
    final result = await ref.read(sessionProvider.notifier).tryUnlock(pin);
    if (!mounted) return result == UnlockResult.ok;
    if (result != UnlockResult.ok) _refreshLock();
    return result == UnlockResult.ok;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final verifier = ref.watch(pinVerifierProvider);
    final attempts = ref.watch(sessionProvider).failedAttempts;
    final locked = _remaining > Duration.zero;
    final isDesktop = screenSizeOf(context) != ScreenSize.mobile;
    final now = DateTime.now();

    final greeting = Text(
      '${saludo(now)} · ${fechaLarga(now)}',
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );

    final Widget pad;
    final rescue = _newRescue;
    if (rescue != null) {
      pad = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: RescueCodeView(
          code: rescue,
          onDone: () => ref.read(sessionProvider.notifier).unlockAfterSetup(),
        ),
      );
    } else if (!verifier.isConfigured && verifier.canChange) {
      pad = _setupPad(context, verifier);
    } else if (!verifier.isConfigured) {
      pad = Padding(
        padding: const EdgeInsets.all(CaseritoSpacing.lg),
        child: Text(
          'Aún no hay un PIN configurado en este equipo.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
      );
    } else {
      pad = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: CaseritoMotion.base,
            child: locked
                ? _LockBanner(remaining: _remaining)
                : const SizedBox(width: double.infinity),
          ),
          IgnorePointer(
            ignoring: locked,
            child: AnimatedOpacity(
              opacity: locked ? 0.4 : 1,
              duration: CaseritoMotion.base,
              child: PinPad(
                length: verifier.length,
                onCompleted: _submit,
                errorText: attempts % SessionController.maxAttempts != 0
                    ? 'PIN incorrecto. Te quedan '
                          '${SessionController.maxAttempts - attempts % SessionController.maxAttempts} '
                          'intentos.'
                    : 'PIN incorrecto.',
              ),
            ),
          ),
          if (verifier.canChange)
            TextButton(
              onPressed: () => context.push('/rescate'),
              child: const Text('¿Olvidaste tu PIN?'),
            ),
          if (kDebugMode && verifier is DemoPinVerifier) ...[
            const SizedBox(height: CaseritoSpacing.sm),
            Text(
              'Modo desarrollo · PIN ficticio: ${DemoPinVerifier.demoPin}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: context.statusColors.expiring.foreground,
              ),
            ),
          ],
        ],
      );
    }

    final body = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _store(),
        _reveal(
          Column(
            children: [
              const SizedBox(height: CaseritoSpacing.md),
              greeting,
              const SizedBox(height: CaseritoSpacing.xl),
              pad,
            ],
          ),
        ),
      ],
    );

    return Listener(
      onPointerDown: (_) => _skipIntro(),
      child: CaseritoBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(CaseritoSpacing.lg),
                child: MediaQuery.sizeOf(context).width >= 900
                    ? _DesktopAccess(
                        pad: pad,
                        motion: _opening
                            ? TienditaMotion.opening
                            : TienditaMotion.none,
                      )
                    : isDesktop
                    ? NeuSurface(
                        level: 3,
                        radius: 32,
                        padding: const EdgeInsets.all(CaseritoSpacing.xxl),
                        child: SizedBox(width: 360, child: body),
                      )
                    : body,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Escritorio: tarjeta en relieve con dos paneles. A la izquierda, la
/// "pantalla" azul marino con la marca; a la derecha, el teclado.
class _DesktopAccess extends StatelessWidget {
  const _DesktopAccess({required this.pad, required this.motion});

  final TienditaMotion motion;
  final Widget pad;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brand;
    final now = DateTime.now();
    return NeuSurface(
      level: 3,
      radius: 36,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: SizedBox(
        width: 860,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: CustomPaint(
                    painter: InsetShadowPainter(
                      color: brand.heroBackground,
                      highlight: Colors.white.withValues(alpha: 0.06),
                      shade: Colors.black.withValues(alpha: 0.5),
                      radius: 26,
                      intensity: 1.4,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(CaseritoSpacing.xxl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CaseritoLogo(size: 56),
                          Expanded(
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: CaseritoSpacing.lg,
                                ),
                                child: Tiendita(
                                  height: 210,
                                  motion: motion,
                                  ground: brand.onHeroMuted,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            'Caserito',
                            style: theme.textTheme.displayMedium?.copyWith(
                              color: brand.onHero,
                            ),
                          ),
                          const SizedBox(height: CaseritoSpacing.xs),
                          Text(
                            'Inventario, compras, ventas y finanzas de tu '
                            'bodega, en un solo lugar.',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: brand.onHeroMuted,
                            ),
                          ),
                          const SizedBox(height: CaseritoSpacing.xl),
                          Text(
                            '${saludo(now)} · ${fechaLarga(now)}',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: brand.heroAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CaseritoSpacing.xl,
                    vertical: CaseritoSpacing.xl,
                  ),
                  child: Center(child: pad),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LockBanner extends StatelessWidget {
  const _LockBanner({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final tone = context.statusColors.out;
    final s = remaining.inSeconds;
    final text = s >= 60
        ? '${s ~/ 60} min ${(s % 60).toString().padLeft(2, '0')} s'
        : '$s s';
    return Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.md),
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.background,
            borderRadius: CaseritoRadii.button,
          ),
          child: Padding(
            padding: const EdgeInsets.all(CaseritoSpacing.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_clock_rounded, color: tone.foreground),
                const SizedBox(width: CaseritoSpacing.xs),
                Flexible(
                  child: Text(
                    'Demasiados intentos. Espera $text.',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: tone.foreground),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
