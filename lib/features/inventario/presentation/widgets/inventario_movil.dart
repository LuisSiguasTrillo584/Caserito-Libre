import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../acceso/presentation/session_controller.dart';
import '../../../compras/domain/compra.dart';
import '../../../compras/presentation/compras_controller.dart';
import '../../domain/producto.dart';
import '../inventario_controller.dart';
import 'estante.dart';
import 'product_image.dart';

/// Inventario en el celular: primero lo que toca comprar, luego lo que vence
/// pronto y al final un cajón por categoría. Al abrir un cajón se ve sus
/// productos. Se abre uno a la vez para no tener que deslizar tanto.
class InventoryHome extends ConsumerStatefulWidget {
  const InventoryHome({super.key, this.footer});

  final Widget? footer;

  @override
  ConsumerState<InventoryHome> createState() => _InventoryHomeState();
}

class _InventoryHomeState extends ConsumerState<InventoryHome> {
  final _scroll = ScrollController();

  /// Dónde empieza cada cajón dentro de la lista.
  final _starts = <String, GlobalKey>{};

  /// Los productos del cajón abierto, para saber cuánto miden.
  final _openList = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double? _startOf(String category) {
    final box = _starts[category]?.currentContext?.findRenderObject();
    if (box == null) return null;
    return RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset;
  }

  /// Abre o cierra un cajón sin que su título se mueva de donde se tocó,
  /// aunque el cajón de arriba se cierre al mismo tiempo.
  void _toggle(String category, {required bool isOpen}) {
    final start = _startOf(category);
    final openStart = _startOf(
      ref.read(inventoryFilterProvider).category ?? category,
    );
    if (start != null && _scroll.hasClients) {
      // Abierto y desplazado, el título está fijo arriba (0).
      final onScreen = (start - _scroll.offset).clamp(0.0, double.infinity);
      final closing = openStart != null && openStart < start
          ? _openList.currentContext?.size?.height ?? 0.0
          : 0.0;
      // Se corrige antes de dibujar: no se ve ningún salto.
      _scroll.position.correctPixels(
        (start - closing - onScreen).clamp(0.0, double.infinity),
      );
    }
    ref
        .read(inventoryFilterProvider.notifier)
        .setCategory(isOpen ? null : category);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(inventoryProvider);
    final now = ref.watch(clockProvider)();
    final open = ref.watch(inventoryFilterProvider).category;
    final ctrl = ref.read(inventoryFilterProvider.notifier);

    final toBuy = <(ProductType, Presentation)>[];
    final expiring = <(ProductType, Presentation)>[];
    for (final t in all) {
      for (final p in t.presentations) {
        switch (t.statusOf(p, now)) {
          case StockStatus.low || StockStatus.out:
            toBuy.add((t, p));
          case StockStatus.expiring:
            expiring.add((t, p));
          case StockStatus.normal:
            break;
        }
      }
    }
    // Lo que más urge va primero: agotado, por agotarse, queda poco.
    int urgency(Presentation p) => p.stock <= 0
        ? 0
        : p.stockLevel == StockLevel.critical
        ? 1
        : 2;
    toBuy.sort((a, b) {
      final byUrgency = urgency(a.$2).compareTo(urgency(b.$2));
      return byUrgency != 0 ? byUrgency : a.$1.name.compareTo(b.$1.name);
    });
    expiring.sort((a, b) => a.$2.nearestExpiry!.compareTo(b.$2.nearestExpiry!));

    Widget padded(Widget child, {double top = 0, double bottom = 0}) =>
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              CaseritoSpacing.md,
              top,
              CaseritoSpacing.md,
              bottom,
            ),
            child: child,
          ),
        );

    return CustomScrollView(
      controller: _scroll,
      slivers: [
        padded(
          _ShoppingPaper(
            items: toBuy,
            onSeeAll: () => ctrl.setFilter(InventoryFilter.porReponer),
          ),
          top: CaseritoSpacing.xs,
          bottom: CaseritoSpacing.xl,
        ),
        padded(
          Semantics(
            header: true,
            child: Text(
              'En tu bodega',
              style: CaseritoTypography.serif(
                22,
                weight: 700,
              ).copyWith(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          bottom: CaseritoSpacing.sm,
        ),
        if (expiring.isNotEmpty)
          padded(
            _ExpiringNote(
              items: expiring,
              now: now,
              onSeeAll: () => ctrl.setFilter(InventoryFilter.porVencer),
            ),
            bottom: CaseritoSpacing.xs,
          ),
        for (final c in ref.watch(categoriesProvider))
          _drawer(c, all.where((t) => t.category == c).toList(), open == c),
        if (widget.footer case final footer?) padded(footer),
        const SliverToBoxAdapter(child: SizedBox(height: 120)),
      ],
    );
  }

  Widget _drawer(String category, List<ProductType> items, bool isOpen) {
    final header = ColoredBox(
      // Fijo arriba, tapa lo que pasa por debajo.
      color: isOpen ? context.depth.base : Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CaseritoSpacing.md,
          vertical: CaseritoSpacing.xs,
        ),
        child: _Drawer(
          category: category,
          count: items.length,
          isOpen: isOpen,
          onTap: () => _toggle(category, isOpen: isOpen),
        ),
      ),
    );
    return SliverMainAxisGroup(
      key: ValueKey(category),
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(key: _starts.putIfAbsent(category, GlobalKey.new)),
        ),
        if (isOpen) ...[
          PinnedHeaderSliver(child: header),
          SliverToBoxAdapter(
            child: Padding(
              key: _openList,
              padding: const EdgeInsets.fromLTRB(
                CaseritoSpacing.md,
                CaseritoSpacing.xs,
                CaseritoSpacing.md,
                CaseritoSpacing.md,
              ),
              child: ProductList(
                items: items..sort((a, b) => a.name.compareTo(b.name)),
              ),
            ),
          ),
        ] else
          SliverToBoxAdapter(child: header),
      ],
    );
  }
}

/// La hoja con lo que toca comprar.
class _ShoppingPaper extends StatelessWidget {
  const _ShoppingPaper({required this.items, required this.onSeeAll});

  static const _maxRows = 4;

  final List<(ProductType, Presentation)> items;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shelf = context.shelf;
    final rest = items.length - _maxRows;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: shelf.paper,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(6),
          bottom: Radius.circular(CaseritoRadii.xl),
        ),
        boxShadow: context.depth.raised(1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: shelf.wood,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
            child: const SizedBox(height: 8),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CaseritoSpacing.md,
              CaseritoSpacing.md,
              CaseritoSpacing.md,
              CaseritoSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Para la próxima compra',
                    style: CaseritoTypography.serif(
                      23,
                      weight: 700,
                    ).copyWith(color: scheme.onSurface),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  items.isEmpty
                      ? 'Por ahora tienes suficiente de todo.'
                      : 'Lo que ya está por debajo de tu mínimo',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: CaseritoSpacing.xs),
                for (final (t, p) in items.take(_maxRows)) ...[
                  Divider(height: 1, color: scheme.outlineVariant),
                  _BuyRow(type: t, presentation: p),
                ],
                if (rest > 0) ...[
                  Divider(height: 1, color: scheme.outlineVariant),
                  TextButton(
                    onPressed: onSeeAll,
                    child: Text('Ver ${rest == 1 ? 'uno' : rest} más'),
                  ),
                ],
                const SizedBox(height: CaseritoSpacing.xs),
                PrimaryButton(
                  label: 'Ver lista de compras',
                  expand: true,
                  onPressed: () => context.go('/compras'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BuyRow extends ConsumerWidget {
  const _BuyRow({required this.type, required this.presentation});

  final ProductType type;
  final Presentation presentation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = presentation;
    final tag = ShelfTag.forStock(context, p);
    final quantity = stockQuantityText(
      p,
      tolerance: openTolerance(ref.watch(lotsProvider), p.id),
    );

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: [
        type.displayName,
        presentationLabel(p),
        'stock: $quantity',
        ?tag?.label,
      ].join(', '),
      onTap: () => context.go('/inventario/${type.id}'),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => context.go('/inventario/${type.id}'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: CaseritoSpacing.sm),
            child: Row(
              children: [
                if (type.imagePath != null) ...[
                  ProductImage(type: type, size: 44),
                  const SizedBox(width: CaseritoSpacing.sm),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        type.displayName,
                        style: CaseritoTypography.serif(19)
                            .copyWith(color: scheme.onSurface),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: CaseritoSpacing.xs,
                        children: [
                          Text(
                            presentationLabel(p),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          // Agotado ya lo dice la etiqueta de abajo.
                          if (p.stock > 0)
                            Text(
                              'Stock: $quantity',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                        ],
                      ),
                      if (tag != null) ...[const SizedBox(height: 6), tag],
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
    );
  }
}

/// Aviso de fechas: cuántos ya vencieron y cuántos vencen pronto. Con un
/// solo producto abre su ficha; con varios, los muestra todos.
class _ExpiringNote extends StatelessWidget {
  const _ExpiringNote({
    required this.items,
    required this.now,
    required this.onSeeAll,
  });

  final List<(ProductType, Presentation)> items;
  final DateTime now;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final tone = context.shelf.low;
    final theme = Theme.of(context);
    final today = DateUtils.dateOnly(now);
    // Se cuentan productos, no presentaciones.
    final past = {
      for (final (t, p) in items)
        if (DateUtils.dateOnly(p.nearestExpiry!).isBefore(today)) t.id,
    };
    final soon = {for (final (t, _) in items) t.id}.difference(past);
    final types = {...past, ...soon};
    String count(int n, String one, String many) =>
        n == 1 ? '1 producto $one' : '$n productos $many';

    return Material(
      color: tone.background,
      borderRadius: CaseritoRadii.card,
      child: InkWell(
        onTap: types.length > 1
            ? onSeeAll
            : () => context.go('/inventario/${types.first}'),
        borderRadius: CaseritoRadii.card,
        child: Padding(
          padding: const EdgeInsets.all(CaseritoSpacing.md),
          child: Row(
            children: [
              Icon(Icons.schedule_rounded, color: tone.foreground),
              const SizedBox(width: CaseritoSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Revisa las fechas',
                      style: CaseritoTypography.serif(18)
                          .copyWith(color: tone.foreground),
                    ),
                    const SizedBox(height: 2),
                    for (final line in [
                      if (past.isNotEmpty)
                        count(
                          past.length,
                          'ya pasó su vencimiento',
                          'ya pasaron su vencimiento',
                        ),
                      if (soon.isNotEmpty)
                        count(soon.length, 'vence pronto', 'vencen pronto'),
                    ])
                      Text(
                        line,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: tone.foreground,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: tone.foreground),
            ],
          ),
        ),
      ),
    );
  }
}

/// Título de una categoría, con su tirador para abrirla o cerrarla.
class _Drawer extends StatelessWidget {
  const _Drawer({
    required this.category,
    required this.count,
    required this.isOpen,
    required this.onTap,
  });

  final String category;
  final int count;
  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shelf = context.shelf;
    final total = '$count ${count == 1 ? 'producto' : 'productos'}';

    return Semantics(
      button: true,
      expanded: isOpen,
      label: '$category, $total',
      excludeSemantics: true,
      onTap: onTap,
      child: NeuSurface(
        level: 1.5,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: CaseritoRadii.card,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CaseritoSpacing.md,
                  vertical: CaseritoSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: CaseritoSpacing.sm,
                        children: [
                          Text(
                            category,
                            style: CaseritoTypography.serif(20)
                                .copyWith(color: scheme.onSurface),
                          ),
                          Text(
                            total,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: CaseritoSpacing.sm),
                    // Tirador del cajón.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [shelf.woodLight, shelf.wood],
                        ),
                      ),
                      child: SizedBox(
                        width: 44,
                        height: 22,
                        child: Icon(
                          isOpen
                              ? Icons.expand_less_rounded
                              : Icons.expand_more_rounded,
                          size: 22,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
