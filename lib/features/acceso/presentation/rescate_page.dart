import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/pin_seguro.dart';
import '../domain/codigo_rescate.dart';
import 'codigo_rescate_widgets.dart';
import 'session_controller.dart';

enum _Step { codigo, nuevo, repetir, anotar }

/// PIN olvidado: con el código de rescate se crea un PIN nuevo (y un
/// código nuevo, porque el anterior ya se usó). Sin internet y sin
/// depender de nadie.
class RescatePage extends ConsumerStatefulWidget {
  const RescatePage({super.key});

  @override
  ConsumerState<RescatePage> createState() => _RescatePageState();
}

class _RescatePageState extends ConsumerState<RescatePage> {
  final _code = TextEditingController();
  _Step _step = _Step.codigo;
  String? _message;
  String? _firstPin;
  String? _newCode;
  bool _checking = false;
  Timer? _ticker;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _refreshLock();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _refreshLock() {
    final notifier = ref.read(sessionProvider.notifier);
    setState(() => _remaining = notifier.remainingLockout());
    _ticker?.cancel();
    if (_remaining > Duration.zero) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        final l = notifier.remainingLockout();
        if (!mounted) return;
        setState(() => _remaining = l);
        if (l == Duration.zero) _ticker?.cancel();
      });
    }
  }

  Future<void> _check() async {
    if (!isRescueCodeShape(_code.text)) {
      setState(
        () => _message =
            'El código tiene 8 letras y números, como KD7M-R4PX. '
            'Revísalo en tu papel.',
      );
      return;
    }
    setState(() => _checking = true);
    final result = await ref
        .read(sessionProvider.notifier)
        .tryRescue(_code.text);
    if (!mounted) return;
    setState(() => _checking = false);
    switch (result) {
      case UnlockResult.ok:
        HapticFeedback.mediumImpact();
        setState(() {
          _step = _Step.nuevo;
          _message = null;
        });
      case UnlockResult.wrongPin:
        final attempts = ref.read(sessionProvider).failedAttempts;
        final left =
            SessionController.maxAttempts -
            attempts % SessionController.maxAttempts;
        setState(
          () => _message =
              'Ese código no es el correcto. Te quedan $left intentos.',
        );
      case UnlockResult.lockedOut:
        setState(() => _message = null);
        _refreshLock();
    }
  }

  Future<bool> _onPin(String pin) async {
    if (_step == _Step.nuevo) {
      if (isWeakPin(pin)) {
        setState(() => _message = 'Ese PIN es muy fácil. Elige otro.');
        return false;
      }
      setState(() {
        _firstPin = pin;
        _step = _Step.repetir;
        _message = null;
      });
      return true;
    }
    if (pin != _firstPin) {
      setState(() {
        _firstPin = null;
        _step = _Step.nuevo;
        _message = 'No coinciden. Escribe el nuevo PIN otra vez.';
      });
      return false;
    }
    final verifier = ref.read(pinVerifierProvider);
    await verifier.setPin(pin);
    // El código usado ya no sirve: se crea uno nuevo para anotar.
    final code = await verifier.createRescueCode();
    if (!mounted) return true;
    setState(() {
      _newCode = code;
      _step = _Step.anotar;
      _message = null;
    });
    return true;
  }

  Widget _codeStep(BuildContext context) {
    final theme = Theme.of(context);
    final verifier = ref.watch(pinVerifierProvider);
    final locked = _remaining > Duration.zero;
    if (!verifier.hasRescue) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Este equipo no tiene código de rescate.',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          Text(
            'Sin el PIN ni el código no se puede abrir Caserito. Si tienes '
            'un respaldo, puedes reinstalar la app, crear un PIN nuevo y '
            'recuperar tus datos desde Más, en Respaldos.',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Escribe el código de rescate que anotaste en papel cuando '
          'creaste tu PIN.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: CaseritoSpacing.md),
        TextField(
          controller: _code,
          enabled: !locked,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            // Siempre en mayúsculas, como está en el papel.
            TextInputFormatter.withFunction(
              (old, value) => value.copyWith(text: value.text.toUpperCase()),
            ),
          ],
          maxLength: 9,
          style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 3),
          decoration: const InputDecoration(
            labelText: 'Código de rescate',
            hintText: 'KD7M-R4PX',
            counterText: '',
          ),
          onChanged: (_) {
            if (_message != null) setState(() => _message = null);
          },
          onSubmitted: (_) => _check(),
        ),
        if (locked)
          Padding(
            padding: const EdgeInsets.only(top: CaseritoSpacing.sm),
            child: Text(
              'Demasiados intentos. Espera ${_remaining.inSeconds} s.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: context.statusColors.out.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        const SizedBox(height: CaseritoSpacing.md),
        PrimaryButton(
          label: 'Comprobar',
          icon: Icons.key_rounded,
          expand: true,
          loading: _checking,
          onPressed: locked ? null : _check,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final verifier = ref.watch(pinVerifierProvider);
    final Widget content = switch (_step) {
      _Step.codigo => _codeStep(context),
      _Step.nuevo || _Step.repetir => PinPad(
        key: ValueKey(_step),
        autofocus: true,
        length: verifier.length,
        title: _step == _Step.nuevo ? 'Crea tu nuevo PIN' : 'Repite el PIN',
        errorText: ' ',
        onCompleted: _onPin,
      ),
      _Step.anotar => RescueCodeView(
        code: _newCode!,
        onDone: () => ref.read(sessionProvider.notifier).unlockAfterSetup(),
      ),
    };

    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          leading: _step == _Step.codigo
              ? IconButton(
                  tooltip: 'Volver',
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/acceso'),
                  icon: const Icon(Icons.arrow_back_rounded),
                )
              : null,
          title: const Text('¿Olvidaste tu PIN?'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: const EdgeInsets.all(CaseritoSpacing.lg),
                children: [
                  content,
                  if (_message != null)
                    Padding(
                      padding: const EdgeInsets.only(top: CaseritoSpacing.sm),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _message!,
                          textAlign: _step == _Step.codigo
                              ? TextAlign.start
                              : TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
