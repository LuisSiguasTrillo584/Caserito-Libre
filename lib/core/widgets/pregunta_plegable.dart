import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';
import 'neu/neu_surface.dart';

/// Opción plegable, como una pregunta: se toca el título, se abre y muestra
/// las opciones; cerrada solo muestra lo elegido ([summary]). Quien la usa
/// decide cuál está abierta (así se deja una sola abierta a la vez).
class PreguntaPlegable extends StatelessWidget {
  const PreguntaPlegable({
    super.key,
    required this.title,
    required this.icon,
    required this.open,
    required this.onToggle,
    required this.child,
    this.summary,
    this.subtitle,
  });

  final String title;
  final IconData icon;

  /// Lo elegido, visible con la pregunta cerrada ("Claro", "Normal").
  final String? summary;

  /// Explicación corta, visible solo con la pregunta abierta.
  final String? subtitle;

  final bool open;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final duration = reduce ? Duration.zero : CaseritoMotion.base;

    return NeuSurface(
      radius: CaseritoRadii.lg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: open,
            label: '$title${summary == null ? '' : ': $summary'}',
            excludeSemantics: true,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(CaseritoRadii.lg),
                onTap: onToggle,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CaseritoSpacing.md,
                      vertical: CaseritoSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: scheme.primary),
                        const SizedBox(width: CaseritoSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(title, style: theme.textTheme.titleMedium),
                              if (summary != null && !open)
                                Text(
                                  summary!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        AnimatedRotation(
                          turns: open ? 0.5 : 0,
                          duration: duration,
                          curve: CaseritoMotion.out,
                          child: Icon(
                            Icons.expand_more_rounded,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Se abre y se cierra con suavidad (sin animación si el sistema
          // pide reducir movimiento).
          AnimatedSize(
            duration: duration,
            curve: CaseritoMotion.out,
            alignment: Alignment.topCenter,
            child: open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      CaseritoSpacing.md,
                      0,
                      CaseritoSpacing.md,
                      CaseritoSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (subtitle != null) ...[
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: CaseritoSpacing.md),
                        ],
                        child,
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
