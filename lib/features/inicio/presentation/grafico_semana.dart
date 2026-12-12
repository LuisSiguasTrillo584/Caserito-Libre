import 'package:flutter/material.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../reportes/domain/reportes.dart' show DayTotal;

const _dayInitials = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
const _dayNames = [
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

/// Ventas de los últimos 7 días en barras. Hoy va resaltado; al tocar una
/// barra se ve el monto de ese día arriba a la derecha.
class WeekSalesChart extends StatefulWidget {
  const WeekSalesChart({super.key, required this.days});

  /// En orden, el último es hoy.
  final List<DayTotal> days;

  @override
  State<WeekSalesChart> createState() => _WeekSalesChartState();
}

class _WeekSalesChartState extends State<WeekSalesChart> {
  late int _selected = widget.days.length - 1;

  @override
  void didUpdateWidget(WeekSalesChart old) {
    super.didUpdateWidget(old);
    if (_selected >= widget.days.length) _selected = widget.days.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = widget.days;
    final maxCents = days.fold<int>(
      0,
      (m, d) => d.revenueCents > m ? d.revenueCents : m,
    );
    final sel = days[_selected];
    final isToday = _selected == days.length - 1;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return NeuSurface(
      radius: CaseritoRadii.lg,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Últimos 7 días',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
              // Monto del día elegido (hoy, si no se tocó otro).
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: isToday
                              ? 'Hoy '
                              : '${_dayNames[sel.day.weekday - 1]} ',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        TextSpan(
                          text: formatCents(sel.revenueCents),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: _Bar(
                      day: days[i],
                      fraction: maxCents == 0
                          ? 0
                          : days[i].revenueCents / maxCents,
                      label: _dayInitials[days[i].day.weekday - 1],
                      semantics:
                          '${i == days.length - 1 ? 'Hoy' : _dayNames[days[i].day.weekday - 1]}: '
                          '${formatCents(days[i].revenueCents)}, '
                          '${days[i].count} ventas',
                      today: i == days.length - 1,
                      selected: i == _selected,
                      animate: !reduce,
                      onTap: () => setState(() => _selected = i),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.day,
    required this.fraction,
    required this.label,
    required this.semantics,
    required this.today,
    required this.selected,
    required this.animate,
    required this.onTap,
  });

  final DayTotal day;
  final double fraction;
  final String label;
  final String semantics;
  final bool today;
  final bool selected;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = today
        ? context.brand.positive
        : scheme.primary.withValues(alpha: selected ? 0.75 : 0.35);
    return Semantics(
      button: true,
      selected: selected,
      label: semantics,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) => Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: fraction),
                      duration: animate
                          ? const Duration(milliseconds: 450)
                          : Duration.zero,
                      curve: CaseritoMotion.out,
                      builder: (context, f, _) => Container(
                        width: double.infinity,
                        // Un mínimo visible para los días sin ventas.
                        height: (c.maxHeight * f).clamp(3.0, c.maxHeight),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(6),
                          border: selected && !today
                              ? Border.all(color: scheme.primary, width: 1.5)
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: today ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: today || selected ? FontWeight.w700 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
