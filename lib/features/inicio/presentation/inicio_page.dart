import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/fechas.dart';
import '../../../core/formatting/soles.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/router/destinations.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/tiendas.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../caja/domain/caja.dart';
import '../../caja/presentation/caja_controller.dart';
import '../../caja/presentation/caja_page.dart' show horaCorta;
import '../../fiados/presentation/fiados_controller.dart';
import '../domain/dashboard_summary.dart';
import 'grafico_semana.dart';
import 'dashboard_provider.dart';

/// Inicio (móvil) / Panel (escritorio): resumen del día en grilla bento.
class InicioPage extends ConsumerWidget {
  const InicioPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardProvider);
    final size = screenSizeOf(context);
    final now = DateTime.now();
    final theme = Theme.of(context);

    final header = PageHeader(
      subtitle: '${saludo(now)} · ${fechaLarga(now)}',
      title: size == ScreenSize.mobile
          ? 'Así va tu bodega'
          : 'Así va tu bodega hoy',
      leading: size == ScreenSize.mobile ? const CaseritoLogoSmall() : null,
      subtitleOnTop: size == ScreenSize.mobile,
      compact: size == ScreenSize.mobile,
      actions: [
        if (size == ScreenSize.mobile)
          IconButton(
            tooltip: 'Bloquear (pedir PIN)',
            onPressed: () => ref.read(sessionProvider.notifier).lock(),
            icon: Icon(
              Icons.lock_outline_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );

    if (summary == null) {
      return SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            Expanded(
              child: EmptyState(
                icon: Icons.point_of_sale_outlined,
                title: 'Registra tu primera venta',
                message:
                    'Aquí verás lo vendido, la ganancia y los productos que '
                    'necesitan atención.',
                actionLabel: 'Nueva venta',
                actionIcon: Icons.add_rounded,
                onAction: () => context.go(AppDestination.vender.path),
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(
          bottom: size == ScreenSize.mobile ? 120 : CaseritoSpacing.xl,
        ),
        children: [
          // Toldo de bodega: el motivo de marca, arriba de todo.
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: CaseritoSpacing.lg),
            child: AwningStrip(),
          ),
          header,
          // En la práctica ya lo dice la franja de arriba.
          if (summary.isFictitious && !ref.watch(isPracticeProvider))
            const Padding(
              padding: EdgeInsets.fromLTRB(
                CaseritoSpacing.lg,
                0,
                CaseritoSpacing.lg,
                CaseritoSpacing.sm,
              ),
              child: _FictitiousNote(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CaseritoSpacing.lg,
              CaseritoSpacing.sm,
              CaseritoSpacing.lg,
              0,
            ),
            // Columnas según el ancho real disponible (no el de la ventana):
            // así ninguna celda queda tan angosta que corte sus textos.
            child: LayoutBuilder(
              builder: (context, c) {
                final columns = bentoColumnsFor(c.maxWidth);
                return BentoGrid(
                  entranceGroup: 'inicio',
                  columns: columns,
                  // En el celular, filas algo más bajas: se ve más sin deslizar.
                  rowHeight: columns == 2 ? 104 : 116,
                  tiles: _tiles(
                    context,
                    summary,
                    columns,
                    ref.watch(receivableProvider),
                    ref.watch(cashPeriodProvider),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<BentoTile> _tiles(
    BuildContext context,
    DashboardSummary s,
    int columns,
    ({int totalCents, int debtors}) receivable,
    CashPeriod cash,
  ) {
    final wide = columns >= 6;
    final delta = s.salesDeltaPercent;
    return [
      BentoTile(
        cols: wide ? 3 : 2,
        rows: 2,
        child: KpiCard.hero(
          countUpCents: (s.soldToday * 100).round(),
          label: 'Vendido hoy',
          value: formatSoles(s.soldToday),
          delta: delta == null
              ? null
              : '${delta.abs().toStringAsFixed(0)}% vs ayer',
          deltaPositive: (delta ?? 0) >= 0,
          caption: s.salesCount == 1 ? '1 venta' : '${s.salesCount} ventas',
        ),
      ),
      BentoTile(
        child: KpiCard(
          label: 'Ganancia',
          value: formatSoles(s.profitToday),
          icon: Icons.savings_outlined,
          caption: 'margen ${s.marginPercent.toStringAsFixed(1)}%',
        ),
      ),
      BentoTile(
        child: KpiCard(
          label: 'Compras',
          value: formatSoles(s.expensesToday),
          icon: Icons.receipt_long_outlined,
          caption: 'pagadas hoy',
        ),
      ),
      BentoTile(
        child: KpiCard(
          label: 'Ticket promedio',
          value: formatSoles(s.averageTicket),
          icon: Icons.shopping_basket_outlined,
          caption: 'por venta',
        ),
      ),
      BentoTile(
        child: KpiCard(
          label: 'Por cobrar',
          value: formatCents(receivable.totalCents),
          icon: Icons.menu_book_outlined,
          caption:
              '${receivable.debtors} '
              '${receivable.debtors == 1 ? 'cliente debe' : 'clientes deben'}',
          onTap: () => context.go(AppDestination.fiados.path),
        ),
      ),
      BentoTile(
        cols: columns == 2 ? 2 : 1,
        child: KpiCard(
          label: 'En caja',
          value: formatCents(cash.expectedCents),
          icon: Icons.point_of_sale_outlined,
          caption: cash.lastClose == null
              ? 'Toca para cuadrar'
              : 'Cerraste a las ${horaCorta(cash.lastClose!.closedAt)}',
          onTap: () => context.push('/caja'),
        ),
      ),
      if (s.week.isNotEmpty)
        BentoTile(
          cols: wide ? 3 : 2,
          rows: 2,
          child: WeekSalesChart(days: s.week),
        ),
      BentoTile(cols: columns == 4 ? 4 : 2, child: const _QuickActions()),
      BentoTile(
        cols: wide ? 3 : 2,
        rows: 3,
        child: _AlertsTile(alerts: s.alerts),
      ),
      BentoTile(
        cols: wide ? 3 : 2,
        rows: 3,
        child: _TopProductsTile(products: s.topProducts),
      ),
    ];
  }
}

/// 2, 4 o 6 columnas según el ancho disponible para la grilla.
int bentoColumnsFor(double width) {
  const gap = CaseritoSpacing.md;
  if (width >= 6 * 200 + 5 * gap) return 6;
  if (width >= 4 * 170 + 3 * gap) return 4;
  return 2;
}

/// Logo pequeño para el encabezado del móvil.
class CaseritoLogoSmall extends StatelessWidget {
  const CaseritoLogoSmall({super.key});

  @override
  Widget build(BuildContext context) => const CaseritoLogo(size: 40);
}

class _FictitiousNote extends StatelessWidget {
  const _FictitiousNote();

  @override
  Widget build(BuildContext context) {
    final tone = context.statusColors.expiring;
    return Row(
      children: [
        Icon(Icons.science_outlined, size: 18, color: tone.foreground),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            'Modo desarrollo · datos ficticios',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: tone.foreground),
          ),
        ),
      ],
    );
  }
}

/// Celda con título para el bento.
class _TileFrame extends StatelessWidget {
  const _TileFrame({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NeuSurface(
      radius: CaseritoRadii.lg,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.titleMedium),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tones = context.categories.tones;
    // Cada atajo con su color: se reconocen sin leer. Vender usa el verde
    // de la marca (entra dinero).
    final actions = [
      (
        'Vender',
        Icons.add_shopping_cart_rounded,
        scheme.onSecondaryContainer,
        scheme.secondaryContainer,
        AppDestination.vender.path,
      ),
      (
        'Compra',
        Icons.local_shipping_outlined,
        tones[0].$1,
        tones[0].$2,
        AppDestination.compras.path,
      ),
      (
        'Producto',
        Icons.add_box_outlined,
        tones[2].$1,
        tones[2].$2,
        AppDestination.inventario.path,
      ),
      (
        'Reportes',
        Icons.insert_chart_outlined_rounded,
        tones[4].$1,
        tones[4].$2,
        AppDestination.reportes.path,
      ),
    ];
    return Row(
      children: [
        for (final (i, a) in actions.indexed) ...[
          if (i > 0) const SizedBox(width: CaseritoSpacing.sm),
          Expanded(
            child: NeuPressable(
              onPressed: () => context.go(a.$5),
              semanticLabel: a.$1,
              radius: CaseritoRadii.lg,
              // Llena toda la celda: tecla grande, fácil de tocar.
              minSize: const Size(double.infinity, double.infinity),
              child: ShrinkToFit(
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: a.$4,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(a.$2, color: a.$3, size: 24),
                    ),
                    const SizedBox(height: 6),
                    // Se achica un poco antes que cortarse ("Comp…").
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        a.$1,
                        maxLines: 1,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _AlertsTile extends StatelessWidget {
  const _AlertsTile({required this.alerts});

  final List<StockAlert> alerts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _TileFrame(
      title: 'Requiere atención',
      trailing: TextButton(
        onPressed: () => context.go(AppDestination.inventario.path),
        child: const Text('Ver todo'),
      ),
      child: alerts.isEmpty
          ? Center(
              child: Text(
                'Todo en orden',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          : Column(
              children: [
                for (final a in alerts.take(3))
                  Expanded(child: _AlertRow(alert: a)),
              ],
            ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});

  final StockAlert alert;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = context.statusColors.of(alert.status);
    final chip = StatusChip(status: alert.status, label: alert.statusLabel);
    final name = Text(
      alert.productName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleSmall,
    );
    final detail = Text(
      alert.detail,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );

    return Semantics(
      label:
          '${alert.productName}, ${alert.detail}, '
          '${alert.statusLabel ?? alert.status.label}',
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, c) {
          // Angosto (móvil): el chip baja debajo del nombre para que ni el
          // nombre ni el estado se corten. Ancho: chip a la derecha.
          final narrow = c.maxWidth < 420;
          return ShrinkToFit(
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                NeuWell(
                  shape: BoxShape.circle,
                  intensity: 0.6,
                  child: SizedBox.square(
                    dimension: 40,
                    child: Icon(
                      alert.status.icon,
                      color: tone.foreground,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: CaseritoSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      name,
                      if (narrow)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          // El chip se ve completo; si no cabe al lado, el
                          // detalle pasa a la línea siguiente.
                          child: Wrap(
                            spacing: CaseritoSpacing.xs,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [chip, detail],
                          ),
                        )
                      else
                        detail,
                    ],
                  ),
                ),
                if (!narrow) ...[
                  const SizedBox(width: CaseritoSpacing.xs),
                  chip,
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TopProductsTile extends StatelessWidget {
  const _TopProductsTile({required this.products});

  final List<TopProduct> products;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final max = products.isEmpty
        ? 1.0
        : products.map((p) => p.amount).reduce((a, b) => a > b ? a : b);
    return _TileFrame(
      title: 'Más vendidos hoy',
      child: Column(
        children: [
          for (final (i, p) in products.take(3).indexed)
            Expanded(
              child: Semantics(
                label:
                    'Puesto ${i + 1}: ${p.name}, ${p.quantityLabel}, '
                    '${formatSoles(p.amount)}',
                excludeSemantics: true,
                // Con letra grande se reduce en vez de desbordarse.
                child: ShrinkToFit(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${i + 1}',
                              style: theme.textTheme.titleLarge?.copyWith(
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
                            formatSoles(p.amount),
                            style: CaseritoTypography.money(context, 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const SizedBox(width: 28),
                          // Barra hundida con el avance en relieve.
                          Expanded(
                            child: NeuWell(
                              radius: 6,
                              intensity: 0.5,
                              child: SizedBox(
                                height: 10,
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: (p.amount / max).clamp(0.05, 1),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: scheme.primary,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: CaseritoSpacing.sm),
                          SizedBox(
                            width: 72,
                            child: Text(
                              p.quantityLabel,
                              textAlign: TextAlign.right,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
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
