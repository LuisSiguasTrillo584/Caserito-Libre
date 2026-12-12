import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';
import 'neu/neu_surface.dart';
import 'caserito_buttons.dart';

/// Estado vacío: invita a la siguiente acción en vez de disculparse.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(CaseritoSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              NeuWell(
                shape: BoxShape.circle,
                child: SizedBox.square(
                  dimension: 96,
                  child: Icon(icon, size: 42, color: scheme.primary),
                ),
              ),
              const SizedBox(height: CaseritoSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: CaseritoSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (actionLabel != null) ...[
                const SizedBox(height: CaseritoSpacing.xl),
                PrimaryButton(
                  label: actionLabel!,
                  icon: actionIcon,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
