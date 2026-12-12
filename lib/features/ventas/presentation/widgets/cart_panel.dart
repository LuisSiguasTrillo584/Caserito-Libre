import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../compras/domain/compra.dart';
import '../../../compras/presentation/compras_controller.dart';
import '../../domain/carrito.dart';
import '../../domain/producto_venta.dart';

/// Detalle de la venta: líneas con − / +, total y botón Cobrar.
class CartPanel extends StatelessWidget {
  const CartPanel({
    super.key,
    required this.cart,
    required this.onSetQuantity,
    required this.onEditQuantity,
    required this.onRemove,
    required this.onClear,
    required this.onCharge,
    this.showChargeShortcut = false,
  });

  final Cart cart;
  final void Function(SaleProduct, double) onSetQuantity;
  final void Function(CartLine) onEditQuantity;
  final void Function(SaleProduct) onRemove;
  final VoidCallback onClear;
  final VoidCallback onCharge;

  /// Muestra el atajo de teclado en el botón (escritorio).
  final bool showChargeShortcut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text('Venta actual', style: theme.textTheme.titleLarge),
              ),
            ),
            if (!cart.isEmpty)
              TextButton.icon(
                onPressed: onClear,
                icon: Icon(Icons.delete_sweep_outlined, color: scheme.error),
                label: Text('Vaciar', style: TextStyle(color: scheme.error)),
              ),
          ],
        ),
        const SizedBox(height: CaseritoSpacing.sm),
        Expanded(
          child: cart.isEmpty
              ? const EmptyState(
                  icon: Icons.shopping_basket_outlined,
                  title: 'Toca un producto',
                  message: 'Se agrega a la venta. A granel te pide el peso.',
                )
              : ListView.separated(
                  itemCount: cart.lines.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: CaseritoSpacing.sm),
                  itemBuilder: (context, i) => _LineRow(
                    line: cart.lines[i],
                    onSetQuantity: onSetQuantity,
                    onEdit: onEditQuantity,
                    onRemove: onRemove,
                  ),
                ),
        ),
        const SizedBox(height: CaseritoSpacing.md),
        NeuWell(
          radius: CaseritoRadii.lg,
          padding: const EdgeInsets.symmetric(
            horizontal: CaseritoSpacing.md,
            vertical: CaseritoSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${cart.itemCount} '
                  '${cart.itemCount == 1 ? 'producto' : 'productos'}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: CaseritoSpacing.sm),
              Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    formatCents(cart.totalCents),
                    style: CaseritoTypography.money(context, 30),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CaseritoSpacing.md),
        MoneyButton(
          label: showChargeShortcut ? 'Cobrar (F12)' : 'Cobrar',
          icon: Icons.payments_outlined,
          expand: true,
          onPressed: cart.isEmpty ? null : onCharge,
        ),
      ],
    );
  }
}

class _LineRow extends ConsumerWidget {
  const _LineRow({
    required this.line,
    required this.onSetQuantity,
    required this.onEdit,
    required this.onRemove,
  });

  final CartLine line;
  final void Function(SaleProduct, double) onSetQuantity;
  final void Function(CartLine) onEdit;
  final void Function(SaleProduct) onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = line.product;
    // Saco de peso aproximado: pasarse un poco puede ser solo el ± del saco.
    final tol = line.exceedsStock && p.unit.decimals
        ? openTolerance(ref.watch(lotsProvider), p.id)
        : 0.0;
    final withinTol = tol > 0 && line.quantity <= p.stock + tol + 1e-9;
    final step = p.unit.decimals ? 0.25 : 1.0;
    final qty = '${formatQuantity(line.quantity)} ${p.unit.short}';

    return Dismissible(
      key: ValueKey(p.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(p),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: CaseritoSpacing.lg),
        decoration: BoxDecoration(
          color: context.statusColors.out.background,
          borderRadius: CaseritoRadii.card,
        ),
        child: Icon(Icons.delete_outline_rounded, color: scheme.error),
      ),
      child: NeuSurface(
        level: 1,
        radius: CaseritoRadii.lg,
        padding: const EdgeInsets.all(CaseritoSpacing.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    '$qty × ${formatCents(p.priceCents)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (line.exceedsStock)
                    Text(
                      withinTol
                          ? 'Supera el stock registrado, pero cabe en el '
                                '± del saco (± ${formatQuantity(tol)} ${p.unit.short})'
                          : 'Supera el stock registrado',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: context.statusColors.low.foreground,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    formatCents(line.totalCents),
                    style: CaseritoTypography.money(context, 17),
                  ),
                ],
              ),
            ),
            const SizedBox(width: CaseritoSpacing.xs),
            _StepKey(
              icon: line.quantity <= step
                  ? Icons.delete_outline_rounded
                  : Icons.remove_rounded,
              label: line.quantity <= step
                  ? 'Quitar ${p.name}'
                  : 'Restar a ${p.name}',
              onTap: () => onSetQuantity(p, line.quantity - step),
            ),
            Semantics(
              button: true,
              label: 'Cantidad de ${p.name}: $qty. Cambiar',
              excludeSemantics: true,
              child: InkWell(
                onTap: () => onEdit(line),
                borderRadius: BorderRadius.circular(CaseritoRadii.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 56,
                    minHeight: CaseritoSizes.minTap,
                  ),
                  child: Center(
                    child: Text(
                      formatQuantity(line.quantity),
                      style: CaseritoTypography.money(context, 18),
                    ),
                  ),
                ),
              ),
            ),
            _StepKey(
              icon: Icons.add_rounded,
              label: 'Sumar a ${p.name}',
              onTap: () => onSetQuantity(p, line.quantity + step),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepKey extends StatelessWidget {
  const _StepKey({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NeuPressable(
    onPressed: onTap,
    semanticLabel: label,
    tooltip: label,
    shape: BoxShape.circle,
    level: 1,
    child: Icon(icon, color: Theme.of(context).colorScheme.primary),
  );
}
