import 'package:flutter/material.dart';

import '../router/destinations.dart';
import '../theme/caserito_theme.dart';
import 'empty_state.dart';
import 'page_header.dart';

/// Sección que todavía no se construye (se diseña en las siguientes
/// entregas de la Fase B).
class ProximamentePage extends StatelessWidget {
  const ProximamentePage({
    super.key,
    required this.destination,
    required this.message,
  });

  final AppDestination destination;
  final String message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(title: destination.desktopLabel),
          Expanded(
            child: EmptyState(
              icon: destination.icon,
              title: 'En construcción',
              message: '$message\nSe diseña en la Fase B.',
            ),
          ),
          const SizedBox(height: CaseritoSpacing.xxxl),
        ],
      ),
    );
  }
}
