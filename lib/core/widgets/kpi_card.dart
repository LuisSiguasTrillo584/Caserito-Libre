import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';
import 'motion/motion.dart';
import 'neu/neu_surface.dart';
import 'shrink_to_fit.dart';

/// Tarjeta de indicador (ventas del día, ganancia, gastos...).
///
/// - [KpiCard]: celda en relieve suave para grillas bento.
/// - [KpiCard.hero]: "pantalla de caja registradora": marco en relieve con
///   una pantalla azul marino hundida y un brillo de vidrio arriba.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.delta,
    this.deltaPositive = true,
    this.caption,
    this.onTap,
  }) : hero = false,
       countUpCents = null;

  const KpiCard.hero({
    super.key,
    required this.label,
    required this.value,
    this.countUpCents,
    this.delta,
    this.deltaPositive = true,
    this.caption,
    this.onTap,
  }) : hero = true,
       icon = null;

  final String label;
  final String value;
  final IconData? icon;

  /// Variación frente al periodo anterior, ya formateada ("12% vs ayer").
  final String? delta;
  final bool deltaPositive;

  /// Texto secundario (por ejemplo "Ganancia S/ 96.10").
  final String? caption;
  final VoidCallback? onTap;
  final bool hero;

  /// Si se indica (solo hero), el monto sube desde cero la primera vez.
  final int? countUpCents;

  String get _semantics =>
      '$label: $value${delta != null ? ', $delta' : ''}'
      '${caption != null ? ', $caption' : ''}';

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: onTap != null,
    label: _semantics,
    excludeSemantics: true,
    child: hero ? _buildHero(context) : _buildCard(context),
  );

  Widget _deltaRow(BuildContext context, Color color) {
    final arrow = deltaPositive
        ? Icons.arrow_upward_rounded
        : Icons.arrow_downward_rounded;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(arrow, size: 16, color: color),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            delta!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }

  Widget _tap(Widget child, double radius) => onTap == null
      ? child
      : Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(radius),
            child: child,
          ),
        );

  Widget _buildCard(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    return NeuSurface(
      radius: CaseritoRadii.lg,
      child: _tap(
        Padding(
          padding: const EdgeInsets.all(CaseritoSpacing.md),
          // Nunca se desborda: si no cabe (letra grande), se reduce.
          child: ShrinkToFit(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (icon != null) ...[
                      NeuWell(
                        shape: BoxShape.circle,
                        intensity: 0.6,
                        child: SizedBox.square(
                          dimension: 34,
                          child: Icon(icon, size: 18, color: scheme.primary),
                        ),
                      ),
                      const SizedBox(width: CaseritoSpacing.xs),
                    ],
                    Expanded(
                      child: _WholeWordsLabel(
                        label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: CaseritoSpacing.xs),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(value, style: theme.textTheme.headlineMedium),
                    ),
                    if (delta != null)
                      _deltaRow(
                        context,
                        deltaPositive ? brand.positive : brand.negative,
                      ),
                    if (caption != null)
                      Text(
                        caption!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        CaseritoRadii.lg,
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brand;
    final screen = brand.heroBackground;

    Widget pill(Widget child) => DecoratedBox(
      decoration: BoxDecoration(
        color: brand.heroRaised,
        borderRadius: BorderRadius.circular(CaseritoRadii.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: child,
      ),
    );

    // Marco en relieve (el cuerpo de la caja) con la pantalla hundida.
    return NeuSurface(
      radius: CaseritoRadii.xl + 4,
      level: 3,
      padding: const EdgeInsets.all(CaseritoSpacing.xs),
      child: _tap(
        ClipRRect(
          borderRadius: BorderRadius.circular(CaseritoRadii.xl - 2),
          child: CustomPaint(
            painter: InsetShadowPainter(
              color: screen,
              highlight: Colors.white.withValues(alpha: 0.06),
              shade: Colors.black.withValues(alpha: 0.55),
              radius: CaseritoRadii.xl - 2,
              intensity: 1.4,
            ),
            foregroundPainter: _GlassGlarePainter(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                CaseritoSpacing.lg,
                CaseritoSpacing.md,
                CaseritoSpacing.lg,
                CaseritoSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: brand.heroAccent,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: brand.heroAccent.withValues(alpha: 0.6),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: CaseritoSpacing.xs),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: brand.onHeroMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: countUpCents != null
                        ? CountUpCents(
                            cents: countUpCents!,
                            group: 'kpi-$label',
                            style: theme.textTheme.displayMedium?.copyWith(
                              color: brand.onHero,
                            ),
                          )
                        : Text(
                            value,
                            style: theme.textTheme.displayMedium?.copyWith(
                              color: brand.onHero,
                            ),
                          ),
                  ),
                  if (delta != null || caption != null)
                    Wrap(
                      spacing: CaseritoSpacing.xs,
                      runSpacing: CaseritoSpacing.xs,
                      children: [
                        if (delta != null)
                          pill(
                            _deltaRow(
                              context,
                              deltaPositive ? brand.heroAccent : brand.onHero,
                            ),
                          ),
                        if (caption != null)
                          pill(
                            Text(
                              caption!,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: brand.onHero,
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
        CaseritoRadii.xl - 2,
      ),
    );
  }
}

/// Brillo diagonal muy tenue, como el vidrio de una pantalla.
class _GlassGlarePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.62, 0)
      ..lineTo(size.width * 0.38, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.07),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_GlassGlarePainter old) => false;
}

/// Etiqueta de hasta 2 líneas que nunca parte una palabra ("Gananci / a"):
/// si la palabra más larga no cabe en el ancho, achica todo el texto.
class _WholeWordsLabel extends StatelessWidget {
  const _WholeWordsLabel(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final scaler = MediaQuery.textScalerOf(context);
        final resolved = DefaultTextStyle.of(context).style.merge(style);
        var widest = 0.0;
        for (final word in text.split(' ')) {
          final tp = TextPainter(
            text: TextSpan(text: word, style: resolved),
            textDirection: Directionality.of(context),
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          if (tp.width > widest) widest = tp.width;
          tp.dispose();
        }
        final label = Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
        if (!c.hasBoundedWidth || widest <= c.maxWidth) return label;
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(text, maxLines: 1, style: style),
        );
      },
    );
  }
}
