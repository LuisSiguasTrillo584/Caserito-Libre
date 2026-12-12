import 'package:flutter/material.dart';

import '../../theme/caserito_theme.dart';

/// Fondo de porcelana con un grano muy fino (como papel de buena calidad).
/// La textura es una imagen local de 34 KB que se repite; no pesa en
/// rendimiento porque Flutter la cachea.
class CaseritoBackground extends StatelessWidget {
  const CaseritoBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final depth = context.depth;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: depth.base,
        image: depth.textureOpacity <= 0
            ? null
            : DecorationImage(
                image: const AssetImage('assets/textures/grano.png'),
                repeat: ImageRepeat.repeat,
                opacity: depth.textureOpacity,
                scale: 2,
              ),
      ),
      child: child,
    );
  }
}
