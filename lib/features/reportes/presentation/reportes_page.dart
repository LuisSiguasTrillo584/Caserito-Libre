import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/tiendas.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../inicio/presentation/inicio_page.dart' show bentoColumnsFor;
import '../../ventas/presentation/historial_ventas.dart';
import '../domain/reportes.dart';
import 'exportar_excel.dart';
import 'reportes_controller.dart';

/// Reportes del negocio: ganancia real, caja, fiados, compras, ventas por
/// día, más vendidos y por categoría. Se exporta a Excel.
class ReportesPage extends ConsumerWidget {
  const ReportesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final r = ref.watch(reportProvider);
    final period = ref.watch(reportPeriodProvider);
    final receivable = ref.watch(receivableProvider);
    final invValue = ref.watch(inventoryValueProvider);
    ref.watch(salesHistoryProvider);
    final fictitious =
        ref.read(salesHistoryProvider.notifier).hasFictitious
        // En la tienda de práctica ya lo dice la franja de arriba.
        &&
        !ref.watch(isPracticeProvider);
    final mobile = screenSizeOf(context) == ScreenSize.mobile;

    Future<void> export() => exportReportToExcel(context, ref);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: mobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(
            title: 'Reportes',
            subtitle: _rangeText(r),
            actions: [
              if (mobile)
                NeuPressable(
                  onPressed: export,
                  semanticLabel: 'Exportar a Excel',
                  tooltip: 'Exportar a Excel',
                  shape: BoxShape.circle,
                  minSize: const Size.square(52),
                  child: Icon(Icons.table_view_rounded, color: scheme.primary),
                )
              else
                PrimaryButton(
                  label: 'Exportar a Excel',
                  icon: Icons.table_view_rounded,
                  onPressed: export,
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CaseritoSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (fictitious) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.science_outlined,
                        size: 18,
                        color: context.statusColors.expiring.foreground,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Modo desarrollo · incluye ventas ficticias',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: context.statusColors.expiring.foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CaseritoSpacing.sm),
                ],
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  child: Row(
                    children: [
                      for (final p in ReportPeriod.values)
                        Padding(
                          padding: const EdgeInsets.only(
                            right: CaseritoSpacing.xs,
                          ),
                          child: NeuPressable(
                            onPressed: () =>
                                ref.read(reportPeriodProvider.notifier).set(p),
                            selected: p == period,
                            semanticLabel: 'Periodo: ${p.label}',
                            radius: CaseritoRadii.pill,
                            level: 1,
                            minSize: const Size(64, 46),
                            padding: const EdgeInsets.symmetric(
                              horizontal: CaseritoSpacing.md,
                            ),
                            child: Text(
                              p.label,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: p == period
                                    ? scheme.primary
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: CaseritoSpacing.md),
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = bentoColumnsFor(c.maxWidth);
                    final wide = cols >= 6;
                    return BentoGrid(
                      columns: cols,
                      tiles: [
                        BentoTile(
                          cols: wide ? 3 : 2,
                          rows: 2,
                          child: KpiCard.hero(
                            label: 'Ganancia',
                            value: formatCents(r.profitCents),
                            caption:
                                'margen ${r.marginPercent.toStringAsFixed(0)} % · '
                                '${r.salesCount} ventas',
                          ),
                        ),
                        BentoTile(
                          child: KpiCard(
                            label: 'Vendido',
                            value: formatCents(r.revenueCents),
                            icon: Icons.point_of_sale_outlined,
                            caption:
                                'ticket ${formatCents(r.averageTicketCents)}',
                          ),
                        ),
                        BentoTile(
                          child: KpiCard(
                            label: 'Costo de lo vendido',
                            value: formatCents(r.costCents),
                            icon: Icons.inventory_2_outlined,
                            caption: 'según los lotes',
                          ),
                        ),
                        BentoTile(
                          child: KpiCard(
                            label: 'Caja neta',
                            value: formatCents(r.cashNetCents),
                            icon: Icons.account_balance_wallet_outlined,
                            caption: 'entradas − salidas',
                          ),
                        ),
                        BentoTile(
                          child: KpiCard(
                            label: 'Vendido fiado',
                            value: formatCents(r.creditSalesCents),
                            icon: Icons.menu_book_outlined,
                            caption:
                                'por cobrar ${formatCents(receivable.totalCents)}',
                          ),
                        ),
                        BentoTile(
                          cols: cols == 4 ? 2 : (wide ? 3 : 1),
                          child: KpiCard(
                            label: 'Compras',
                            value: formatCents(r.purchasesCents),
                            icon: Icons.local_shipping_outlined,
                            caption: 'pagadas en el periodo',
                          ),
                        ),
                        BentoTile(
                          cols: cols == 4 ? 2 : (wide ? 3 : 1),
                          child: KpiCard(
                            label: 'Inventario a costo',
                            value: formatCents(invValue),
                            icon: Icons.warehouse_outlined,
                            caption: 'lo que queda en lotes',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (r.uncostedSales > 0) ...[
                  const SizedBox(height: CaseritoSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: context.statusColors.low.foreground,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${r.uncostedSales} ventas incluyen mercadería sin '
                          'compra registrada: su costo no se conoce, así que la '
                          'ganancia real puede ser menor. Registra las compras '
                          'para que sea exacta.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: context.statusColors.low.foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                if (r.homeUseCents > 0 || r.shrinkCents > 0) ...[
                  const SizedBox(height: CaseritoSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.outbox_outlined,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Salió sin venderse (a costo): '
                          '${[if (r.homeUseCents > 0) 'para tu casa ${formatCents(r.homeUseCents)}', if (r.shrinkCents > 0) 'otros motivos ${formatCents(r.shrinkCents)}'].join(' · ')}.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: CaseritoSpacing.lg),
                _Frame(
                  title: 'Ventas por día',
                  legend: true,
                  child: SizedBox(height: 220, child: _DayChart(days: r.byDay)),
                ),
                const SizedBox(height: CaseritoSpacing.lg),
                LayoutBuilder(
                  builder: (context, c) {
                    final top = _Frame(
                      title: 'Más vendidos',
                      child: _TopProducts(
                        items: r.topProducts.take(6).toList(),
                      ),
                    );
                    final cats = _Frame(
                      title: 'Por categoría',
                      child: _Categories(
                        items: r.byCategory,
                        total: r.revenueCents,
                      ),
                    );
                    if (c.maxWidth < 720) {
                      return Column(
                        children: [
                          top,
                          const SizedBox(height: CaseritoSpacing.lg),
                          cats,
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: top),
                        const SizedBox(width: CaseritoSpacing.lg),
                        Expanded(child: cats),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _rangeText(ReportSummary r) {
    String d(DateTime x) =>
        '${x.day.toString().padLeft(2, '0')}/${x.month.toString().padLeft(2, '0')}';
    final last = r.to.subtract(const Duration(days: 1));
    if (r.period == ReportPeriod.todo) return 'Desde el inicio';
    if (r.from.year == last.year &&
        r.from.month == last.month &&
        r.from.day == last.day) {
      return '${r.period.label} · ${d(last)}';
    }
    return '${r.period.label} · ${d(r.from)} al ${d(last)}';
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.title, required this.child, this.legend = false});

  final String title;
  final Widget child;
  final bool legend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget dot(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
    return NeuSurface(
      radius: CaseritoRadii.lg,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: CaseritoSpacing.md,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
              if (legend) ...[
                dot(scheme.primary, 'Vendido'),
                dot(context.brand.money, 'Ganancia'),
              ],
            ],
          ),
          const SizedBox(height: CaseritoSpacing.md),
          child,
        ],
      ),
    );
  }
}

/// Barras por día: vendido (azul) y, dentro, la ganancia (verde).
class _DayChart extends StatelessWidget {
  const _DayChart({required this.days});

  final List<DayTotal> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (days.every((d) => d.revenueCents == 0)) {
      return Center(
        child: Text(
          'Sin ventas en este periodo',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final best = days.reduce(
      (a, b) => a.revenueCents >= b.revenueCents ? a : b,
    );
    final total = days.fold(0, (s, d) => s + d.revenueCents);
    return Semantics(
      label:
          'Gráfico de ventas por día. Total ${formatCents(total)}. Mejor día: '
          '${best.day.day}/${best.day.month} con ${formatCents(best.revenueCents)}.',
      excludeSemantics: true,
      child: CustomPaint(
        painter: _BarsPainter(
          days: days,
          revenue: scheme.primary,
          profit: context.brand.money,
          grid: scheme.outlineVariant,
          label: theme.textTheme.labelSmall!.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w400,
          ),
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({
    required this.days,
    required this.revenue,
    required this.profit,
    required this.grid,
    required this.label,
  });

  final List<DayTotal> days;
  final Color revenue;
  final Color profit;
  final Color grid;
  final TextStyle label;

  @override
  void paint(Canvas canvas, Size size) {
    const bottom = 22.0;
    const left = 44.0;
    final chartH = size.height - bottom;
    final chartW = size.width - left;
    final maxV = days.map((d) => d.revenueCents).fold(1, math.max);
    // Escala redondeada a un número cómodo.
    final step = _niceStep(maxV / 3);
    final top = (maxV / step).ceil() * step;

    void text(String s, Offset at, {TextAlign align = TextAlign.left}) {
      final tp = TextPainter(
        text: TextSpan(text: s, style: label),
        textDirection: TextDirection.ltr,
        textAlign: align,
      )..layout();
      final dx = align == TextAlign.right
          ? at.dx - tp.width
          : at.dx - tp.width / 2;
      tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
    }

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var v = 0; v <= top; v += step) {
      final y = chartH - chartH * v / top;
      canvas.drawLine(Offset(left, y), Offset(size.width, y), gridPaint);
      text(
        'S/ ${(v / 100).round()}',
        Offset(left - 6, y),
        align: TextAlign.right,
      );
    }

    final slot = chartW / days.length;
    final barW = math.min(28.0, slot * 0.62);
    final labelEvery = (days.length / 7).ceil().clamp(1, 31);
    for (final (i, d) in days.indexed) {
      final x = left + slot * i + (slot - barW) / 2;
      final h = chartH * d.revenueCents / top;
      final ph = chartH * math.max(0, d.profitCents) / top;
      final r = Radius.circular(math.min(6, barW / 3));
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, chartH - h, barW, h),
          topLeft: r,
          topRight: r,
        ),
        Paint()..color = revenue,
      );
      if (ph > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTWH(x + barW * 0.2, chartH - ph, barW * 0.6, ph),
            topLeft: r,
            topRight: r,
          ),
          Paint()..color = profit,
        );
      }
      if (i % labelEvery == 0 || i == days.length - 1) {
        text('${d.day.day}/${d.day.month}', Offset(x + barW / 2, chartH + 12));
      }
    }
  }

  static int _niceStep(double raw) {
    if (raw <= 0) return 100;
    final pow10 = math.pow(10, (math.log(raw) / math.ln10).floor()).toInt();
    for (final m in [1, 2, 5, 10]) {
      if (m * pow10 >= raw) return m * pow10;
    }
    return 10 * pow10;
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.days != days;
}

class _TopProducts extends StatelessWidget {
  const _TopProducts({required this.items});

  final List<ProductTotal> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (items.isEmpty) {
      return Text(
        'Sin ventas en este periodo',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      );
    }
    final max = items.first.revenueCents;
    return Column(
      children: [
        for (final (i, p) in items.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: CaseritoSpacing.sm),
            child: Semantics(
              label:
                  'Puesto ${i + 1}: ${p.name}, ${formatQuantity(p.quantity)} '
                  '${p.unitShort}, vendido ${formatCents(p.revenueCents)}, '
                  'ganancia ${formatCents(p.profitCents)}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        child: Text(
                          '${i + 1}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        formatCents(p.revenueCents),
                        style: CaseritoTypography.money(context, 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const SizedBox(width: 24),
                      Expanded(
                        child: NeuWell(
                          radius: 5,
                          intensity: 0.5,
                          child: SizedBox(
                            height: 8,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: max == 0
                                  ? 0
                                  : (p.revenueCents / max).clamp(0.04, 1),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Cantidad y ganancia en su propia línea: cabe en cualquier
                  // ancho.
                  Padding(
                    padding: const EdgeInsets.only(left: 24, top: 2),
                    child: Text(
                      '${formatQuantity(p.quantity)} ${p.unitShort} · '
                      'gana ${formatCents(p.profitCents)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.items, required this.total});

  final List<(String, int)> items;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (items.isEmpty) {
      return Text(
        'Sin ventas en este periodo',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    return Column(
      children: [
        for (final (cat, cents) in items)
          Builder(
            builder: (context) {
              final tone = context.categories.of(cat);
              final pct = total == 0 ? 0.0 : cents / total * 100;
              return Padding(
                padding: const EdgeInsets.only(bottom: CaseritoSpacing.sm),
                child: Semantics(
                  label:
                      '$cat: ${formatCents(cents)}, ${pct.toStringAsFixed(0)} %',
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: tone.background,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          tone.icon,
                          size: 18,
                          color: tone.foreground,
                        ),
                      ),
                      const SizedBox(width: CaseritoSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    cat,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                ),
                                Text(
                                  '${formatCents(cents)} · ${pct.toStringAsFixed(0)} %',
                                  style: CaseritoTypography.money(context, 14),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: LinearProgressIndicator(
                                value: pct / 100,
                                minHeight: 8,
                                color: tone.foreground,
                                backgroundColor: tone.background,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
