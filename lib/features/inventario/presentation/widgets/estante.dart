import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../acceso/presentation/session_controller.dart';
import '../../../compras/domain/compra.dart';
import '../../../compras/presentation/compras_controller.dart';
import '../../domain/producto.dart';
import 'product_image.dart';

const _nbsp = '\u00A0';

/// Une cada número con su unidad ("5 kg", "625 ml") para que nunca queden en
/// renglones distintos.
String joinUnits(String text) => text.replaceAllMapped(
  RegExp(r'(\d) (?=\p{L})', unicode: true),
  (m) => '${m[1]}$_nbsp',
);

/// Tono crema según cuánto queda. Nulo si hay suficiente.
extension ShelfTone on CaseritoShelf {
  StatusTone? toneOf(StockLevel level) => switch (level) {
    StockLevel.ok => null,
    StockLevel.low => low,
    StockLevel.critical => critical,
  };
}

/// Nombre de una presentación, listo para mostrar.
String presentationLabel(Presentation p) =>
    p.label.isEmpty ? 'Unidad' : joinUnits(p.label);

/// Lo que queda: "10 unid.", "≈ 48 kg (± 1 kg)" o "Agotado".
String stockQuantityText(Presentation p, {double tolerance = 0}) {
  if (p.stock <= 0) return 'Agotado';
  final u = p.unit.short;
  final q = '${formatQuantity(p.stock)}$_nbsp$u';
  return tolerance > 0
      ? '≈$_nbsp$q (±$_nbsp${formatQuantity(tolerance)}$_nbsp$u)'
      : q;
}

/// Cuándo vence, con palabras amables.
String expiryText(DateTime expiry, DateTime now) {
  final days = DateTime.utc(
    expiry.year,
    expiry.month,
    expiry.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  if (days < 0) return 'Ya pasó su fecha';
  if (days == 0) return 'Vence hoy';
  if (days == 1) return 'Vence mañana';
  return 'Vence en $days${_nbsp}días';
}

/// Qué tan lleno se dibuja el envase (0 a 1). Lleno es tres veces el stock
/// mínimo, así que el mínimo queda siempre a un tercio. Nulo si el producto
/// no tiene mínimo: sin esa referencia no se puede dibujar un nivel.
double? fillLevel(Presentation p) {
  if (p.stock <= 0) return 0;
  if (p.minStock <= 0) return null;
  return (p.stock / (p.minStock * 3)).clamp(0.06, 1.0);
}

/// Etiqueta corta de estado. Siempre lleva palabra e ícono, nunca solo color.
class ShelfTag extends StatelessWidget {
  const ShelfTag({
    super.key,
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
  });

  /// Según cuánto queda. Nulo si hay suficiente.
  static ShelfTag? forStock(BuildContext context, Presentation p) {
    final tone = context.shelf.toneOf(p.stockLevel);
    if (tone == null) return null;
    return ShelfTag(
      label: p.stock <= 0
          ? 'Agotado'
          : p.stockLevel == StockLevel.critical
          ? 'Por agotarse'
          : 'Queda poco',
      icon: Icons.arrow_downward_rounded,
      foreground: tone.foreground,
      background: tone.background,
    );
  }

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(CaseritoRadii.sm),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Envase que se vacía según lo que queda. La rayita marca el stock mínimo.
class StockJar extends StatelessWidget {
  const StockJar({
    super.key,
    required this.art,
    required this.presentation,
    this.height = 84,
  });

  final ProductArt art;
  final Presentation presentation;
  final double height;

  /// Huevos y pan no son envases: se muestran con su dibujo de siempre.
  static bool canShowLevel(ProductArt art) =>
      art != ProductArt.huevos && art != ProductArt.pan;

  @override
  Widget build(BuildContext context) {
    final shelf = context.shelf;
    return ExcludeSemantics(
      child: SizedBox(
        width: height * 0.6,
        height: height,
        child: CustomPaint(
          painter: _JarPainter(
            art: art,
            level: fillLevel(presentation),
            line: shelf.outline,
            glass: shelf.glass,
            content: switch (presentation.stockLevel) {
              StockLevel.ok => shelf.content,
              StockLevel.low => shelf.contentLow,
              StockLevel.critical => shelf.contentCritical,
            },
          ),
        ),
      ),
    );
  }
}

class _JarPainter extends CustomPainter {
  const _JarPainter({
    required this.art,
    required this.level,
    required this.line,
    required this.glass,
    required this.content,
  });

  final ProductArt art;
  final double? level;
  final Color line;
  final Color glass;
  final Color content;

  // Grilla de 60 x 100, con la base en y = 98.
  Path get _outline => switch (art) {
    ProductArt.botella =>
      Path()
        ..moveTo(22, 4)
        ..lineTo(38, 4)
        ..lineTo(38, 20)
        ..quadraticBezierTo(50, 27, 50, 40)
        ..lineTo(50, 92)
        ..quadraticBezierTo(50, 98, 44, 98)
        ..lineTo(16, 98)
        ..quadraticBezierTo(10, 98, 10, 92)
        ..lineTo(10, 40)
        ..quadraticBezierTo(10, 27, 22, 20)
        ..close(),
    ProductArt.saco =>
      Path()
        ..moveTo(14, 14)
        ..quadraticBezierTo(30, 22, 46, 14)
        ..lineTo(42, 26)
        ..quadraticBezierTo(58, 42, 56, 72)
        ..quadraticBezierTo(56, 98, 48, 98)
        ..lineTo(12, 98)
        ..quadraticBezierTo(4, 98, 4, 72)
        ..quadraticBezierTo(2, 42, 18, 26)
        ..close(),
    ProductArt.lata =>
      Path()
        ..moveTo(9, 30)
        ..quadraticBezierTo(30, 22, 51, 30)
        ..lineTo(51, 94)
        ..quadraticBezierTo(30, 101, 9, 94)
        ..close(),
    ProductArt.frasco =>
      Path()
        ..moveTo(16, 18)
        ..lineTo(44, 18)
        ..lineTo(44, 28)
        ..quadraticBezierTo(53, 31, 53, 42)
        ..lineTo(53, 88)
        ..quadraticBezierTo(53, 98, 43, 98)
        ..lineTo(17, 98)
        ..quadraticBezierTo(7, 98, 7, 88)
        ..lineTo(7, 42)
        ..quadraticBezierTo(7, 31, 16, 28)
        ..close(),
    ProductArt.caja =>
      Path()
        ..moveTo(9, 34)
        ..lineTo(18, 18)
        ..lineTo(42, 18)
        ..lineTo(51, 34)
        ..lineTo(51, 98)
        ..lineTo(9, 98)
        ..close(),
    _ =>
      Path()
        ..addRRect(RRect.fromLTRBR(8, 20, 52, 98, const Radius.circular(7))),
  };

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 60, size.height / 100);
    final shape = _outline;
    final box = shape.getBounds();
    canvas.drawPath(shape, Paint()..color = glass);

    canvas.save();
    canvas.clipPath(shape);
    final l = level;
    if (l == null) {
      // Sin stock mínimo no hay referencia: tono parejo, sin nivel ni rayita.
      canvas.drawPath(shape, Paint()..color = content.withValues(alpha: 0.35));
    } else {
      if (l > 0) {
        final y = box.bottom - box.height * 0.92 * l;
        canvas.drawPath(
          Path()
            ..moveTo(0, y)
            ..quadraticBezierTo(15, y - 4, 30, y)
            ..quadraticBezierTo(45, y + 4, 60, y)
            ..lineTo(60, 100)
            ..lineTo(0, 100)
            ..close(),
          Paint()..color = content,
        );
      }
      final mark = box.bottom - box.height * 0.92 / 3;
      canvas.drawLine(
        Offset(box.left, mark),
        Offset(box.left + 11, mark),
        Paint()
          ..color = line
          ..strokeWidth = 2.5,
      );
    }
    canvas.restore();

    canvas.drawPath(
      shape,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_JarPainter old) =>
      old.art != art ||
      old.level != level ||
      old.line != line ||
      old.glass != glass ||
      old.content != content;
}

/// Los productos en renglones: nombre y lo que queda de cada presentación.
class ProductList extends StatelessWidget {
  const ProductList({super.key, required this.items});

  final List<ProductType> items;

  @override
  Widget build(BuildContext context) => NeuSurface(
    level: 1,
    radius: CaseritoRadii.lg,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, t) in items.indexed) ...[
          if (i > 0)
            Divider(
              height: 1,
              indent: CaseritoSpacing.md,
              endIndent: CaseritoSpacing.md,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          _ProductLine(type: t),
        ],
      ],
    ),
  );
}

class _ProductLine extends ConsumerWidget {
  const _ProductLine({required this.type});

  final ProductType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shelf = context.shelf;
    final now = ref.watch(clockProvider)();
    final lots = ref.watch(lotsProvider);

    // La etiqueta de estado sale de la presentación que más urge.
    final urgent = type.presentations
        .where((p) => p.stockLevel == type.stockLevel)
        .firstOrNull;
    final expiring =
        type.presentations
            .where((p) => type.statusOf(p, now) == StockStatus.expiring)
            .toList()
          ..sort((a, b) => a.nearestExpiry!.compareTo(b.nearestExpiry!));
    final tag = urgent == null ? null : ShelfTag.forStock(context, urgent);
    final expiry = expiring.isEmpty
        ? null
        : expiryText(expiring.first.nearestExpiry!, now);

    String stock(Presentation p) =>
        stockQuantityText(p, tolerance: openTolerance(lots, p.id));

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: [
        type.displayName,
        for (final p in type.presentations)
          '${presentationLabel(p)}, stock: ${stock(p)}',
        ?tag?.label,
        ?expiry,
      ].join(', '),
      onTap: () => context.go('/inventario/${type.id}'),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => context.go('/inventario/${type.id}'),
          borderRadius: BorderRadius.circular(CaseritoRadii.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CaseritoSpacing.md,
              vertical: CaseritoSpacing.sm,
            ),
            child: Row(
              children: [
                // Solo si ella le puso foto: ayuda a reconocerlo.
                if (type.imagePath != null) ...[
                  ProductImage(type: type, size: 44),
                  const SizedBox(width: CaseritoSpacing.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        type.displayName,
                        style: CaseritoTypography.serif(18)
                            .copyWith(color: scheme.onSurface),
                      ),
                      const SizedBox(height: 2),
                      for (final p in type.presentations)
                        // Si no entran juntos, la cantidad baja entera al
                        // siguiente renglón: nada se achica ni se parte.
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: CaseritoSpacing.xs,
                          children: [
                            Text(
                              presentationLabel(p),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              stock(p),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color:
                                    shelf.toneOf(p.stockLevel)?.foreground ??
                                    scheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      if (tag != null || expiry != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Wrap(
                            spacing: CaseritoSpacing.xs,
                            runSpacing: 4,
                            children: [
                              ?tag,
                              if (expiry != null)
                                ShelfTag(
                                  label: expiry,
                                  icon: Icons.schedule_rounded,
                                  foreground: shelf.low.foreground,
                                  background: shelf.low.background,
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: CaseritoSpacing.xs),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
