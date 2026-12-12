import 'package:flutter/material.dart';

import '../../core/theme/caserito_theme.dart';
import 'textos_legales.dart';

/// Muestra un documento legal en una hoja que sube desde abajo. No usa
/// rutas, así se puede leer también antes de crear el PIN.
Future<void> showLegalSheet(BuildContext context, LegalDocument doc) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      builder: (_) => _LegalSheet(doc: doc),
    );

class _LegalSheet extends StatelessWidget {
  const _LegalSheet({required this.doc});

  final LegalDocument doc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(
          CaseritoSpacing.lg,
          CaseritoSpacing.sm,
          CaseritoSpacing.lg,
          CaseritoSpacing.xl,
        ),
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(doc.title, style: theme.textTheme.titleLarge),
                ),
              ),
              IconButton(
                tooltip: 'Cerrar',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          Text(
            doc.intro,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          for (final section in doc.sections) ...[
            const SizedBox(height: CaseritoSpacing.lg),
            Semantics(
              header: true,
              child: Text(section.title, style: theme.textTheme.titleMedium),
            ),
            for (final p in section.paragraphs) ...[
              const SizedBox(height: CaseritoSpacing.xs),
              Text(p, style: theme.textTheme.bodyMedium),
            ],
          ],
        ],
      ),
    );
  }
}

/// Casilla para aceptar los términos y el aviso de privacidad, con botones
/// para leerlos. Se usa al crear el PIN (primer uso).
class LegalAcceptance extends StatelessWidget {
  const LegalAcceptance({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          value: value,
          onChanged: (v) => onChanged(v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Leí y acepto los Términos de uso y el Aviso de privacidad.',
            style: theme.textTheme.bodyMedium,
          ),
        ),
        TextButtonTheme(
          data: TextButtonThemeData(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => showLegalSheet(context, termsOfUse),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Leer términos'),
                  ),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () => showLegalSheet(context, privacyNotice),
                  child: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Leer privacidad'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
