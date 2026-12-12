import 'package:flutter/material.dart';

import '../../../core/theme/caserito_theme.dart';
import 'appearance_controller.dart';

/// Deslizador del tamaño de letra: 5 pasos entre compacta y amplia, con una
/// muestra que se ve al instante. El rango es limitado a propósito para que
/// las palabras no se partan.
class TextSizeSlider extends StatelessWidget {
  const TextSizeSlider({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final TextSize value;
  final ValueChanged<TextSize> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const steps = TextSize.values;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Text(
                'A',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Slider(
                value: value.index.toDouble(),
                min: 0,
                max: (steps.length - 1).toDouble(),
                divisions: steps.length - 1,
                label: value.label,
                semanticFormatterCallback: (v) => steps[v.round()].label,
                onChanged: (v) => onChanged(steps[v.round()]),
              ),
            ),
            ExcludeSemantics(
              child: Text(
                'A',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        Center(
          child: Text(
            value.label,
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
          ),
        ),
        const SizedBox(height: CaseritoSpacing.sm),
        // Muestra: así se verán los productos y los precios.
        Container(
          padding: const EdgeInsets.all(CaseritoSpacing.md),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(CaseritoRadii.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Arroz extra · Bolsa 5 kg',
                style: theme.textTheme.titleMedium,
              ),
              Text(
                'S/ 21.00 · quedan 4 unidades',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
