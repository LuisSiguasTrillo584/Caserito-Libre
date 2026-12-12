import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/caserito_theme.dart';
import '../../data/tiendas.dart';
import '../acceso/presentation/session_controller.dart';

/// Franja fija arriba mientras está abierta la tienda de práctica: así
/// nunca se confunde con la tienda real.
class PracticeBanner extends ConsumerWidget {
  const PracticeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tone = context.statusColors.low;
    return Semantics(
      container: true,
      label: 'Estás en la tienda de práctica. Los datos son de ejemplo.',
      child: Material(
        color: tone.background,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            CaseritoSpacing.md,
            CaseritoSpacing.xs,
            CaseritoSpacing.xs,
            CaseritoSpacing.xs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.school_outlined, color: tone.foreground),
              const SizedBox(width: CaseritoSpacing.sm),
              // Siempre en una línea: con letra grande se achica un poco.
              Expanded(
                child: ExcludeSemantics(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Tienda de práctica',
                      maxLines: 1,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: tone.foreground,
                      ),
                    ),
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: tone.foreground),
                // Por si acaso: bloqueada, el botón no hace nada.
                onPressed: ref.watch(sessionProvider).unlocked
                    ? () => switchStore(ref, StoreKind.real)
                    : null,
                child: const Text('Ir a mi tienda'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
