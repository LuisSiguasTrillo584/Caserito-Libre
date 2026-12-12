import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';
import 'neu/neu_surface.dart';

/// Pinta la cara de una tecla física de color: degradado (más clara arriba),
/// filo de luz superior y, al presionar, se oscurece como si bajara.
Widget _keyFace(
  Color color,
  double radius,
  Set<WidgetState> states,
  Widget? child,
) {
  final pressed = states.contains(WidgetState.pressed);
  final disabled = states.contains(WidgetState.disabled);
  final top = Color.lerp(color, Colors.white, pressed ? 0.04 : 0.16)!;
  final bottom = Color.lerp(color, Colors.black, pressed ? 0.06 : 0.12)!;
  return DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: disabled
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: pressed ? [bottom, top] : [top, bottom],
            ),
      border: disabled
          ? null
          : Border.all(color: Colors.white.withValues(alpha: 0.14)),
    ),
    child: child,
  );
}

ButtonStyle _physicalStyle({
  required Color background,
  required Color foreground,
  required double radius,
  required double height,
  TextStyle? textStyle,
}) {
  return FilledButton.styleFrom(
    backgroundColor: background,
    foregroundColor: foreground,
    minimumSize: Size(64, height),
    padding: const EdgeInsets.symmetric(horizontal: CaseritoSpacing.xl),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
    textStyle: textStyle,
    shadowColor: background.withValues(alpha: 0.45),
  ).copyWith(
    elevation: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.pressed) || s.contains(WidgetState.disabled)
          ? 0
          : 4,
    ),
    backgroundBuilder: (context, states, child) =>
        _keyFace(background, radius, states, child),
  );
}

/// Botón primario (azul marino): la acción principal de gestión.
/// Una sola por pantalla.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final button = FilledButton(
      onPressed: loading ? null : onPressed,
      style: _physicalStyle(
        background: scheme.primary,
        foreground: scheme.onPrimary,
        radius: CaseritoRadii.md,
        height: CaseritoSizes.button,
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontSize: 17),
      ),
      child: _ButtonContent(label: label, icon: icon, loading: loading),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Botón secundario: tecla en relieve del mismo color de la superficie, que
/// se hunde al presionarla.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
    final button = NeuPressable(
      onPressed: onPressed,
      semanticLabel: label,
      radius: CaseritoRadii.md,
      // Si debe ocupar todo el ancho, la tecla también (no solo su caja).
      minSize: Size(expand ? double.infinity : 64, CaseritoSizes.button),
      padding: const EdgeInsets.symmetric(horizontal: CaseritoSpacing.xl),
      child: IconTheme.merge(
        data: IconThemeData(color: color, size: 22),
        child: DefaultTextStyle.merge(
          style: theme.textTheme.labelLarge?.copyWith(
            fontSize: 17,
            color: color,
          ),
          child: _ButtonContent(label: label, icon: icon),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Botón de dinero (esmeralda, 60 dp): "Vender", "Cobrar".
/// El verde se reserva para las acciones en las que entra dinero.
class MoneyButton extends StatelessWidget {
  const MoneyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.add_rounded,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final button = FilledButton(
      onPressed: loading ? null : onPressed,
      style: _physicalStyle(
        background: brand.money,
        foreground: brand.onMoney,
        radius: CaseritoRadii.xl,
        height: CaseritoSizes.sellButton,
        textStyle: Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontSize: 18),
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        loading: loading,
        iconSize: 26,
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    this.icon,
    this.loading = false,
    this.iconSize = 22,
  });

  final String label;
  final IconData? icon;
  final bool loading;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: DefaultTextStyle.of(context).style.color,
            ),
          )
        else if (icon != null)
          Icon(icon, size: iconSize),
        if (loading || icon != null) const SizedBox(width: CaseritoSpacing.xs),
        // Si no cabe, el texto se achica un poco en vez de cortarse con "…".
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1),
          ),
        ),
      ],
    );
  }
}
