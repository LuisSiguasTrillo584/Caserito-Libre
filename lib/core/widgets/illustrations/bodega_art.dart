import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/caserito_theme.dart';

/// Toldo a rayas con borde ondulado: el motivo de marca de Caserito, como el
/// toldo de cualquier bodega de barrio. Decorativo (sin semántica).
class AwningStrip extends StatelessWidget {
  const AwningStrip({super.key, this.height = 26, this.stripeWidth = 28});

  final double height;
  final double stripeWidth;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final depth = context.depth;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _AwningPainter(
            stripeA: brand.warm,
            stripeB: Color.lerp(depth.base, Colors.white, 0.6)!,
            shadow: depth.shade,
            stripeWidth: stripeWidth,
          ),
        ),
      ),
    );
  }
}

class _AwningPainter extends CustomPainter {
  _AwningPainter({
    required this.stripeA,
    required this.stripeB,
    required this.shadow,
    required this.stripeWidth,
  });

  final Color stripeA;
  final Color stripeB;
  final Color shadow;
  final double stripeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = stripeWidth;
    final scallop = size.height * 0.32;
    final body = size.height - scallop;

    // Silueta: banda recta arriba, ondas (una por raya) abajo.
    final path = Path()..moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, body);
    var x = size.width;
    while (x > 0) {
      final next = math.max(0.0, x - w);
      path.quadraticBezierTo((x + next) / 2, body + scallop * 2, next, body);
      x = next;
    }
    path.close();

    canvas.drawShadow(path, shadow, 3, false);
    canvas.save();
    canvas.clipPath(path);
    var i = 0;
    for (double sx = 0; sx < size.width; sx += w) {
      canvas.drawRect(
        Rect.fromLTWH(sx, 0, w, size.height),
        Paint()..color = i.isEven ? stripeA : stripeB,
      );
      i++;
    }
    // Sombreado de tela: más oscuro abajo, como una lona curvada.
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.18),
            Colors.black.withValues(alpha: 0.10),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_AwningPainter old) =>
      old.stripeA != stripeA ||
      old.stripeB != stripeB ||
      old.shadow != shadow ||
      old.stripeWidth != stripeWidth;
}

/// Fachada de una bodega: toldo, estantes con productos de colores y el
/// mostrador. Ilustración propia (dibujada en código, sin licencias de
/// terceros) para la pantalla de acceso y los estados vacíos grandes.
class BodegaIllustration extends StatelessWidget {
  const BodegaIllustration({super.key, this.height = 180});

  final double height;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final depth = context.depth;
    final cats = context.categories;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: AspectRatio(
          aspectRatio: 1.25,
          child: CustomPaint(
            painter: _BodegaPainter(
              wall: Color.lerp(depth.base, Colors.white, 0.45)!,
              wallShade: depth.shade,
              interior: brand.heroBackground,
              awning: brand.warm,
              awningLight: Color.lerp(depth.base, Colors.white, 0.7)!,
              counter: brand.warmText,
              goods: [for (final t in cats.tones) t.$1],
              goodsLight: [for (final t in cats.tones) t.$2],
              accent: brand.heroAccent,
            ),
          ),
        ),
      ),
    );
  }
}

class _BodegaPainter extends CustomPainter {
  _BodegaPainter({
    required this.wall,
    required this.wallShade,
    required this.interior,
    required this.awning,
    required this.awningLight,
    required this.counter,
    required this.goods,
    required this.goodsLight,
    required this.accent,
  });

  final Color wall;
  final Color wallShade;
  final Color interior;
  final Color awning;
  final Color awningLight;
  final Color counter;
  final List<Color> goods;
  final List<Color> goodsLight;
  final Color accent;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    final h = s.height;
    RRect rr(double l, double t, double r, double b, double rad) =>
        RRect.fromLTRBR(l, t, r, b, Radius.circular(rad));

    // Fachada con sombra suave (relieve).
    final facade = rr(w * 0.06, h * 0.16, w * 0.94, h * 0.98, w * 0.04);
    canvas.drawRRect(
      facade.shift(const Offset(4, 6)),
      Paint()
        ..color = wallShade
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawRRect(facade, Paint()..color = wall);

    // Interior oscuro (la puerta abierta de la tienda).
    final opening = rr(w * 0.14, h * 0.34, w * 0.86, h * 0.9, w * 0.025);
    canvas.drawRRect(opening, Paint()..color = interior);

    // Estantes con productos.
    final shelfPaint = Paint()..color = Colors.white.withValues(alpha: 0.16);
    final rnd = math.Random(7);
    for (var row = 0; row < 2; row++) {
      final shelfY = h * (0.52 + row * 0.17);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.17, shelfY, w * 0.66, h * 0.012),
        shelfPaint,
      );
      var x = w * 0.19;
      var k = row * 3;
      while (x < w * 0.8) {
        final c = k % goods.length;
        final itemW = w * (0.045 + rnd.nextDouble() * 0.03);
        final itemH = h * (0.07 + rnd.nextDouble() * 0.05);
        final isJar = rnd.nextBool();
        final r = Rect.fromLTWH(x, shelfY - itemH, itemW, itemH);
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, Radius.circular(isJar ? itemW / 2.5 : 3)),
          Paint()..color = isJar ? goodsLight[c] : goods[c],
        );
        if (isJar) {
          // Tapa del frasco.
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                x + itemW * 0.15,
                r.top - h * 0.015,
                itemW * 0.7,
                h * 0.02,
              ),
              const Radius.circular(2),
            ),
            Paint()..color = goods[c],
          );
        }
        x += itemW + w * 0.015;
        k++;
      }
    }

    // Mostrador de madera.
    final counterRect = rr(w * 0.1, h * 0.78, w * 0.9, h * 0.96, w * 0.02);
    canvas.drawRRect(counterRect, Paint()..color = counter);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.1, h * 0.78, w * 0.8, h * 0.025),
      Paint()..color = Colors.white.withValues(alpha: 0.18),
    );

    // Moneda menta sobre el mostrador (el dinero que entra).
    canvas.drawCircle(
      Offset(w * 0.74, h * 0.755),
      w * 0.03,
      Paint()..color = accent,
    );

    // Toldo a rayas con ondas.
    final top = h * 0.08;
    final bottom = h * 0.3;
    final stripes = 9;
    final sw = (w * 0.96 - w * 0.04) / stripes;
    final awningPath = Path()
      ..moveTo(w * 0.04, top)
      ..lineTo(w * 0.96, top)
      ..lineTo(w * 0.96, bottom);
    var x = w * 0.96;
    for (var i = 0; i < stripes; i++) {
      final next = x - sw;
      awningPath.quadraticBezierTo(
        (x + next) / 2,
        bottom + h * 0.07,
        next,
        bottom,
      );
      x = next;
    }
    awningPath.close();
    canvas.drawShadow(awningPath, wallShade, 6, false);
    canvas.save();
    canvas.clipPath(awningPath);
    for (var i = 0; i < stripes; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.04 + i * sw, top, sw, h * 0.4),
        Paint()..color = i.isEven ? awning : awningLight,
      );
    }
    canvas.drawRect(
      Rect.fromLTWH(0, top, w, h * 0.4),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white.withValues(alpha: 0.2),
            Colors.black.withValues(alpha: 0.12),
          ],
        ).createShader(Rect.fromLTWH(0, top, w, h * 0.3)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BodegaPainter old) =>
      old.wall != wall || old.interior != interior || old.awning != awning;
}
