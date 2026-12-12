import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';

/// Chip de estado de stock. Siempre muestra icono y texto, nunca solo color.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.label, this.icon});

  final StockStatus status;

  /// Texto opcional (por ejemplo "Vence en 3 días"); por defecto, el nombre
  /// del estado.
  final String? label;

  /// Icono propio (por defecto, el del estado).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final tone = context.statusColors.of(status);
    final text = label ?? status.label;
    return Semantics(
      label: 'Estado: $text',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(CaseritoRadii.pill),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon ?? status.icon, size: 16, color: tone.foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: tone.foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
