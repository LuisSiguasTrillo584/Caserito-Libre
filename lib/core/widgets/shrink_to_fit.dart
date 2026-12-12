import 'package:flutter/widgets.dart';

/// Si el contenido no cabe en el alto disponible (letra grande, fuente más
/// ancha o pantalla pequeña), lo reduce de forma proporcional en vez de
/// desbordarse. Si cabe, no lo toca.
class ShrinkToFit extends StatelessWidget {
  const ShrinkToFit({
    super.key,
    required this.child,
    this.alignment = Alignment.topLeft,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: SizedBox(width: constraints.maxWidth, child: child),
      ),
    );
  }
}
