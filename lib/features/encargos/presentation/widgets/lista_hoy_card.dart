import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/formatting/fechas.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../acceso/presentation/session_controller.dart';
import '../../../caja/presentation/caja_page.dart' show horaCorta;
import '../lista_web_controller.dart';

/// "hoy, 10:00 a. m.", "ayer, 6:40 p. m." o "el lunes 21 de diciembre".
String lastUpdateText(DateTime at, DateTime now) {
  final days = DateUtils.dateOnly(now).difference(DateUtils.dateOnly(at));
  // La hora no se parte en dos renglones.
  final time = horaCorta(at).replaceAll(' ', '\u00A0');
  // Medio día de margen: el cambio de hora no debe mover la fecha.
  return switch ((days.inHours + 12) ~/ 24) {
    <= 0 => 'hoy, $time',
    1 => 'ayer, $time',
    _ => 'el ${fechaLarga(at).toLowerCase()}',
  };
}

/// La lista del día, arriba en "Más": siempre a la vista, con la última vez
/// que se actualizó.
class ListaHoyCard extends ConsumerWidget {
  const ListaHoyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final web = ref.watch(listaWebProvider);
    final live =
        web != null && web.published && ref.watch(listaWebBaseProvider) != null;
    final last = live
        ? DateTime.fromMillisecondsSinceEpoch(web.signedAt)
        : null;
    final changes = ref.watch(listChangesProvider);
    final changed = changes != null && !changes.isEmpty;
    final stale = last != null && (changed || !DateUtils.isSameDay(last, now));
    final tone = context.statusColors.low;

    return NeuSurface(
      radius: CaseritoRadii.xl,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(CaseritoRadii.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AwningStrip(height: 22),
            Padding(
              padding: const EdgeInsets.all(CaseritoSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Lo que hay hoy',
                      style: CaseritoTypography.serif(
                        22,
                        weight: 700,
                      ).copyWith(color: theme.colorScheme.onSurface),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.xxs),
                  if (last == null)
                    Text(
                      'Muéstrales a tus clientes qué tienes y a cuánto.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  else
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          stale
                              ? Icons.schedule_rounded
                              : Icons.check_circle_outline_rounded,
                          size: 20,
                          color: stale
                              ? tone.foreground
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: CaseritoSpacing.xs),
                        Expanded(
                          child: Text(
                            [
                              if (changed) changes.text,
                              'Última vez: ${lastUpdateText(last, now)}',
                            ].join('\n'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: stale
                                  ? tone.foreground
                                  : theme.colorScheme.onSurfaceVariant,
                              fontWeight: stale ? FontWeight.w700 : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: CaseritoSpacing.sm),
                  PrimaryButton(
                    label: live
                        ? 'Actualizar mi lista'
                        : 'Compartir lo que hay hoy',
                    icon: live
                        ? Icons.storefront_rounded
                        : Icons.ios_share_rounded,
                    expand: true,
                    onPressed: () => context.push('/encargos/lista-hoy'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
