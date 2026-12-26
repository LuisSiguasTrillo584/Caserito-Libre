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
