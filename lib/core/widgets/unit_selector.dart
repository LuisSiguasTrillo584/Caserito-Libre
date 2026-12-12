import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';
import 'neu/neu_segmented.dart';

/// Opción de unidad (kg, unidad, saco...).
@immutable
class UnitOption<T> {
  const UnitOption({required this.value, required this.label, this.hint});

  final T value;
  final String label;

  /// Equivalencia que se muestra al elegirla ("1 saco = 50 kg").
  final String? hint;
}

/// Selector de unidad de compra o de venta.
///
/// Hasta 4 opciones: interruptor físico de ancho completo.
/// Más de 4: chips que pasan a la línea siguiente.
class UnitSelector<T> extends StatelessWidget {
  const UnitSelector({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<UnitOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final current = options.where((o) => o.value == selected).firstOrNull;

    final Widget picker;
    if (options.length <= 4) {
      picker = NeuSegmented<T>(
        segments: [
          for (final o in options)
            NeuSegment<T>(value: o.value, label: o.label),
        ],
        selected: selected,
        onChanged: onChanged,
      );
    } else {
      picker = Wrap(
        spacing: CaseritoSpacing.xs,
        runSpacing: CaseritoSpacing.xs,
        children: [
          for (final o in options)
            ChoiceChip(
              label: Text(o.label),
              selected: o.value == selected,
              onSelected: (_) => onChanged(o.value),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              labelPadding: const EdgeInsets.symmetric(horizontal: 8),
              showCheckmark: false,
              selectedColor: scheme.primaryContainer,
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.titleSmall),
        const SizedBox(height: CaseritoSpacing.xs),
        picker,
        if (current?.hint != null) ...[
          const SizedBox(height: CaseritoSpacing.xs),
          Row(
            children: [
              Icon(
                Icons.swap_horiz_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  current!.hint!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
