import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/caserito_theme.dart';
import 'neu/neu_surface.dart';

/// Teclado de PIN para el acceso.
///
/// - Teclas de 72 dp, cifras grandes.
/// - En Windows también acepta el teclado físico (números y retroceso).
/// - [onCompleted] decide si el PIN es correcto; si devuelve `false`, el
///   campo vibra (salvo con "reducir movimiento"), muestra el error y se
///   limpia.
///
/// Este widget no guarda ni compara el PIN: eso lo hará la capa de
/// seguridad (hash con sal) en la Fase C.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onCompleted,
    this.length = 4,
    this.title = 'Ingresa tu PIN',
    this.errorText = 'PIN incorrecto. Inténtalo otra vez.',
    this.autofocus = true,
    this.enabled = true,
  });

  final Future<bool> Function(String pin) onCompleted;
  final int length;
  final String title;
  final String errorText;

  /// Toma el foco del teclado físico al aparecer (pantalla de acceso).
  final bool autofocus;

  /// Apagado no acepta toques ni teclas (por ejemplo, antes de aceptar los
  /// términos en el primer uso).
  final bool enabled;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> with SingleTickerProviderStateMixin {
  String _pin = '';
  bool _error = false;
  bool _busy = false;
  final _focus = FocusNode(debugLabel: 'PinPad');
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );

  @override
  void dispose() {
    _shake.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _press(String digit) async {
    if (!widget.enabled || _busy || _pin.length >= widget.length) return;
    HapticFeedback.selectionClick();
    setState(() {
      _pin += digit;
      _error = false;
    });
    if (_pin.length == widget.length) {
      _busy = true;
      final ok = await widget.onCompleted(_pin);
      if (!mounted) return;
      _busy = false;
      if (!ok) {
        HapticFeedback.heavyImpact();
        setState(() {
          _error = true;
          _pin = '';
        });
        if (!MediaQuery.disableAnimationsOf(context)) {
          _shake.forward(from: 0);
        }
      }
    }
  }

  void _backspace() {
    if (_busy || _pin.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final char = event.character;
    if (char != null && RegExp(r'^\d$').hasMatch(char)) {
      _press(char);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _backspace();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final dots = AnimatedBuilder(
      animation: _shake,
      builder: (context, child) {
        final t = _shake.value;
        final dx = math.sin(t * math.pi * 6) * 10 * (1 - t);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: Semantics(
        container: true,
        liveRegion: true,
        label: '${_pin.length} de ${widget.length} dígitos ingresados',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.length; i++)
              AnimatedContainer(
                duration: CaseritoMotion.fast,
                margin: const EdgeInsets.symmetric(horizontal: 9),
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length
                      ? (_error ? scheme.error : scheme.primary)
                      : Colors.transparent,
                  border: Border.all(
                    color: _error ? scheme.error : scheme.outline,
                    width: 2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    Widget key(String digit) => _PinKey(
      semanticLabel: digit,
      onTap: () => _press(digit),
      child: Text(
        digit,
        style: theme.textTheme.displaySmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontVariations: const [FontVariation.weight(600)],
        ),
      ),
    );

    final rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
    ];

    return Focus(
      focusNode: _focus,
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: CaseritoSpacing.lg),
          dots,
          SizedBox(
            height: 40,
            child: Center(
              child: AnimatedOpacity(
                opacity: _error ? 1 : 0,
                duration: CaseritoMotion.base,
                child: Text(
                  widget.errorText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          // En pantallas muy angostas el teclado se achica un poco en vez
          // de salirse del borde.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final r in rows)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [for (final d in r) key(d)],
                  ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox.square(dimension: _PinKey.outer),
                    key('0'),
                    _PinKey(
                      semanticLabel: 'Borrar',
                      onTap: _backspace,
                      filled: false,
                      child: Icon(
                        Icons.backspace_outlined,
                        size: 28,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tecla redonda en relieve que se hunde al tocarla.
///
/// Cuenta el número en cuanto el dedo toca la tecla (como un teclado de
/// verdad), no al levantarlo: así un dedo que se mueve un poco, o una
/// pantalla que se puede desplazar, no hacen que se pierda la pulsación.
/// Toda la celda (incluido el borde alrededor del círculo) responde.
class _PinKey extends StatefulWidget {
  const _PinKey({
    required this.child,
    required this.onTap,
    required this.semanticLabel,
    this.filled = true,
  });

  static const double outer = CaseritoSizes.pinKey + 20;

  final Widget child;
  final VoidCallback onTap;
  final String semanticLabel;
  final bool filled;

  @override
  State<_PinKey> createState() => _PinKeyState();
}

class _PinKeyState extends State<_PinKey> {
  /// Dedos que están tocando la tecla (para hundirla mientras haya uno).
  final _pointers = <int>{};

  void _down(PointerDownEvent e) {
    _pointers.add(e.pointer);
    setState(() {});
    widget.onTap();
  }

  void _up(PointerEvent e) {
    if (_pointers.remove(e.pointer)) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final sunk = _pointers.isNotEmpty;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final face = SizedBox.square(
      dimension: CaseritoSizes.pinKey,
      child: Center(child: widget.child),
    );
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      // Con lector de pantalla, el doble toque llega por aquí.
      onTap: widget.onTap,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerUp: _up,
        onPointerCancel: _up,
        child: SizedBox.square(
          dimension: _PinKey.outer,
          child: Center(
            child: AnimatedScale(
              scale: sunk ? 0.96 : 1,
              duration: reduce ? Duration.zero : CaseritoMotion.press,
              curve: CaseritoMotion.out,
              child: sunk
                  ? NeuWell(shape: BoxShape.circle, intensity: 1.1, child: face)
                  : NeuSurface(
                      level: widget.filled ? 2 : 1,
                      shape: BoxShape.circle,
                      child: face,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
