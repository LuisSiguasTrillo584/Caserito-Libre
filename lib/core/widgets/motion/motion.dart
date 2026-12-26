import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../formatting/soles.dart';
import '../../theme/caserito_theme.dart';

/// Entrada en cascada: aparece subiendo 10 px y con fundido.
///
/// Solo la primera vez por sesión para cada [group] (lo raro puede tener
/// encanto; lo que se ve cien veces al día, no). Con "reducir movimiento",
/// solo fundido corto. Nunca bloquea los toques.
class CaseritoEntrance extends StatefulWidget {
  const CaseritoEntrance({
    super.key,
    required this.group,
    required this.index,
    required this.child,
  });

  /// Nombre del grupo (por ejemplo "inicio"). Tras la primera vez que se
  /// muestra, sus elementos aparecen sin animación.
  final String group;
  final int index;
  final Widget child;

  /// Cuándo se mostró cada grupo por primera vez en esta sesión.
  static final _firstShown = <String, DateTime>{};

  /// Solo para pruebas.
  @visibleForTesting
  static void resetForTests() => _firstShown.clear();

  @override
  State<CaseritoEntrance> createState() => _CaseritoEntranceState();
}

class _CaseritoEntranceState extends State<CaseritoEntrance>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final first = CaseritoEntrance._firstShown.putIfAbsent(
      widget.group,
      () => now,
    );
    // Solo anima lo que aparece dentro de la primera cascada del grupo.
    if (now.difference(first) > const Duration(milliseconds: 500)) return;
    _c = AnimationController(vsync: this, duration: CaseritoMotion.entrance);
    Future.delayed(CaseritoMotion.stagger(widget.index), () {
      if (mounted) _c?.forward();
    });
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) return widget.child;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final curved = CurvedAnimation(parent: c, curve: CaseritoMotion.out);
    return AnimatedBuilder(
      animation: curved,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: curved.value,
        child: reduce
            ? child
            : Transform.translate(
                offset: Offset(0, 10 * (1 - curved.value)),
                child: child,
              ),
      ),
    );
  }
}

/// Monto que sube de 0 al valor la primera vez (cuenta como una caja
/// registradora). Después, si cambia, salta directo: es un dato, no un
/// adorno.
class CountUpCents extends StatefulWidget {
  const CountUpCents({
    super.key,
    required this.cents,
    required this.style,
    this.group = 'count',
  });

  final int cents;
  final TextStyle? style;
  final String group;

  static final _played = <String>{};

  @visibleForTesting
  static void resetForTests() => _played.clear();

  @override
  State<CountUpCents> createState() => _CountUpCentsState();
}

class _CountUpCentsState extends State<CountUpCents>
    with SingleTickerProviderStateMixin {
  AnimationController? _c;

  @override
  void initState() {
    super.initState();
    if (CountUpCents._played.add(widget.group)) {
      _c = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 750),
      )..forward();
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final text = Text(
      formatCents(widget.cents),
      style: widget.style,
      semanticsLabel: formatCents(widget.cents),
    );
    if (c == null || reduce) return text;
    final curved = CurvedAnimation(parent: c, curve: CaseritoMotion.out);
    return AnimatedBuilder(
      animation: curved,
      builder: (context, _) => Text(
        formatCents((widget.cents * curved.value).round()),
        style: widget.style,
        semanticsLabel: formatCents(widget.cents),
      ),
    );
  }
}

/// Visto de "listo" que se dibuja (venta registrada). Ocasional: puede
/// tener un poco de encanto.
class SuccessCheck extends StatefulWidget {
  const SuccessCheck({super.key, this.size = 28, this.color});

  final double size;
  final Color? color;

  @override
  State<SuccessCheck> createState() => _SuccessCheckState();
}

class _SuccessCheckState extends State<SuccessCheck>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.brand.heroAccent;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: _CheckPainter(
              progress: reduce ? 1 : CaseritoMotion.out.transform(_c.value),
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final center = Offset(r, r);
    // Círculo que crece de 0.9 a 1 (nunca desde cero).
    final scale = 0.9 + 0.1 * math.min(1, progress * 1.6);
    canvas.drawCircle(
      center,
      r * scale,
      Paint()..color = color.withValues(alpha: 0.22),
    );
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.67)
      ..lineTo(size.width * 0.73, size.height * 0.36);
    final metric = path.computeMetrics().first;
    final drawn = metric.extractPath(0, metric.length * progress);
    canvas.drawPath(
      drawn,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.progress != progress || old.color != color;
}

/// Cambia de alto con suavidad. Con "quitar animaciones" cambia de una vez:
/// AnimatedSize con duración cero falla.
class SmoothSize extends StatelessWidget {
  const SmoothSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: CaseritoMotion.base,
          curve: CaseritoMotion.out,
          alignment: Alignment.topCenter,
          child: child,
        );
}
