import 'package:flutter/material.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/producto_venta.dart';

/// Tecla de producto en la grilla de venta. Un toque agrega 1 (o abre la
/// cantidad si es a granel); mantener presionado abre la cantidad siempre.
class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.inCart,
    required this.onTap,
    required this.onLongPress,
    this.image,
  });

  final SaleProduct product;

  /// Cantidad que ya está en el carrito (0 si no está).
  final double inCart;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  /// Foto o ilustración del producto (si no, el icono de su categoría).
  final Widget? image;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final p = product;
    final price =
        '${formatCents(p.priceCents)}'
        '${p.unit == SaleUnit.unidad ? '' : ' /${p.unit.short}'}';
    final qty = formatQuantity(inCart);
    final tone = context.categories.of(p.category);

    return GestureDetector(
      onLongPress: onLongPress,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: NeuPressable(
              onPressed: onTap,
              semanticLabel:
                  '${p.name}, $price'
                  '${p.status != StockStatus.normal ? ', ${p.status.label}' : ''}'
                  '${inCart > 0 ? ', en la venta: $qty ${p.unit.short}' : ''}',
              radius: CaseritoRadii.lg,
              level: 1.5,
              minSize: const Size(double.infinity, double.infinity),
              padding: const EdgeInsets.all(CaseritoSpacing.sm),
              child: ShrinkToFit(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        // Icono de categoría en su color: el ojo encuentra
                        // por color antes que por texto.
                        image ??
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: tone.background,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                tone.icon,
                                size: 19,
                                color: tone.foreground,
                              ),
                            ),
                        const Spacer(),
                        if (p.unit.decimals)
                          Tooltip(
                            message: 'Se vende a granel',
                            child: Icon(
                              Icons.scale_outlined,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: CaseritoSpacing.xs),
                    Text(
                      p.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      price,
                      maxLines: 1,
                      style: CaseritoTypography.money(
                        context,
                        17,
                      ).copyWith(color: scheme.primary),
                    ),
                    if (p.status != StockStatus.normal) ...[
                      const SizedBox(height: 6),
                      StatusChip(status: p.status),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (inCart > 0)
            Positioned(
              top: -6,
              right: -6,
              child: ExcludeSemantics(
                // Al cambiar la cantidad, la burbuja "salta" un poco
                // (de 0.85 a 1, nunca desde cero).
                child: AnimatedSwitcher(
                  duration: CaseritoMotion.fast,
                  switchInCurve: CaseritoMotion.out,
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: ScaleTransition(
                      scale: Tween(begin: 0.85, end: 1.0).animate(a),
                      child: child,
                    ),
                  ),
                  child: Container(
                    key: ValueKey(qty),
                    constraints: const BoxConstraints(minWidth: 28),
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: brand.money,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: brand.money.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      qty,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: brand.onMoney,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
