import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';
import 'neu/neu_surface.dart';

/// Selector de tipografía: cada opción se muestra escrita en su propia
/// fuente, con un ejemplo real (producto, cantidad y precio).
class FontPicker extends StatelessWidget {
  const FontPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final CaseritoFont selected;
  final ValueChanged<CaseritoFont> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 720 ? 2 : 1;
        const gap = CaseritoSpacing.md;
        final w = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final f in CaseritoFont.values)
              SizedBox(
                width: w,
                child: _FontTile(
                  font: f,
                  selected: f == selected,
                  onTap: () => onChanged(f),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FontTile extends StatelessWidget {
  const _FontTile({
    required this.font,
    required this.selected,
    required this.onTap,
  });

  final CaseritoFont font;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final preview = CaseritoTypography.textTheme(font);

    return NeuPressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel:
          'Tipografía ${font.label}${selected ? ', seleccionada' : ''}',
      radius: CaseritoRadii.lg,
      level: 1.5,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  font.label,
                  style: preview.titleLarge?.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  'Arroz extra 2.5 kg · S/ 4.50',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: preview.bodyLarge?.copyWith(color: scheme.onSurface),
                ),
                const SizedBox(height: 2),
                Text(
                  font.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: CaseritoSpacing.sm),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: selected ? scheme.primary : scheme.outline,
          ),
        ],
      ),
    );
  }
}
