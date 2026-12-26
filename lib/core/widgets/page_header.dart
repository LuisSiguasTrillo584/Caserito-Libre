import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';

/// Encabezado de sección: título grande, subtítulo opcional y acciones.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.subtitleOnTop = false,
    this.compact = false,
    this.serifTitle = false,
  });

  /// Título más pequeño (celular): ocupa menos alto.
  final bool compact;

  /// Título con la serifa elegante de las fichas.
  final bool serifTitle;

  /// El subtítulo va en su propia línea, a todo el ancho, encima del
  /// título (para que no lo corten los íconos de la derecha).
  final bool subtitleOnTop;

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitleText = subtitle == null
        ? null
        : Text(
            subtitle!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          );
    final row = _row(theme, subtitleOnTop ? null : subtitleText);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CaseritoSpacing.lg,
        CaseritoSpacing.lg,
        CaseritoSpacing.md,
        CaseritoSpacing.sm,
      ),
      child: subtitleOnTop && subtitleText != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                subtitleText,
                const SizedBox(height: CaseritoSpacing.xxs),
                row,
              ],
            )
          : row,
    );
  }

  Widget _row(ThemeData theme, Widget? subtitleText) => Row(
    children: [
      if (leading != null) ...[
        leading!,
        const SizedBox(width: CaseritoSpacing.sm),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ?subtitleText,
            Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: serifTitle
                    ? CaseritoTypography.serif(
                        30,
                        weight: 700,
                      ).copyWith(color: theme.colorScheme.onSurface)
                    : compact
                    ? theme.textTheme.headlineSmall
                    : theme.textTheme.headlineMedium,
              ),
            ),
          ],
        ),
      ),
      ...actions,
    ],
  );
}
