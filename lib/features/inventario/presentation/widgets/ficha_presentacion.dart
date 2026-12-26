import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../compras/domain/compra.dart';
import '../../../compras/presentation/compras_controller.dart';
import '../../../ventas/domain/producto_venta.dart';
import '../../domain/producto.dart';
import 'estante.dart';

/// Una presentación en la ficha, en tres partes separadas: cuánto queda,
/// los precios y cuándo vence. Cada dato con su nombre a la izquierda y su
/// valor a la derecha.
class PresentationCard extends ConsumerWidget {
  const PresentationCard({
    super.key,
    required this.type,
    required this.presentation,
    required this.now,
    this.footer,
  });

  static const _maxLots = 4;

  final ProductType type;
  final Presentation presentation;
  final DateTime now;
  final Widget? footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = presentation;
    final lots = fefoOrder(
      ref
          .watch(lotsProvider)
          .where((l) => l.presentationId == p.id && l.remaining > 0)
          .toList(),
    );
    final cost = averageCostCents(lots, p.id);
    final gain = cost == null ? null : p.priceCents - cost;
    final percent = cost == null
        ? null
        : '${marginPercent(cost, p.priceCents).abs().toStringAsFixed(0)} %';
    final status = type.statusOf(p, now);
    final quantity = stockQuantityText(p, tolerance: openTolerance(lots, p.id));
    final each = switch (p.unit) {
      SaleUnit.unidad => 'por unidad',
      SaleUnit.kg => 'por kilo',
      _ => 'por ${p.unit.short}',
    };
    final exp = p.nearestExpiry;
    final dated = lots.any((l) => l.expiry != null);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    // Lejos: la fecha. Cerca: con palabras ("Vence en 3 días").
    String when(DateTime? e) => e == null
        ? 'Sin fecha'
        : isNear(e)
        ? '${expiryText(e, now)} (${formatDate(e)})'
        : formatDate(e);

    Widget section(String title, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: CaseritoSpacing.md),
          child: Divider(height: 1, color: scheme.outlineVariant),
        ),
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: CaseritoSpacing.xs),
        ...children,
      ],
    );

    return NeuSurface(
      level: 2,
      radius: CaseritoRadii.xl,
      padding: const EdgeInsets.all(CaseritoSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              presentationLabel(p),
              style: CaseritoTypography.serif(22, weight: 700).copyWith(
                color: scheme.onSurface,
                fontFeatures: const [FontFeature.liningFigures()],
              ),
            ),
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Te queda', style: muted),
                    Text(
                      quantity,
                      style: CaseritoTypography.money(
                        context,
                        30,
                      ).copyWith(color: scheme.onSurface),
                    ),
                    if (p.minStock > 0)
                      Text(
                        'Tu mínimo: ${formatQuantity(p.minStock)}\u00A0'
                        '${p.unit.short}',
                        style: muted,
                      ),
                    if (status != StockStatus.normal) ...[
                      const SizedBox(height: CaseritoSpacing.xs),
                      // La misma etiqueta que en la lista.
                      ShelfTag.forStock(context, p) ??
                          StatusChip(status: status),
                    ],
                  ],
                ),
              ),
              if (StockJar.canShowLevel(type.effectiveArt) &&
                  fillLevel(p) != null) ...[
                const SizedBox(width: CaseritoSpacing.md),
                ExcludeSemantics(
                  child: StockJar(
                    art: type.effectiveArt,
                    presentation: p,
                    height: 96,
                  ),
                ),
              ],
            ],
          ),
          section('Precios $each', [
            DataLine(
              label: 'Precio de venta',
              value: formatCents(p.priceCents),
            ),
            DataLine(
              label: 'Precio de compra',
              value: cost == null ? 'Sin compras aún' : formatCents(cost),
            ),
            if (gain != null)
              DataLine(
                label: gain < 0 ? 'Pierdes' : 'Ganas',
                value: '${formatCents(gain.abs())} ($percent)',
                strong: true,
                color: gain < 0
                    ? context.statusColors.out.foreground
                    : context.statusColors.normal.foreground,
              ),
          ]),
          if (dated)
            section(lots.length == 1 ? 'Vencimiento' : 'Vencimiento por lote', [
              for (final l in lots.take(_maxLots))
                DataLine(
                  label: '${formatQuantity(l.remaining)}\u00A0${p.unit.short}',
                  value: when(l.expiry),
                  color: l.expiry != null && isNear(l.expiry!)
                      ? context.statusColors.expiring.foreground
                      : null,
                ),
              if (lots.length > _maxLots)
                Text(
                  lots.length - _maxLots == 1
                      ? 'y 1 lote más'
                      : 'y ${lots.length - _maxLots} lotes más',
                  style: muted,
                ),
            ])
          else if (exp != null)
            section('Vencimiento', [
              DataLine(label: 'El más próximo', value: when(exp)),
            ]),
          if (p.barcode case final code?)
            section('Código de barras', [Text(code, style: muted)]),
          if (footer != null) ...[
            const SizedBox(height: CaseritoSpacing.sm),
            footer!,
          ],
        ],
      ),
    );
  }

  /// Dentro de los días de aviso que eligió para este producto.
  bool isNear(DateTime e) =>
      DateUtils.dateOnly(e).difference(DateUtils.dateOnly(now)).inDays <=
      type.effectiveAlertDays;
}

/// "Precio de venta ........ S/ 9.20". Si no entran juntos, el valor baja
/// entero al siguiente renglón.
class DataLine extends StatelessWidget {
  const DataLine({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
    this.color,
  });

  final String label;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CaseritoSpacing.md,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: strong ? color : scheme.onSurfaceVariant,
                fontWeight: strong ? FontWeight.w700 : null,
              ),
            ),
            Text(
              value,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: color ?? scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
