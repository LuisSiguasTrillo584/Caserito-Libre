import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';
import 'neu/neu_surface.dart';
import 'status_chip.dart';

/// Fila de producto para listas de inventario y resultados de búsqueda.
///
/// Barra de color a la izquierda + chip con texto: el estado se lee de lejos
/// y también sin distinguir colores.
class ProductRow extends StatelessWidget {
  const ProductRow({
    super.key,
    required this.name,
    required this.detail,
    this.status = StockStatus.normal,
    this.statusLabel,
    this.price,
    this.leading,
    this.onTap,
    this.trailing,
  });

  final String name;

  /// Línea secundaria: stock y unidad ("2.5 kg · mín. 10 kg").
  final String detail;
  final StockStatus status;
  final String? statusLabel;

  /// Precio de venta ya formateado ("S/ 4.50 / kg").
  final String? price;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tone = context.statusColors.of(status);
    final showChip = status != StockStatus.normal;

    return Semantics(
      button: onTap != null,
      label: [
        name,
        detail,
        if (showChip) statusLabel ?? status.label,
        ?price,
      ].join(', '),
      excludeSemantics: true,
      child: NeuSurface(
        level: 1.5,
        radius: CaseritoRadii.lg,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: CaseritoRadii.card,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: CaseritoSizes.listRow,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  CaseritoSpacing.sm,
                  CaseritoSpacing.sm,
                  CaseritoSpacing.md,
                  CaseritoSpacing.sm,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: CaseritoSizes.statusBar,
                        decoration: BoxDecoration(
                          color: tone.accent,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: CaseritoSpacing.sm),
                      if (leading != null) ...[
                        Center(child: leading),
                        const SizedBox(width: CaseritoSpacing.sm),
                      ],
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            // El chip va debajo del detalle para no robarle
                            // ancho al nombre en pantallas angostas.
                            if (showChip) ...[
                              const SizedBox(height: CaseritoSpacing.xs),
                              StatusChip(status: status, label: statusLabel),
                            ],
                          ],
                        ),
                      ),
                      if (price != null) ...[
                        const SizedBox(width: CaseritoSpacing.sm),
                        Center(
                          child: Text(
                            price!,
                            style: CaseritoTypography.money(
                              context,
                              17,
                            ).copyWith(color: scheme.onSurface),
                          ),
                        ),
                      ],
                      if (trailing != null) ...[
                        const SizedBox(width: CaseritoSpacing.xs),
                        Center(child: trailing),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
