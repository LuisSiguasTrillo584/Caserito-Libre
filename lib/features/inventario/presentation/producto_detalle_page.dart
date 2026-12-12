import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/router/destinations.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../compras/domain/compra.dart';
import '../../compras/presentation/compras_controller.dart';
import '../../ventas/domain/producto_venta.dart';
import '../domain/producto.dart';
import 'inventario_controller.dart';
import 'salidas_controller.dart';
import 'widgets/sacar_stock_sheet.dart';
import 'widgets/se_acabo_sheet.dart';
import '../domain/salida.dart';
import 'widgets/product_image.dart';

/// Ficha de producto con aire de tarjeta de tienda fina: foto (o
/// ilustración) en círculo con anillo, nombre con serifa y cada
/// presentación con su precio.
class ProductoDetallePage extends ConsumerWidget {
  const ProductoDetallePage({super.key, required this.typeId});

  final String typeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(inventoryProvider);
    final type = ref.read(inventoryProvider.notifier).byId(typeId);
    final mobile = screenSizeOf(context) == ScreenSize.mobile;

    final back = IconButton(
      tooltip: 'Volver al inventario',
      onPressed: () => context.go(AppDestination.inventario.path),
      icon: const Icon(Icons.arrow_back_rounded),
    );

    if (type == null) {
      return SafeArea(
        child: Column(
          children: [
            PageHeader(title: 'Producto', leading: back),
            const Expanded(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Producto no encontrado',
                message: 'Puede que se haya eliminado.',
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: mobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(
            title: 'Ficha del producto',
            subtitle: type.category,
            leading: back,
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CaseritoSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProductCard(type: type),
                    const SizedBox(height: CaseritoSpacing.lg),
                    _Actions(type: type),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends ConsumerWidget {
  const _ProductCard({required this.type});

  final ProductType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final now = ref.watch(clockProvider)();
    final kinds = {
      for (final p in type.presentations)
        p.unit.decimals
            ? 'por ${p.unit == SaleUnit.kg ? 'kilo' : p.unit.short}'
            : 'por unidad',
    }.join(' y ');

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          type.name.toUpperCase(),
          style: CaseritoTypography.serif(
            34,
            weight: 500,
          ).copyWith(color: scheme.onSurface, letterSpacing: 1),
        ),
        const SizedBox(height: 4),
        Text(
          '${type.category}, se vende $kinds',
          style: CaseritoTypography.serif(
            18,
            weight: 400,
          ).copyWith(color: brand.warmText, fontStyle: FontStyle.italic),
        ),
        if (type.isFictitious) ...[
          const SizedBox(height: 6),
          Text(
            'Dato ficticio de demostración',
            style: theme.textTheme.labelMedium?.copyWith(
              color: context.statusColors.expiring.foreground,
            ),
          ),
        ],
      ],
    );

    final presentations = Column(
      children: [
        for (final p in type.presentations)
          _PresentationRow(
            type: type,
            presentation: p,
            now: now,
            alertDays: type.effectiveAlertDays,
          ),
      ],
    );

    return NeuSurface(
      level: 2.5,
      radius: 28,
      padding: const EdgeInsets.all(CaseritoSpacing.xl),
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 640;
          final image = ProductImage(type: type, size: wide ? 240 : 190);
          final divider = Container(
            height: 1.5,
            margin: const EdgeInsets.symmetric(vertical: CaseritoSpacing.lg),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  brand.warm.withValues(alpha: 0.6),
                  brand.warm.withValues(alpha: 0),
                ],
              ),
            ),
          );
          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                image,
                const SizedBox(width: CaseritoSpacing.xxl),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [title, divider, presentations],
                  ),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: image),
              const SizedBox(height: CaseritoSpacing.lg),
              title,
              divider,
              presentations,
            ],
          );
        },
      ),
    );
  }
}

class _PresentationRow extends ConsumerWidget {
  const _PresentationRow({
    required this.type,
    required this.presentation,
    required this.now,
    required this.alertDays,
  });

  final ProductType type;
  final Presentation presentation;
  final DateTime now;
  final int alertDays;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = presentation;
    final lots = ref
        .watch(lotsProvider)
        .where((l) => l.presentationId == p.id && l.remaining > 0)
        .toList();
    final avgCost = averageCostCents(lots, p.id);
    final tol = openTolerance(lots, p.id);
    final stockLine = tol > 0 && p.stock > 0
        ? '≈ ${formatQuantity(p.stock)} ${p.unit.short} '
              '(± ${formatQuantity(tol)} ${p.unit.short})'
        : '${formatQuantity(p.stock)} ${p.unit.short}';
    final status = p.statusAt(now, alertDays: alertDays);
    final exp = p.nearestExpiry;
    // Cada compra es un lote con su fecha (lo que vence primero, primero).
    final ordered = fefoOrder(lots);
    final showLots = ordered.any((l) => l.expiry != null);
    String lotText(Lot l) {
      final qty = '${formatQuantity(l.remaining)} ${p.unit.short}';
      final e = l.expiry;
      if (e == null) return '$qty · sin vencimiento';
      final days = DateTime(
        e.year,
        e.month,
        e.day,
      ).difference(DateTime(now.year, now.month, now.day)).inDays;
      final when = days < 0
          ? 'venció el ${formatDate(e)}'
          : days == 0
          ? 'vence hoy'
          : 'vence el ${formatDate(e)}';
      return '$qty · $when';
    }

    final unitWord = p.unit.decimals
        ? 'por ${p.unit == SaleUnit.kg ? 'kilo' : p.unit.short}'
        : 'por unidad';

    final row = Semantics(
      label:
          '${p.label.isEmpty ? 'Unidad' : p.label}, precio de venta '
          '${formatCents(p.priceCents)} $unitWord'
          '${avgCost != null ? ', precio de compra ${formatCents(avgCost)}' : ''}, stock $stockLine, '
          '${status.label}'
          '${showLots ? ', lotes: ${ordered.map(lotText).join('; ')}' : ''}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: CaseritoSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(Icons.check_box_outlined, color: context.brand.warm),
            ),
            const SizedBox(width: CaseritoSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.label.isEmpty ? 'Unidad' : p.label,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    'Stock $stockLine'
                    '${p.minStock > 0 ? ' · mín. ${formatQuantity(p.minStock)}' : ''}'
                    '${p.barcode != null ? ' · ${p.barcode}' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (avgCost != null)
                    Builder(
                      builder: (context) {
                        final gain = p.priceCents - avgCost;
                        final tone = gain < 0
                            ? context.statusColors.out
                            : context.statusColors.normal;
                        return Text(
                          'Precio de compra ${formatCents(avgCost)} · '
                          '${gain < 0 ? 'pierdes' : 'ganas'} '
                          '${marginPercent(avgCost, p.priceCents).abs().toStringAsFixed(0)} % · '
                          '${lots.length} ${lots.length == 1 ? 'lote' : 'lotes'}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: tone.foreground,
                          ),
                        );
                      },
                    ),
                  if (showLots) ...[
                    for (final l in ordered.take(4))
                      Text(
                        lotText(l),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: context.statusColors.expiring.foreground,
                        ),
                      ),
                    if (ordered.length > 4)
                      Text(
                        'y ${ordered.length - 4} lotes más',
                        style: theme.textTheme.labelSmall,
                      ),
                  ] else if (exp != null)
                    Text(
                      'Lote más próximo vence en '
                      '${exp.difference(now).inDays} días',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: context.statusColors.expiring.foreground,
                      ),
                    ),
                  if (status != StockStatus.normal) ...[
                    const SizedBox(height: 4),
                    StatusChip(status: status),
                  ],
                ],
              ),
            ),
            const SizedBox(width: CaseritoSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatCents(p.priceCents),
                  style: CaseritoTypography.serif(26, weight: 500).copyWith(
                    color: context.brand.warmText,
                    fontFeatures: const [FontFeature.liningFigures()],
                  ),
                ),
                Text(
                  'precio de venta',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  unitWord,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    // A granel (kg, L): cuando se termina el saco se cierra y se ve si
    // quedó algo por explicar o si sobró.
    final canClose = p.unit.decimals && (lots.isNotEmpty || p.stock != 0);
    if (!canClose) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row,
        Padding(
          padding: const EdgeInsets.only(
            left: 24 + CaseritoSpacing.sm,
            bottom: CaseritoSpacing.md,
          ),
          child: TextButton.icon(
            onPressed: () => _closeOut(context, ref),
            icon: const Icon(Icons.inventory_outlined),
            label: Text('Se acabó ${bulkWord(p)}'),
          ),
        ),
      ],
    );
  }

  Future<void> _closeOut(BuildContext context, WidgetRef ref) async {
    final r = await showCloseOutSheet(context, type, presentation);
    if (r == null || !context.mounted) return;
    final out = r.out?.out;
    final text = out == null
        ? 'Listo: ${presentation.label} quedó en cero.'
        : out.reason == OutReason.sobrante
        ? 'Listo: se anotó que sobraron '
              '${formatQuantity(-out.quantity)} ${out.unitShort}.'
        : 'Listo: ${formatQuantity(out.quantity)} ${out.unitShort} '
              '(${out.reason.label.toLowerCase()}).';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => ref.read(stockOutsProvider.notifier).undoClose(r),
          ),
        ),
      );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.type});

  final ProductType type;

  Future<void> _takeOut(BuildContext context, WidgetRef ref) async {
    final receipt = await showStockOutSheet(context, type);
    if (receipt == null || !context.mounted) return;
    final o = receipt.out;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Listo: salieron ${formatQuantity(o.quantity)} ${o.unitShort} '
            '(${o.reason.label.toLowerCase()}).',
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => ref.read(stockOutsProvider.notifier).undo(receipt),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buttons = [
      MoneyButton(
        label: 'Vender',
        icon: Icons.point_of_sale_outlined,
        expand: true,
        onPressed: () => context.go(AppDestination.vender.path),
      ),
      SecondaryButton(
        label: 'Registrar compra',
        icon: Icons.add_shopping_cart_rounded,
        expand: true,
        onPressed: () => context.push(
          '${AppDestination.compras.path}/registrar?producto=${type.id}',
        ),
      ),
      SecondaryButton(
        label: 'Sacar del stock',
        icon: Icons.outbox_outlined,
        expand: true,
        onPressed: () => _takeOut(context, ref),
      ),
      PrimaryButton(
        label: 'Editar producto',
        icon: Icons.edit_outlined,
        expand: true,
        onPressed: () => context.go('/inventario/${type.id}/editar'),
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 760
          ? Row(
              children: [
                for (final (i, b) in buttons.indexed) ...[
                  if (i > 0) const SizedBox(width: CaseritoSpacing.md),
                  Expanded(child: b),
                ],
              ],
            )
          : Column(
              children: [
                for (final (i, b) in buttons.indexed) ...[
                  if (i > 0) const SizedBox(height: CaseritoSpacing.md),
                  b,
                ],
              ],
            ),
    );
  }
}
