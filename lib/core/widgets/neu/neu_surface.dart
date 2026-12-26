import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/caserito_theme.dart';

/// Superficie con relieve suave: del mismo color que el fondo, separada por
/// luz (arriba-izquierda) y sombra (abajo-derecha), con un filo de luz de
/// 1 px arriba que le da aspecto de objeto físico.
class NeuSurface extends StatelessWidget {
  const NeuSurface({
    super.key,
    required this.child,
    this.level = 2,
    this.radius = CaseritoRadii.lg,
    this.padding,
    this.color,
    this.shape = BoxShape.rectangle,
  });

  final Widget child;

  /// Altura del relieve: 0 plano, 1 sutil, 2 normal, 3 destacado.
  final double level;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final depth = context.depth;
    final base = color ?? depth.base;
    final isCircle = shape == BoxShape.circle;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: shape,
        borderRadius: isCircle ? null : BorderRadius.circular(radius),
        boxShadow: depth.raised(level),
        // Degradado casi imperceptible: la cara que mira a la luz es un
        // poco más clara, como un objeto real.
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(base, Colors.white, depth.sheen)!,
            base,
            Color.lerp(base, Colors.black, 0.02)!,
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
      child: CustomPaint(
        foregroundPainter: _BevelPainter(
          color: depth.bevel,
          radius: radius,
          circle: isCircle,
        ),
        child: padding == null
            ? child
            : Padding(padding: padding!, child: child),
      ),
    );
  }
}

/// Filo de luz: trazo de 1 px que se desvanece de arriba-izquierda hacia
/// abajo-derecha, como el canto iluminado de una pieza física.
class _BevelPainter extends CustomPainter {
  _BevelPainter({
    required this.color,
    required this.radius,
    required this.circle,
  });

  final Color color;
  final double radius;
  final bool circle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(0.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, color.withValues(alpha: 0)],
        stops: const [0, 0.6],
      ).createShader(rect);
    if (circle) {
      canvas.drawOval(rect, paint);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BevelPainter old) =>
      old.color != color || old.radius != radius || old.circle != circle;
}

/// Hueco hundido en la superficie (campos, pistas de selectores, pantallas).
class NeuWell extends StatelessWidget {
  const NeuWell({
    super.key,
    required this.child,
    this.radius = CaseritoRadii.md,
    this.padding,
    this.color,
    this.shape = BoxShape.rectangle,
    this.intensity = 1,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BoxShape shape;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final depth = context.depth;
    return CustomPaint(
      painter: InsetShadowPainter(
        color: color ?? depth.well,
        highlight: depth.highlight,
        shade: depth.shade,
        radius: radius,
        circle: shape == BoxShape.circle,
        intensity: intensity,
      ),
      child: padding == null ? child : Padding(padding: padding!, child: child),
    );
  }
}

/// Pinta un relleno con sombras interiores (Flutter no trae sombra interior).
class InsetShadowPainter extends CustomPainter {
  InsetShadowPainter({
    required this.color,
    required this.highlight,
    required this.shade,
    required this.radius,
    this.circle = false,
    this.intensity = 1,
  });

  final Color color;
  final Color highlight;
  final Color shade;
  final double radius;
  final bool circle;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = circle
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2))
        : RRect.fromRectAndRadius(rect, Radius.circular(radius));

    canvas.drawRRect(rrect, Paint()..color = color);
    if (intensity <= 0) return;

    canvas.save();
    canvas.clipRRect(rrect);
    final d = 3.0 * intensity;
    final blur = 5.0 * intensity;
    // Anillo grande alrededor de la forma: su sombra cae hacia adentro.
    Path ring(Offset offset) => Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect.inflate(40))
      ..addRRect(rrect.shift(offset));

    canvas.drawPath(
      ring(Offset(d, d)),
      Paint()
        ..color = shade
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
    canvas.drawPath(
      ring(Offset(-d, -d)),
      Paint()
        ..color = highlight
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(InsetShadowPainter old) =>
      old.color != color ||
      old.highlight != highlight ||
      old.shade != shade ||
      old.radius != radius ||
      old.circle != circle ||
      old.intensity != intensity;
}

/// Tecla física: sobresale en reposo y se hunde al presionarla.
/// Con "reducir movimiento" el cambio es instantáneo.
class NeuPressable extends StatefulWidget {
  const NeuPressable({
    super.key,
    required this.child,
    required this.onPressed,
    required this.semanticLabel,
    this.radius = CaseritoRadii.md,
    this.shape = BoxShape.rectangle,
    this.level = 2,
    this.selected = false,
    this.padding,
    this.minSize = const Size(CaseritoSizes.minTap, CaseritoSizes.minTap),
    this.tooltip,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final double radius;
  final BoxShape shape;
  final double level;

  /// Seleccionado: queda hundido (como un interruptor activado).
  final bool selected;
  final EdgeInsetsGeometry? padding;
  final Size minSize;
  final String? tooltip;

  @override
  State<NeuPressable> createState() => _NeuPressableState();
}

class _NeuPressableState extends State<NeuPressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onPressed == null || _down == v) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final sunk = _down || widget.selected;
    final enabled = widget.onPressed != null;
    final reduce = MediaQuery.disableAnimationsOf(context);

    final content = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: widget.minSize.width,
        minHeight: widget.minSize.height,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: widget.padding == null
            ? widget.child
            : Padding(padding: widget.padding!, child: widget.child),
      ),
    );

    final face = AnimatedSwitcher(
      duration: reduce ? Duration.zero : CaseritoMotion.fast,
      switchInCurve: CaseritoMotion.out,
      child: sunk
          ? NeuWell(
              key: const ValueKey('sunk'),
              radius: widget.radius,
              shape: widget.shape,
              intensity: widget.selected && !_down ? 0.8 : 1.1,
              child: content,
            )
          : NeuSurface(
              key: const ValueKey('up'),
              level: enabled ? widget.level : 0.5,
              radius: widget.radius,
              shape: widget.shape,
              child: content,
            ),
    );

    Widget result = Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _set(true),
          onTapCancel: () => _set(false),
          onTapUp: (_) => _set(false),
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  widget.onPressed!();
                }
              : null,
          child: Opacity(
            opacity: enabled ? 1 : 0.55,
            // Respuesta al toque: se encoge un 3 % (no desde cero).
            child: AnimatedScale(
              scale: _down ? 0.97 : 1,
              duration: reduce ? Duration.zero : CaseritoMotion.press,
              curve: CaseritoMotion.out,
              child: face,
            ),
          ),
        ),
      ),
    );
    if (widget.tooltip != null) {
      result = Tooltip(message: widget.tooltip!, child: result);
    }
    return result;
  }
}
