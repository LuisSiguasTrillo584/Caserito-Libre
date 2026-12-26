import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Qué hace la tiendita al aparecer.
enum TienditaMotion {
  /// Quieta y abierta.
  none,

  /// Baja el toldo, prende la luz y abre la puerta.
  opening,

  /// Cierra la puerta, apaga la luz y recoge el toldo (al cerrar la caja).
  closing,

  /// Quieta y cerrada.
  closed,
}

/// La tiendita del ícono de Caserito, dibujada en partes que se mueven.
/// Es un adorno: nunca hace esperar ni tapa nada. Con "quitar animaciones"
/// en el celular, aparece ya abierta (o ya cerrada).
class Tiendita extends StatefulWidget {
  const Tiendita({
    super.key,
    this.height = 132,
    this.motion = TienditaMotion.none,
    this.ground,
  });

  final double height;
  final TienditaMotion motion;

  /// Color de la línea del piso (nulo = el del tema).
  final Color? ground;

  @override
  State<Tiendita> createState() => _TienditaState();
}

class _TienditaState extends State<Tiendita>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void initState() {
    super.initState();
    if (widget.motion case TienditaMotion.none || TienditaMotion.closed) {
      return;
    }
    _c = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.motion == TienditaMotion.opening ? 1250 : 700,
      ),
    )..forward();
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final ground =
        widget.ground ?? Theme.of(context).colorScheme.onSurfaceVariant;
    return ExcludeSemantics(
      child: SizedBox(
        height: widget.height,
        child: Center(
          child: AspectRatio(
            aspectRatio: TienditaPainter.box.width / TienditaPainter.box.height,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: TienditaPainter(
                  progress: still ? null : _c,
                  motion: widget.motion,
                  ground: ground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TienditaPainter extends CustomPainter {
  TienditaPainter({
    required this.progress,
    required this.motion,
    required this.ground,
  }) : super(repaint: progress);

  /// Avance de 0 a 1; nulo = ya terminó.
  final Animation<double>? progress;
  final TienditaMotion motion;
  final Color ground;

  /// Zona del dibujo del ícono (1024 × 1024) que se muestra.
  static const box = Rect.fromLTWH(140, 160, 744, 670);

  static const _line = Color(0xFF4A3728);
  static const _cream = Color(0xFFF8F1E3);
  static const _coral = Color(0xFFE8A088);
  static const _coralDark = Color(0xFFDF7F60);
  static const _glass = Color(0xFFBFDDE6);

  static const _top = [258, 318, 374, 421, 482, 542, 601, 653, 710, 768];
  static const _bottom = [218, 287, 353, 411, 480, 546, 613, 672, 739, 807];

  static const _out = Cubic(0.23, 1, 0.32, 1);
  static const _inOut = Cubic(0.77, 0, 0.175, 1);

  @override
  void paint(Canvas canvas, Size size) {
    final closing =
        motion == TienditaMotion.closing || motion == TienditaMotion.closed;
    final t = progress?.value ?? 1;
    double step(double from, double to, Curve curve) =>
        curve.transform(((t - from) / (to - from)).clamp(0.0, 1.0));

    // 1 = abierta, 0 = cerrada. El toldo primero, luego la luz y la puerta;
    // al cerrar, al revés.
    final double awning, light, door;
    if (closing) {
      door = 1 - step(0.12, 0.5, _inOut);
      light = 1 - step(0.4, 0.68, Curves.ease);
      awning = 1 - step(0.5, 1, _out);
    } else {
      awning = step(0.12, 0.52, _out);
      light = step(0.46, 0.68, Curves.ease);
      door = step(0.52, 0.86, _inOut);
    }

    canvas
      ..save()
      ..scale(size.width / box.width, size.height / box.height)
      ..translate(-box.left, -box.top);

    final stroke = Paint()
      ..color = _line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final thin = Paint.from(stroke)..strokeWidth = 5;
    Paint fill(Color c, [double alpha = 1]) =>
        Paint()..color = c.withValues(alpha: alpha);
    RRect rr(double x, double y, double w, double h, [double r = 0]) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));
    void piece(RRect r, Color c, [Paint? line]) => canvas
      ..drawRRect(r, fill(c))
      ..drawRRect(r, line ?? stroke);
    void shape(Path p, Color c, [Paint? line]) => canvas
      ..drawPath(p, fill(c))
      ..drawPath(p, line ?? stroke);

    // Pared y zócalo.
    piece(rr(255, 340, 515, 476), _cream);
    canvas
      ..drawRRect(rr(258, 748, 330, 66), fill(const Color(0xFFD98566)))
      ..drawLine(const Offset(258, 746), const Offset(588, 746), stroke);

    // Vitrina: oscura, y encima la luz.
    piece(rr(293, 508, 267, 187, 16), _cream);
    final window = rr(312, 526, 231, 151, 6);
    canvas
      ..drawRRect(window, fill(const Color(0xFF7D949B)))
      ..drawRRect(window, fill(const Color(0xFFFBE3B4), light))
      ..drawPath(
        Path()..addPolygon(const [
          Offset(335, 677),
          Offset(440, 526),
          Offset(480, 526),
          Offset(375, 677),
        ], true),
        fill(Colors.white, 0.4 * light),
      );

    // Botella, frasco y canasta de fruta.
    const milk = Color(0xFFFDFAF4);
    shape(
      Path()
        ..moveTo(351, 612)
        ..relativeLineTo(22, 0)
        ..relativeLineTo(0, 12)
        ..relativeQuadraticBezierTo(8, 8, 8, 20)
        ..relativeLineTo(0, 32)
        ..relativeLineTo(-37, 0)
        ..relativeLineTo(0, -32)
        ..relativeQuadraticBezierTo(0, -12, 7, -20)
        ..close(),
      milk,
      thin,
    );
    piece(rr(349, 601, 26, 11, 4), const Color(0xFFA9C7CF), thin);
    piece(rr(344, 641, 37, 11), _glass, thin);
    piece(rr(393, 648, 25, 29), _coral, thin);
    piece(rr(394, 635, 23, 11, 4), _coralDark, thin);
    void fruit(Offset c, double r, Color color) => canvas
      ..drawCircle(c, r, fill(color))
      ..drawCircle(c, r, thin);
    fruit(const Offset(460, 630), 15, const Color(0xFFD9694F));
    fruit(const Offset(492, 629), 16, milk);
    const basket = Color(0xFFF0B45F);
    shape(
      Path()..addPolygon(const [
        Offset(441, 652),
        Offset(511, 652),
        Offset(501, 677),
        Offset(451, 677),
      ], true),
      basket,
      thin,
    );
    piece(rr(437, 642, 78, 11, 5), basket, thin);
    canvas.drawRRect(window, stroke);

    // Puerta: el marco, la luz de adentro y la hoja que gira.
    piece(rr(587, 508, 139, 256, 14), _cream);
    final doorway = rr(605, 526, 103, 238);
    canvas
      ..drawRRect(doorway, fill(const Color(0xFF8A6246)))
      ..drawRRect(doorway, fill(const Color(0xFFF9D596), light))
      ..save()
      ..translate(605, 640)
      ..scale(1 - 0.7 * door, 1)
      ..skew(0, -math.tan(5 * math.pi / 180) * door)
      ..translate(-605, -640);
    piece(doorway, _cream);
    piece(rr(620, 541, 73, 86, 5), _glass);
    piece(rr(620, 643, 73, 86, 5), _glass);
    canvas
      ..drawCircle(const Offset(698, 634), 6, fill(_line))
      ..restore();

    // Gradas, arbustos y piso.
    const stone = Color(0xFFEBDFCB);
    piece(rr(566, 761, 180, 26, 8), stone);
    piece(rr(544, 786, 224, 30, 8), stone);
    const leaf = Color(0xFFA5C09B);
    shape(
      _bush(196, const [
        (-28, -8, -24, -38),
        (4, -22, 22, -26),
        (-4, -28, 24, -31),
        (38, -22, 66, 4),
        (14, 12, 12, 28),
        (34, 4, 34, 36),
        (0, 20, -16, 27),
      ]),
      leaf,
    );
    shape(
      _bush(760, const [
        (-32, -14, -30, -46),
        (4, -26, 14, -32),
        (12, -24, 42, -22),
        (14, 4, 18, 10),
        (30, -2, 32, 26),
        (22, 12, 18, 36),
        (-4, 22, -22, 28),
      ]),
      leaf,
    );
    canvas.drawLine(
      const Offset(155, 816),
      const Offset(870, 816),
      Paint.from(stroke)..color = ground,
    );

    // Toldo: baja desde la cornisa y cada franja ondea un poquito.
    for (var i = 0; i < 9; i++) {
      final far = (i - 4).abs() * 0.036;
      final wave = closing
          ? 0.0
          : math.sin(math.pi * step(0.36 + far, 0.8 + far, _out)) * 0.08;
      final coral = i.isEven;
      final left = _bottom[i].toDouble();
      final right = _bottom[i + 1].toDouble();
      final r = (right - left) / 2;
      final edge = Rect.fromLTRB(left, 443 - r - 5, right, 443 + r + 5);
      final stripe = Path()
        ..moveTo(_top[i].toDouble(), 353)
        ..lineTo(_top[i + 1].toDouble(), 353)
        ..lineTo(right, 443)
        ..arcTo(edge, 0, math.pi, false)
        ..close();
      canvas
        ..save()
        ..translate(0, 353)
        ..scale(1, (0.2 + 0.8 * awning) * (1 + wave))
        ..translate(0, -353)
        ..drawPath(stripe, fill(coral ? _coral : _cream))
        ..drawArc(
          edge,
          0,
          math.pi,
          false,
          fill(coral ? _coralDark : const Color(0xFFE5DAC5)),
        )
        ..drawPath(stripe, stroke)
        ..restore();
    }

    // Cornisa y letrero con la C.
    piece(rr(266, 287, 492, 40, 12), _cream);
    shape(
      Path()
        ..moveTo(418, 322)
        ..lineTo(418, 270)
        ..arcTo(
          Rect.fromCircle(center: const Offset(512, 270), radius: 94),
          math.pi,
          math.pi,
          false,
        )
        ..lineTo(606, 322)
        ..close(),
      _coral,
    );
    piece(rr(233, 320, 559, 34, 17), _cream);
    canvas
      ..drawArc(
        Rect.fromCircle(center: const Offset(514.7, 249.5), radius: 34),
        -0.684,
        -(2 * math.pi - 1.368),
        false,
        Paint()
          ..color = const Color(0xFFFBF4E6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 19,
      )
      ..restore();
  }

  static Path _bush(double x, List<(double, double, double, double)> curves) {
    final p = Path()..moveTo(x, 816);
    for (final (a, b, c, d) in curves) {
      p.relativeQuadraticBezierTo(a, b, c, d);
    }
    return p..close();
  }

  @override
  bool shouldRepaint(TienditaPainter old) =>
      old.progress != progress || old.motion != motion || old.ground != ground;
}
