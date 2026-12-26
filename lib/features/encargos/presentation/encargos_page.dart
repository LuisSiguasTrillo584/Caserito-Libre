import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/tiendas.dart';

import 'package:go_router/go_router.dart';

import '../../../core/layout/adaptive_shell.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../fiados/domain/fiado.dart';
import '../../fiados/presentation/widgets/fiados_widgets.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../domain/encargo.dart';
import 'encargos_controller.dart';
import 'widgets/pedido_widgets.dart';

/// Encargos de los clientes, agrupados por para cuándo son.
class EncargosPage extends ConsumerStatefulWidget {
  const EncargosPage({super.key});

  @override
  ConsumerState<EncargosPage> createState() => _EncargosPageState();
}

class _EncargosPageState extends ConsumerState<EncargosPage> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final groups = ref.watch(openEncargosProvider);
    final all = ref.watch(encargosProvider);
    final closed = all.where((e) => !e.status.isOpen).toList()
      ..sort(
        (a, b) =>
            (b.closedAt ?? b.createdAt).compareTo(a.closedAt ?? a.createdAt),
      );
    final today = ref.watch(encargosTodayProvider);
    final openCount = all.where((e) => e.status.isOpen).length;
    final mobile = screenSizeOf(context) == ScreenSize.mobile;
    final fictitious =
        all.any((e) => e.isFictitious)
        // En la tienda de práctica ya lo dice la franja de arriba.
        &&
        !ref.watch(isPracticeProvider);

    void newEncargo() => context.go('/encargos/nuevo');

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: mobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(
            title: 'Encargos',
            subtitle:
                '$openCount por entregar'
                '${today > 0 ? ' · $today para hoy o atrasados' : ''}',
            actions: [
              if (mobile)
                NeuPressable(
                  onPressed: newEncargo,
                  semanticLabel: 'Nuevo encargo',
                  tooltip: 'Nuevo encargo',
                  shape: BoxShape.circle,
                  minSize: const Size.square(52),
                  child: Icon(
                    Icons.add_rounded,
                    color: scheme.primary,
                    size: 28,
                  ),
                )
              else
                PrimaryButton(
                  label: 'Nuevo encargo',
                  icon: Icons.add_rounded,
                  onPressed: newEncargo,
                ),
            ],
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CaseritoSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (fictitious) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.science_outlined,
                            size: 18,
                            color: context.statusColors.expiring.foreground,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'Modo desarrollo · datos ficticios',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: context.statusColors.expiring.foreground,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: CaseritoSpacing.sm),
                    ],
                    const PedidosWhatsAppCard(),
                    const SizedBox(height: CaseritoSpacing.lg),
                    NeuSegmented<bool>(
                      selected: _open,
                      onChanged: (v) => setState(() => _open = v),
                      segments: [
                        NeuSegment(
                          value: true,
                          label: 'Por entregar ($openCount)',
                        ),
                        NeuSegment(
                          value: false,
                          label: 'Cerrados (${closed.length})',
                        ),
                      ],
                    ),
                    const SizedBox(height: CaseritoSpacing.sm),
                    if (_open && groups.isEmpty || !_open && closed.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: CaseritoSpacing.xl),
                        child: EmptyState(
                          icon: Icons.assignment_outlined,
                          title: _open
                              ? 'Ningún encargo pendiente'
                              : 'Nada cerrado aún',
                          message: _open
                              ? 'Anota aquí lo que te piden guardar o traer: '
                                    'para quién, qué y para cuándo.'
                              : 'Los encargos entregados o cancelados '
                                    'aparecen aquí.',
                          actionLabel: _open ? 'Nuevo encargo' : null,
                          actionIcon: Icons.add_rounded,
                          onAction: newEncargo,
                        ),
                      ),
                    if (_open)
                      for (final (group, items) in groups) ...[
                        Padding(
                          padding: const EdgeInsets.only(
                            top: CaseritoSpacing.md,
                            bottom: CaseritoSpacing.sm,
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(
                              '${group.label} (${items.length})',
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: group == DueGroup.atrasados
                                    ? context.statusColors.out.foreground
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        _Grid(items: items),
                      ]
                    else if (closed.isNotEmpty)
                      _Grid(items: closed),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.items});

  final List<Encargo> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final columns = c.maxWidth >= 720 ? 2 : 1;
      const gap = CaseritoSpacing.md;
      final w = (c.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final e in items)
            SizedBox(
              width: w,
              child: EncargoCard(encargo: e),
            ),
        ],
      );
    },
  );
}

/// Tarjeta de un encargo.
class EncargoCard extends ConsumerWidget {
  const EncargoCard({super.key, required this.encargo});

  final Encargo encargo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final e = encargo;
    final now = ref.watch(clockProvider)();
    final inv = ref.watch(inventoryProvider.notifier);
    ref.watch(inventoryProvider);
    final missing =
        e.status.isOpen &&
        e.items.any((i) {
          if (i.typeId == null) return false;
          final t = inv.byId(i.typeId!);
          final p = t?.presentations.where((p) => p.id == i.presentationId);
          return p == null || p.isEmpty || p.first.stock < i.quantity;
        });
    final late = e.isLateAt(now);

    final chips = <Widget>[
      if (e.due != null && e.status.isOpen)
        StatusChip(
          status: late ? StockStatus.out : StockStatus.normal,
          icon: late ? Icons.schedule_rounded : Icons.event_outlined,
          label: late
              ? 'Atrasado · ${dueLabel(e.due!, now)}'
              : dueLabel(e.due!, now),
        ),
      if (e.status == EncargoStatus.listo)
        const StatusChip(
          status: StockStatus.normal,
          label: 'Listo',
          icon: Icons.inventory_2_outlined,
        ),
      if (e.status == EncargoStatus.entregado)
        const StatusChip(status: StockStatus.normal, label: 'Entregado'),
      if (e.status == EncargoStatus.cancelado)
        const StatusChip(
          status: StockStatus.out,
          label: 'Cancelado',
          icon: Icons.block_rounded,
        ),
      if (missing)
        const StatusChip(status: StockStatus.low, label: 'Falta stock'),
    ];

    return Semantics(
      button: true,
      label:
          'Encargo de ${e.displayName}: ${e.summary}. ${e.status.label}'
          '${e.due != null ? ', ${dueLabel(e.due!, now)}' : ''}'
          '${late ? ', atrasado' : ''}${missing ? ', falta stock' : ''}',
      excludeSemantics: true,
      child: NeuSurface(
        level: 1.5,
        radius: CaseritoRadii.lg,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: CaseritoRadii.card,
            onTap: () => context.go('/encargos/${e.id}'),
            child: Padding(
              padding: const EdgeInsets.all(CaseritoSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InitialsAvatar(
                    customer: Customer(id: e.id, name: e.customerName),
                    size: 52,
                  ),
                  const SizedBox(width: CaseritoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: CaseritoTypography.serif(20)
                              .copyWith(color: scheme.onSurface),
                        ),
                        Text(
                          e.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (chips.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(spacing: 6, runSpacing: 4, children: chips),
                        ],
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
