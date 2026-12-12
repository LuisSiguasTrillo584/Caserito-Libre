import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/caserito_theme.dart';
import 'neu_surface.dart';

/// Opción de un [NeuSegmented].
@immutable
class NeuSegment<T> {
  const NeuSegment({required this.value, required this.label, this.icon});
  final T value;
  final String label;
  final IconData? icon;
}

/// Selector tipo interruptor físico: una pista hundida donde la opción
/// elegida sobresale como una pieza en relieve.
class NeuSegmented<T> extends StatelessWidget {
  const NeuSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<NeuSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return NeuWell(
      radius: CaseritoRadii.md + 4,
      padding: const EdgeInsets.all(5),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: Semantics(
                button: true,
                selected: s.value == selected,
                label: s.label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (s.value == selected) return;
                    HapticFeedback.selectionClick();
                    onChanged(s.value);
                  },
                  child: AnimatedSwitcher(
                    duration: reduce ? Duration.zero : CaseritoMotion.base,
                    child: s.value == selected
                        ? NeuSurface(
                            key: const ValueKey(true),
                            level: 1,
                            radius: CaseritoRadii.md,
                            child: _label(theme, s, scheme.primary),
                          )
                        : KeyedSubtree(
                            key: const ValueKey(false),
                            child: _label(theme, s, scheme.onSurfaceVariant),
                          ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _label(ThemeData theme, NeuSegment<T> s, Color color) => SizedBox(
    height: CaseritoSizes.minTap,
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (s.icon != null) ...[
            Icon(s.icon, size: 20, color: color),
            const SizedBox(width: 6),
          ],
          // Si no cabe, se achica un poco en vez de cortarse ("Automá…").
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                s.label,
                maxLines: 1,
                style: theme.textTheme.labelLarge?.copyWith(color: color),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
