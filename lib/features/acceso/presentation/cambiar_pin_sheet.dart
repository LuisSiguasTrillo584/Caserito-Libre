import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/pin_seguro.dart';
import 'session_controller.dart';

/// Cambiar el PIN: pide el actual, luego el nuevo dos veces.
/// Tres errores con el PIN actual cierran la hoja y bloquean la app.
Future<void> showChangePinSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      builder: (_) => const _ChangePinSheet(),
    );

enum _Step { actual, nuevo, repetir }

class _ChangePinSheet extends ConsumerStatefulWidget {
  const _ChangePinSheet();

  @override
  ConsumerState<_ChangePinSheet> createState() => _ChangePinSheetState();
}

class _ChangePinSheetState extends ConsumerState<_ChangePinSheet> {
  _Step _step = _Step.actual;
  String? _new;
  String? _message;
  int _wrong = 0;

  Future<bool> _onPin(String pin) async {
    final verifier = ref.read(pinVerifierProvider);
    switch (_step) {
      case _Step.actual:
        if (await verifier.verify(pin)) {
          setState(() {
            _step = _Step.nuevo;
            _message = null;
          });
          return true;
        }
        _wrong++;
        if (_wrong >= 3 && mounted) {
          Navigator.of(context).pop();
          ref.read(sessionProvider.notifier).lock();
        }
        return false;
      case _Step.nuevo:
        if (isWeakPin(pin)) {
          setState(() => _message = 'Ese PIN es muy fácil. Elige otro.');
          return false;
        }
        setState(() {
          _new = pin;
          _step = _Step.repetir;
          _message = null;
        });
        return true;
      case _Step.repetir:
        if (pin != _new) {
          setState(() {
            _new = null;
            _step = _Step.nuevo;
            _message = 'No coinciden. Escribe el nuevo PIN otra vez.';
          });
          return false;
        }
        await verifier.setPin(pin);
        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  SuccessCheck(size: 26),
                  SizedBox(width: CaseritoSpacing.sm),
                  Text('PIN cambiado'),
                ],
              ),
            ),
          );
        }
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        CaseritoSpacing.lg,
        0,
        CaseritoSpacing.lg,
        CaseritoSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 40,
            child: Center(
              child: Text(
                _message ?? '',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          PinPad(
            key: ValueKey(_step),
            autofocus: true,
            title: switch (_step) {
              _Step.actual => 'Tu PIN actual',
              _Step.nuevo => 'Tu nuevo PIN',
              _Step.repetir => 'Repite el nuevo PIN',
            },
            errorText: _step == _Step.actual
                ? 'PIN incorrecto (${3 - _wrong} intentos)'
                : ' ',
            onCompleted: _onPin,
          ),
        ],
      ),
    );
  }
}
