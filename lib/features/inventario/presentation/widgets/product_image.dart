import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/producto.dart';
import '../../../../core/theme/caserito_theme.dart';

/// Ilustración a línea de un tipo de producto (estilo dibujo de catálogo),
/// con un relleno suave del color de su categoría. Dibujada en código:
/// propia, sin licencias de terceros y sin fondo.
class ProductArtwork extends StatelessWidget {
  const ProductArtwork({
    super.key,
    required this.art,
    this.category,
    this.size = 64,
  });

  final ProductArt art;
  final String? category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = context.categories.of(category);
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _ArtPainter(
            art: art,
            line: scheme.onSurface.withValues(alpha: 0.85),
            fill: tone.background,
            accent: tone.foreground,
          ),
        ),
      ),
    );
  }
}

/// Imagen de un producto: su foto (si la tiene) o su ilustración, dentro de
/// un círculo con anillo fino, como una tarjeta de tienda fina.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.type,
    this.size = 64,
    this.ring = true,
  });

  final ProductType type;
  final double size;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final depth = context.depth;
    final brand = context.brand;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final path = type.imagePath;
    final hasPhoto = path != null && File(path).existsSync();

    final inner = ClipOval(
      child: hasPhoto
          ? Image.file(
              File(path),
              fit: BoxFit.cover,
              width: size,
              height: size,
              cacheWidth: (size * 3).round(),
              semanticLabel: 'Foto de ${type.name}',
              errorBuilder: (_, _, _) => _artFallback(context),
            )
          : _artFallback(context),
    );

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Color.lerp(depth.base, Colors.white, dark ? 0.10 : 0.55),
          border: ring
              ? Border.all(
                  color: brand.warm.withValues(alpha: 0.55),
                  width: size >= 120 ? 2.5 : 1.5,
                )
              : null,
          boxShadow: [
            BoxShadow(
              color: depth.shade,
              blurRadius: size * 0.12,
              offset: Offset(size * 0.03, size * 0.05),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(ring ? (size >= 120 ? 6 : 3) : 0),
          child: inner,
        ),
      ),
    );
  }

  Widget _artFallback(BuildContext context) => ColoredBox(
    color: Color.lerp(
      context.depth.base,
      Colors.white,
      // De noche, un fondo oscuro: el casi blanco se veía gris.
      Theme.of(context).brightness == Brightness.dark ? 0.08 : 0.7,
    )!,
    child: Center(
      child: ProductArtwork(
        art: type.effectiveArt,
        category: type.category,
        size: size * 0.72,
      ),
    ),
  );
}

class _ArtPainter extends CustomPainter {
  _ArtPainter({
    required this.art,
    required this.line,
    required this.fill,
    required this.accent,
  });

  final ProductArt art;
  final Color line;
  final Color fill;
  final Color accent;

  late Paint _stroke;
  late Paint _fill;
  late Paint _white;
  late Paint _accent;

  @override
  void paint(Canvas canvas, Size size) {
    // Todo se dibuja en una grilla de 100 x 100.
    final s = size.shortestSide / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);
    _stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    _fill = Paint()..color = fill;
    _white = Paint()..color = Colors.white.withValues(alpha: 0.9);
    _accent = Paint()..color = accent;

    switch (art) {
      case ProductArt.huevos:
        _eggs(canvas);
      case ProductArt.botella:
        _bottle(canvas);
      case ProductArt.saco:
        _sack(canvas);
      case ProductArt.pan:
        _bread(canvas);
      case ProductArt.caja:
        _carton(canvas);
      case ProductArt.lata:
        _can(canvas);
      case ProductArt.paquete:
        _pack(canvas);
      case ProductArt.frasco:
        _jar(canvas);
      case ProductArt.generico:
        _bag(canvas);
    }
    canvas.restore();
  }

  void _shape(Canvas c, Path p, {Paint? fill}) {
    c.drawPath(p, fill ?? _fill);
    c.drawPath(p, _stroke);
  }

  void _highlight(Canvas c, Offset at, double w, double h) =>
      c.drawOval(Rect.fromCenter(center: at, width: w, height: h), _white);

  void _eggs(Canvas c) {
    // Tapa abierta atrás.
    _shape(
      c,
      Path()
        ..moveTo(22, 46)
        ..lineTo(30, 22)
        ..lineTo(84, 22)
        ..lineTo(80, 46)
        ..close(),
      fill: Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
    // Huevos.
    for (final (x, y) in [(32.0, 50.0), (50.0, 48.0), (68.0, 50.0)]) {
      final egg = Rect.fromCenter(center: Offset(x, y), width: 17, height: 22);
      c.drawOval(egg, Paint()..color = const Color(0xFFF3D3B0));
      c.drawOval(egg, _stroke);
      _highlight(c, Offset(x - 3, y - 5), 4, 6);
    }
    // Bandeja.
    _shape(
      c,
      Path()
        ..moveTo(12, 56)
        ..lineTo(88, 56)
        ..lineTo(82, 78)
        ..lineTo(18, 78)
        ..close(),
    );
    for (final x in [30.0, 50.0, 70.0]) {
      c.drawLine(Offset(x, 58), Offset(x, 76), _stroke);
    }
  }

  void _bottle(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(42, 14)
        ..lineTo(58, 14)
        ..lineTo(58, 28)
        ..quadraticBezierTo(70, 34, 70, 46)
        ..lineTo(70, 82)
        ..quadraticBezierTo(70, 88, 64, 88)
        ..lineTo(36, 88)
        ..quadraticBezierTo(30, 88, 30, 82)
        ..lineTo(30, 46)
        ..quadraticBezierTo(30, 34, 42, 28)
        ..close(),
    );
    c.drawRRect(
      RRect.fromLTRBR(40, 8, 60, 16, const Radius.circular(2)),
      _accent,
    );
    c.drawRect(const Rect.fromLTRB(30, 54, 70, 72), _accent);
    c.drawRect(const Rect.fromLTRB(30, 54, 70, 72), _stroke);
    _highlight(c, const Offset(38, 46), 4, 12);
  }

  void _sack(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(34, 24)
        ..quadraticBezierTo(50, 30, 66, 24)
        ..quadraticBezierTo(80, 50, 76, 86)
        ..lineTo(24, 86)
        ..quadraticBezierTo(20, 50, 34, 24)
        ..close(),
    );
    // Amarre.
    c.drawLine(const Offset(38, 26), const Offset(62, 26), _stroke);
    _shape(
      c,
      Path()
        ..moveTo(40, 25)
        ..lineTo(34, 12)
        ..lineTo(46, 18)
        ..lineTo(50, 10)
        ..lineTo(54, 18)
        ..lineTo(66, 12)
        ..lineTo(60, 25),
      fill: Paint()..color = fill,
    );
    c.drawRRect(
      RRect.fromLTRBR(34, 50, 66, 70, const Radius.circular(4)),
      _accent,
    );
    _highlight(c, const Offset(32, 50), 4, 14);
  }

  void _bread(Canvas c) {
    final loaf = Path()
      ..moveTo(14, 64)
      ..quadraticBezierTo(14, 36, 50, 34)
      ..quadraticBezierTo(86, 36, 86, 64)
      ..quadraticBezierTo(86, 72, 76, 72)
      ..lineTo(24, 72)
      ..quadraticBezierTo(14, 72, 14, 64)
      ..close();
    _shape(c, loaf, fill: Paint()..color = const Color(0xFFE9B97A));
    for (final x in [32.0, 48.0, 64.0]) {
      c.drawLine(Offset(x - 5, 52), Offset(x + 5, 44), _stroke);
    }
    _highlight(c, const Offset(30, 46), 10, 4);
  }

  void _carton(Canvas c) {
    // Caja con techo a dos aguas (como un envase de leche).
    _shape(
      c,
      Path()
        ..moveTo(30, 34)
        ..lineTo(42, 18)
        ..lineTo(70, 18)
        ..lineTo(70, 88)
        ..lineTo(30, 88)
        ..close(),
    );
    c.drawLine(const Offset(30, 34), const Offset(58, 34), _stroke);
    c.drawLine(const Offset(58, 34), const Offset(70, 18), _stroke);
    c.drawLine(const Offset(58, 34), const Offset(58, 88), _stroke);
    c.drawRect(const Rect.fromLTRB(34, 50, 55, 70), _accent);
    _highlight(c, const Offset(36, 42), 4, 8);
  }

  void _can(Canvas c) {
    final body = Path()
      ..moveTo(30, 26)
      ..lineTo(30, 80)
      ..arcToPoint(
        const Offset(70, 80),
        radius: const Radius.elliptical(20, 7),
        clockwise: false,
      )
      ..lineTo(70, 26)
      ..close();
    _shape(c, body);
    c.drawRect(const Rect.fromLTRB(30, 42, 70, 64), _accent);
    c.drawLine(const Offset(30, 42), const Offset(70, 42), _stroke);
    c.drawLine(const Offset(30, 64), const Offset(70, 64), _stroke);
    final top = Rect.fromCenter(
      center: const Offset(50, 26),
      width: 40,
      height: 14,
    );
    c.drawOval(top, Paint()..color = Colors.white);
    c.drawOval(top, _stroke);
    _highlight(c, const Offset(37, 54), 4, 14);
  }

  void _pack(Canvas c) {
    _shape(
      c,
      Path()
        ..addRRect(RRect.fromLTRBR(22, 20, 78, 86, const Radius.circular(6))),
    );
    // Ventana que deja ver los fideos.
    final win = RRect.fromLTRBR(32, 34, 68, 66, const Radius.circular(10));
    c.drawRRect(win, Paint()..color = const Color(0xFFF2D49B));
    c.drawRRect(win, _stroke);
    for (var x = 38.0; x <= 62; x += 6) {
      c.drawLine(Offset(x, 38), Offset(x, 62), _stroke..strokeWidth = 2);
    }
    _stroke.strokeWidth = 3;
    c.drawRect(const Rect.fromLTRB(22, 72, 78, 80), _accent);
  }

  void _jar(Canvas c) {
    _shape(
      c,
      Path()
        ..addRRect(RRect.fromLTRBR(26, 30, 74, 88, const Radius.circular(14))),
    );
    c.drawRRect(
      RRect.fromLTRBR(30, 16, 70, 30, const Radius.circular(4)),
      _accent,
    );
    c.drawRRect(
      RRect.fromLTRBR(30, 16, 70, 30, const Radius.circular(4)),
      _stroke,
    );
    c.drawRRect(
      RRect.fromLTRBR(34, 48, 66, 70, const Radius.circular(6)),
      Paint()..color = Colors.white.withValues(alpha: 0.75),
    );
    _highlight(c, const Offset(34, 44), 4, 14);
  }

  void _bag(Canvas c) {
    _shape(
      c,
      Path()
        ..moveTo(22, 36)
        ..lineTo(78, 36)
        ..lineTo(74, 88)
        ..lineTo(26, 88)
        ..close(),
    );
    final handle = Path()
      ..moveTo(38, 40)
      ..quadraticBezierTo(38, 18, 50, 18)
      ..quadraticBezierTo(62, 18, 62, 40);
    c.drawPath(handle, _stroke);
    c.drawCircle(const Offset(50, 62), 7, _accent);
  }

  @override
  bool shouldRepaint(_ArtPainter old) =>
      old.art != art || old.line != line || old.fill != fill;
}
