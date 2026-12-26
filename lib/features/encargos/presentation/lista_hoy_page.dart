import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/fechas.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../caja/presentation/caja_page.dart' show horaCorta;
import '../../inventario/presentation/inventario_controller.dart';
import '../domain/mensajes_pedido.dart';
import 'lista_hoy_prefs.dart';
import 'lista_web_controller.dart';
import 'widgets/lista_web_widgets.dart';
import 'widgets/pedido_widgets.dart';

/// "Lo que hay hoy": la lista del día para mandarla a las clientas.
class ListaHoyPage extends ConsumerWidget {
  const ListaHoyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final now = ref.watch(clockProvider)();
    final prefs = ref.watch(todayListPrefsProvider);
    final edit = ref.read(todayListPrefsProvider.notifier);
    final all = todaySections(ref.watch(inventoryProvider));
    final names = [for (final (n, _) in all) n];
    final hidden = hiddenSections(all, prefs.hidden);
    final chosen = chosenSections(all, prefs.hidden);
    final count = chosen.fold(0, (n, s) => n + s.$2.length);
    final when = '${fechaLarga(now)}, ${horaCorta(now)}';

    void back() => context.canPop() ? context.pop() : context.go('/encargos');

    Future<void> share() async {
      final copied = await shareText(
        todayListMessage(chosen, when: when, withPrices: prefs.prices),
      );
      if (copied && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lista copiada. Pégala en el chat o en tu grupo.'),
          ),
        );
      }
    }

    final canPublish = ref.watch(listaWebBaseProvider) != null;

    Future<void> publish() async {
      if ((ref.read(listaWebProvider)?.name ?? '').isEmpty) {
        final ok = await showListaWebSheet(context, ref);
        if (!ok || !context.mounted) return;
      }
      final opened = await ref
          .read(listaWebProvider.notifier)
          .publish(chosen, withPrices: prefs.prices);
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo abrir el navegador. Mientras tanto, puedes '
              'compartir la lista como texto.',
            ),
          ),
        );
      }
    }

    return PedidoScaffold(
      title: 'Lo que hay hoy',
      onBack: back,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            count == 0
                ? 'Elige al menos una sección.'
                : '$count ${count == 1 ? 'producto' : 'productos'}. '
                      'Lo agotado no sale.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          if (canPublish) ...[
            PrimaryButton(
              label: 'Actualizar mi lista',
              icon: Icons.storefront_rounded,
              expand: true,
              onPressed: count == 0 ? null : publish,
            ),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, CaseritoSizes.minTap),
              ),
              onPressed: count == 0 ? null : share,
              child: const Text('Compartir como texto'),
            ),
          ] else
            PrimaryButton(
              label: 'Compartir la lista',
              icon: Icons.ios_share_rounded,
              expand: true,
              onPressed: count == 0 ? null : share,
            ),
        ],
      ),
      children: [
        if (all.isEmpty)
          const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'Aún no hay productos con stock',
            message:
                'Anota tus productos en Inventario y aquí saldrá la lista '
                'del día.',
          )
        else ...[
          if (canPublish) ...[
            const ListaWebCard(),
            const SizedBox(height: CaseritoSpacing.md),
          ] else if (ref.watch(canUseListaWebProvider)) ...[
            PlainOption(
              label: 'Tener mi propio enlace',
              icon: Icons.link_rounded,
              onTap: () => context.push('/encargos/mi-enlace'),
            ),
            const SizedBox(height: CaseritoSpacing.xs),
          ],
          Wrap(
            spacing: CaseritoSpacing.xs,
            runSpacing: CaseritoSpacing.xs,
            children: [
              for (final n in names)
                FilterChip(
                  label: Text(n),
                  selected: !hidden.contains(n),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onSelected: (on) => edit.setHidden({
                    for (final h in hidden)
                      if (h != n) h,
                    if (!on) n,
                  }),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: prefs.prices,
            onChanged: edit.setPrices,
            title: Text('Con precios', style: theme.textTheme.titleMedium),
            subtitle: const Text('Así pueden decidir sin preguntarte'),
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          const AwningStrip(height: 24),
          Container(
            padding: const EdgeInsets.all(CaseritoSpacing.md),
            decoration: BoxDecoration(
              color: context.shelf.paper,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(CaseritoRadii.lg),
              ),
              boxShadow: [
                BoxShadow(
                  color: context.depth.shade,
                  blurRadius: 14,
                  offset: const Offset(4, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Hoy en la bodega',
                  style: CaseritoTypography.serif(22, weight: 700),
                ),
                Text(
                  when,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                for (final (name, items) in chosen) ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: CaseritoSpacing.sm,
                      bottom: CaseritoSpacing.xxs,
                    ),
                    child: Semantics(
                      header: true,
                      child: Text(name, style: theme.textTheme.titleMedium),
                    ),
                  ),
                  for (final (t, p) in items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: _ListRow(
                        name: plainProductName(t, p),
                        price: prefs.prices ? priceForClient(p) : null,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Producto y precio. Con letra muy grande, el precio va debajo.
class _ListRow extends StatelessWidget {
  const _ListRow({required this.name, required this.price});

  final String name;
  final String? price;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    final big = MediaQuery.textScalerOf(context).scale(10) > 14;
    final label = Text(name, style: style);
    final amount = price == null
        ? null
        : Text(price!, style: style?.copyWith(fontWeight: FontWeight.w700));
    if (big) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [label, ?amount],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: label),
        if (amount != null) ...[
          const SizedBox(width: CaseritoSpacing.sm),
          amount,
        ],
      ],
    );
  }
}
