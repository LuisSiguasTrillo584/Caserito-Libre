import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';

/// Marca de Caserito: el ícono de la app (la bodega con toldo y la "Q"), el
/// mismo que se ve en el celular y en Windows.
class CaseritoLogo extends StatelessWidget {
  const CaseritoLogo({super.key, this.size = 48, this.showName = false});

  final double size;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A3A2E).withValues(alpha: 0.18),
            offset: Offset(0, size * 0.06),
            blurRadius: size * 0.2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image.asset(
          'assets/branding/caserito_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          // Tamaño de memoria acorde a lo que se dibuja (no 1024 px).
          cacheWidth: (size * 3).round(),
        ),
      ),
    );
    if (!showName) return ExcludeSemantics(child: mark);
    return Semantics(
      label: 'Caserito',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          const SizedBox(width: CaseritoSpacing.sm),
          Text('Caserito', style: theme.textTheme.headlineSmall),
        ],
      ),
    );
  }
}
