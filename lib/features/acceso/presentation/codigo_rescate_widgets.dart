import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/codigo_rescate.dart';
import 'session_controller.dart';

/// Muestra el código de rescate recién creado, una sola vez, y pide
/// confirmar que se anotó en papel antes de seguir.
class RescueCodeView extends StatefulWidget {
  const RescueCodeView({super.key, required this.code, required this.onDone});

  final String code;
  final VoidCallback onDone;

  @override
  State<RescueCodeView> createState() => _RescueCodeViewState();
}

class _RescueCodeViewState extends State<RescueCodeView> {
  bool _written = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final code = formatRescueCode(widget.code);
    // Para lectores de pantalla: letra por letra.
    final spelled = normalizeRescueCode(code).split('').join(' ');
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Anota tu código de rescate',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: CaseritoSpacing.sm),
        Text(
          'Si un día olvidas tu PIN, con este código creas uno nuevo. '
          'Escríbelo en un papel y guárdalo lejos del celular.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: CaseritoSpacing.md),
        Semantics(
          label: 'Código de rescate: $spelled',
          excludeSemantics: true,
          child: NeuWell(
            radius: CaseritoRadii.lg,
            padding: const EdgeInsets.symmetric(
              horizontal: CaseritoSpacing.md,
              vertical: CaseritoSpacing.lg,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                code,
                maxLines: 1,
                style: theme.textTheme.displaySmall?.copyWith(
                  letterSpacing: 4,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: CaseritoSpacing.sm),
        Text(
          'No se vuelve a mostrar. Si lo pierdes, puedes pedir uno nuevo en '
          'Más, en Seguridad.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: CaseritoSpacing.sm),
        CheckboxListTile(
          value: _written,
          onChanged: (v) => setState(() => _written = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: const Text('Ya lo anoté en un papel'),
        ),
        const SizedBox(height: CaseritoSpacing.sm),
        PrimaryButton(
          label: 'Listo',
          icon: Icons.check_rounded,
          expand: true,
          onPressed: _written ? widget.onDone : null,
        ),
      ],
    );
  }
}

/// Más → Seguridad: pide el PIN actual y crea un código de rescate nuevo
/// (el anterior deja de servir). Devuelve verdadero si se creó.
Future<bool> showNewRescueCodeSheet(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      builder: (_) => const _NewRescueSheet(),
    ) ??
    false;

class _NewRescueSheet extends ConsumerStatefulWidget {
  const _NewRescueSheet();

  @override
  ConsumerState<_NewRescueSheet> createState() => _NewRescueSheetState();
}

class _NewRescueSheetState extends ConsumerState<_NewRescueSheet> {
  String? _code;
  int _wrong = 0;

  Future<bool> _onPin(String pin) async {
    final verifier = ref.read(pinVerifierProvider);
    if (await verifier.verify(pin)) {
      final code = await verifier.createRescueCode();
      if (mounted) setState(() => _code = code);
      return true;
    }
    _wrong++;
    if (_wrong >= 3 && mounted) {
      Navigator.of(context).pop(false);
      ref.read(sessionProvider.notifier).lock();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = _code;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        CaseritoSpacing.lg,
        0,
        CaseritoSpacing.lg,
        CaseritoSpacing.xl,
      ),
      child: code != null
          ? RescueCodeView(
              code: code,
              onDone: () => Navigator.of(context).pop(true),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Para crear un código de rescate nuevo, escribe tu PIN. '
                  'El código anterior dejará de servir.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: CaseritoSpacing.md),
                PinPad(
                  autofocus: true,
                  length: ref.read(pinVerifierProvider).length,
                  title: 'Tu PIN',
                  errorText: 'PIN incorrecto (${3 - _wrong} intentos)',
                  onCompleted: _onPin,
                ),
              ],
            ),
    );
  }
}
