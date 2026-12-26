import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/tiendas.dart';

import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../compras/domain/compra.dart';
import '../../compras/presentation/compras_controller.dart';
import '../domain/producto.dart';
import 'inventario_controller.dart';
import 'widgets/estante.dart';
import 'widgets/inventario_movil.dart';
import 'widgets/product_image.dart';

/// Inventario por secciones (categorías). La búsqueda es general: con texto,
/// busca en todas las categorías a la vez.
/// - Móvil: primero lo que toca comprar y luego un cajón por categoría, con
///   los productos en repisas.
/// - Tablet: tarjetas con foto o ilustración.
/// - Escritorio: tabla por presentación. Ctrl+F busca, Ctrl+N crea.
class InventarioPage extends ConsumerStatefulWidget {
  const InventarioPage({super.key});

  // Pensado también para Windows con escalado al 125 % o 150 %.
  static const tableWidth = 760.0;

  @override
  ConsumerState<InventarioPage> createState() => _InventarioPageState();
}

class _InventarioPageState extends ConsumerState<InventarioPage> {
  final _search = TextEditingController(text: '');
  final _searchFocus = FocusNode(debugLabel: 'buscador-inventario');

  @override
  void initState() {
    super.initState();
    _search.text = ref.read(inventoryFilterProvider).query;
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _newProduct() => context.go('/inventario/nuevo');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final summary = ref.watch(inventorySummaryProvider);
    final sections = ref.watch(inventorySectionsProvider);
    final filter = ref.watch(inventoryFilterProvider);
    final fictitious =
        ref.watch(inventoryProvider).any((t) => t.isFictitious)
        // En la tienda de práctica ya lo dice la franja de arriba.
        &&
        !ref.watch(isPracticeProvider);
    final mobile = screenSizeOf(context) == ScreenSize.mobile;

    final header = PageHeader(
      title: 'Inventario',
      serifTitle: mobile,
      subtitleOnTop: mobile,
      subtitle: '${summary.types} productos · ${summary.toRestock} por reponer',
      actions: [
        if (mobile)
          NeuPressable(
            onPressed: _newProduct,
            semanticLabel: 'Nuevo producto',
            tooltip: 'Nuevo producto',
            shape: BoxShape.circle,
            minSize: const Size.square(52),
            child: Icon(Icons.add_rounded, color: scheme.primary, size: 28),
          )
        else
          PrimaryButton(
            label: 'Nuevo producto (Ctrl+N)',
            icon: Icons.add_rounded,
            onPressed: _newProduct,
          ),
      ],
    );

    final controls = Padding(
      padding: const EdgeInsets.fromLTRB(
        CaseritoSpacing.lg,
        0,
        CaseritoSpacing.lg,
        CaseritoSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NeuWell(
            radius: CaseritoRadii.lg,
            child: TextField(
              controller: _search,
              focusNode: _searchFocus,
              textInputAction: TextInputAction.search,
              onChanged: ref.read(inventoryFilterProvider.notifier).setQuery,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                // Corto en el celular para que entre entero con letra grande.
                hintText: mobile
                    ? 'Buscar producto'
                    : 'Buscar en todo el inventario',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: filter.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpiar búsqueda',
                        onPressed: () {
                          _search.clear();
                          ref
                              .read(inventoryFilterProvider.notifier)
                              .setQuery('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: CaseritoSpacing.md,
                ),
              ),
            ),
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          // En el celular las categorías son los cajones de abajo.
          if (!mobile) ...[
            _CategoryBar(searching: filter.query.trim().isNotEmpty),
            const SizedBox(height: CaseritoSpacing.xs),
          ],
          _StatusFilterBar(singleRow: mobile),
          if (fictitious && !mobile) ...[
            const SizedBox(height: CaseritoSpacing.xs),
            const _FictitiousNote(),
          ],
        ],
      ),
    );

    final body = LayoutBuilder(
      builder: (context, c) {
        final home =
            filter.filter == InventoryFilter.todos &&
            filter.query.trim().isEmpty;
        if (mobile && home && summary.types > 0) {
          return InventoryHome(
            footer: fictitious ? const _FictitiousNote() : null,
          );
        }
        if (sections.isEmpty) {
          final searching = filter.query.trim().isNotEmpty;
          final (title, message) = searching
              ? (
                  'Sin resultados',
                  'No hay productos que coincidan con "${filter.query}".',
                )
              : switch (filter.filter) {
                  InventoryFilter.todos => (
                    'Agrega tu primer producto',
                    'Registra lo que vendes para controlar stock y precios.',
                  ),
                  InventoryFilter.porReponer => (
                    'Nada por reponer',
                    'Todos tus productos están sobre su stock mínimo.',
                  ),
                  InventoryFilter.porVencer => (
                    'Nada por vencer',
                    'Ningún lote vence pronto. El vencimiento se anota al '
                        'registrar la compra.',
                  ),
                  InventoryFilter.agotados => (
                    'Nada agotado',
                    'Todos tus productos tienen stock.',
                  ),
                };
          final firstProduct =
              !searching && filter.filter == InventoryFilter.todos;
          // En el celular, la barra inferior tapa el final de la pantalla.
          return Padding(
            padding: EdgeInsets.only(bottom: mobile ? 110 : 0),
            child: EmptyState(
              icon: Icons.inventory_2_outlined,
              title: title,
              message: message,
              actionLabel: firstProduct ? 'Nuevo producto' : null,
              actionIcon: Icons.add_rounded,
              onAction: _newProduct,
            ),
          );
        }
        if (c.maxWidth >= InventarioPage.tableWidth) {
          return _InventoryTable(sections: sections);
        }
        if (mobile) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              CaseritoSpacing.md,
              CaseritoSpacing.xs,
              CaseritoSpacing.md,
              120,
            ),
            children: [
              for (final (cat, items) in sections) ...[
                _SectionHeader(category: cat, count: items.length),
                const SizedBox(height: CaseritoSpacing.xs),
                ProductList(items: items),
              ],
            ],
          );
        }
        final columns = c.maxWidth >= 600 ? 2 : 1;
        return ListView(
          padding: EdgeInsets.fromLTRB(
            CaseritoSpacing.lg,
            CaseritoSpacing.xs,
            CaseritoSpacing.lg,
            mobile ? 120 : CaseritoSpacing.xl,
          ),
          children: [
            for (final (si, (cat, items)) in sections.indexed) ...[
              if (si > 0) const SizedBox(height: CaseritoSpacing.lg),
              _SectionHeader(category: cat, count: items.length),
              const SizedBox(height: CaseritoSpacing.sm),
              _CardGrid(columns: columns, items: items),
            ],
          ],
        );
      },
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            _searchFocus.requestFocus(),
        const SingleActivator(LogicalKeyboardKey.keyN, control: true):
            _newProduct,
      },
      // Foco propio para que los atajos funcionen al entrar a la sección.
      child: Focus(
        autofocus: true,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              controls,
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

class _FictitiousNote extends StatelessWidget {
  const _FictitiousNote();

  @override
  Widget build(BuildContext context) {
    final tone = context.statusColors.expiring;
    return Row(
      children: [
        Icon(Icons.science_outlined, size: 18, color: tone.foreground),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            'Modo desarrollo · datos ficticios',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: tone.foreground),
          ),
        ),
      ],
    );
  }
}

/// Secciones: "Todas" y una pastilla por categoría, con su icono y color.
class _CategoryBar extends ConsumerWidget {
  const _CategoryBar({required this.searching});

  final bool searching;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoriesProvider);
    final all = ref.watch(inventoryProvider);
    final selected = ref.watch(inventoryFilterProvider).category;
    final ctrl = ref.read(inventoryFilterProvider.notifier);
    final theme = Theme.of(context);

    Widget pill({
      required String label,
      required bool isSelected,
      required VoidCallback onTap,
      IconData? icon,
      Color? iconColor,
      int? count,
    }) => Padding(
      padding: const EdgeInsets.only(right: CaseritoSpacing.xs, bottom: 6),
      child: NeuPressable(
        onPressed: onTap,
        selected: isSelected,
        semanticLabel: '$label${count != null ? ', $count productos' : ''}',
        radius: CaseritoRadii.pill,
        level: 1,
        minSize: const Size(48, 46),
        padding: const EdgeInsets.symmetric(horizontal: CaseritoSpacing.md),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Text(
                '$count',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return Opacity(
      // Al buscar, la búsqueda es general: las secciones quedan atenuadas.
      opacity: searching ? 0.5 : 1,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            pill(
              label: 'Todas',
              isSelected: selected == null,
              onTap: () => ctrl.setCategory(null),
              icon: Icons.apps_rounded,
              iconColor: theme.colorScheme.primary,
            ),
            for (final c in cats)
              Builder(
                builder: (context) {
                  final tone = context.categories.of(c);
                  return pill(
                    label: c,
                    isSelected: selected == c,
                    onTap: () => ctrl.setCategory(selected == c ? null : c),
                    icon: tone.icon,
                    iconColor: tone.foreground,
                    count: all.where((t) => t.category == c).length,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusFilterBar extends ConsumerWidget {
  const _StatusFilterBar({required this.singleRow});

  /// Celular: una sola fila que se desliza, para dejar sitio a la lista.
  final bool singleRow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(inventoryFilterProvider).filter;
    final ctrl = ref.read(inventoryFilterProvider.notifier);
    final status = context.statusColors;
    final shelf = context.shelf;
    StatusTone toneOf(StockStatus st) => !singleRow
        ? status.of(st)
        : st == StockStatus.out
        ? shelf.critical
        : shelf.low;
    final items = [
      (InventoryFilter.porReponer, 'Por reponer', StockStatus.low),
      (InventoryFilter.porVencer, 'Por vencer', StockStatus.expiring),
      (InventoryFilter.agotados, 'Agotados', StockStatus.out),
    ];
    final chips = [
      for (final (f, label, st) in items)
        FilterChip(
          label: Text(label),
          avatar: Icon(st.icon, size: 18, color: toneOf(st).foreground),
          selected: current == f,
          showCheckmark: false,
          selectedColor: toneOf(st).background,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          onSelected: (on) {
            // En el celular el filtro busca en toda la bodega, no solo en
            // el cajón abierto.
            if (singleRow) ctrl.setCategory(null);
            ctrl.setFilter(on ? f : InventoryFilter.todos);
          },
        ),
    ];
    if (!singleRow) {
      return Wrap(
        spacing: CaseritoSpacing.xs,
        runSpacing: CaseritoSpacing.xs,
        children: chips,
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(spacing: CaseritoSpacing.xs, children: chips),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.category, required this.count});

  final String category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final tone = context.categories.of(category);
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: tone.background,
              shape: BoxShape.circle,
            ),
            child: Icon(tone.icon, size: 18, color: tone.foreground),
          ),
          const SizedBox(width: CaseritoSpacing.sm),
          Text(category, style: theme.textTheme.titleLarge),
          const SizedBox(width: CaseritoSpacing.xs),
          Text(
            '$count',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.columns, required this.items});

  final int columns;
  final List<ProductType> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const gap = CaseritoSpacing.md;
        final w = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final t in items)
              SizedBox(
                width: w,
                child: _TypeCard(type: t),
              ),
          ],
        );
      },
    );
  }
}

/// Tarjeta de un tipo de producto: foto o ilustración, nombre con serifa,
/// presentaciones y rango de precios.
class _TypeCard extends ConsumerWidget {
  const _TypeCard({required this.type});

  final ProductType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = ref.watch(clockProvider)();
    final status = type.statusAt(now);
    // Color según cuánto queda: crema, naranja crema o rojo crema (suaves).
    final level = type.stockLevel;
    final tones = context.statusColors;
    final levelTone = switch (level) {
      StockLevel.ok => null,
      StockLevel.low => tones.low,
      StockLevel.critical => tones.out,
    };
    // Una línea por presentación: "500 ml   Stock: 3 unid.". Los sacos de
    // peso aproximado se ven "≈ 48 kg (± 1 kg)".
    final lots = ref.watch(lotsProvider);
    String stockOf(Presentation p) {
      if (p.stock <= 0) return 'Agotado';
      final tol = openTolerance(lots, p.id);
      final q = '${formatQuantity(p.stock)} ${p.unit.short}';
      return tol > 0
          ? 'Stock: ≈ $q (± ${formatQuantity(tol)} ${p.unit.short})'
          : 'Stock: $q';
    }

    Color? toneOf(Presentation p) => switch (p.stockLevel) {
      StockLevel.ok => null,
      StockLevel.low => tones.low.foreground,
      StockLevel.critical => tones.out.foreground,
    };

    return Semantics(
      button: true,
      label:
          '${type.displayName}, '
          '${[for (final p in type.presentations) '${p.label.isEmpty ? 'Unidad' : p.label}: ${stockOf(p)}'].join(', ')}'
          '${status != StockStatus.normal ? ', ${status.label}' : ''}',
      excludeSemantics: true,
      child: NeuSurface(
        level: 1.5,
        radius: CaseritoRadii.lg,
        color: levelTone == null
            ? null
            : Color.lerp(context.depth.base, levelTone.background, 0.8),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => context.go('/inventario/${type.id}'),
            borderRadius: CaseritoRadii.card,
            child: Padding(
              padding: const EdgeInsets.all(CaseritoSpacing.sm),
              child: Row(
                children: [
                  ProductImage(type: type, size: 72),
                  const SizedBox(width: CaseritoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          type.displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: CaseritoTypography.serif(20)
                              .copyWith(color: scheme.onSurface),
                        ),
                        const SizedBox(height: 4),
                        for (final p in type.presentations)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 2),
                            // El stock toma lo que necesita y el nombre de la
                            // presentación el resto; ambos centrados en la
                            // línea aunque el nombre ocupe dos renglones.
                            child: LayoutBuilder(
                              builder: (context, c) => Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.label.isEmpty ? 'Unidad' : p.label,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: CaseritoSpacing.sm),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: c.maxWidth * 0.65,
                                    ),
                                    // En un solo renglón: si no entra, se
                                    // achica un poco en vez de partirse.
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        stockOf(p),
                                        maxLines: 1,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  toneOf(p) ?? scheme.onSurface,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (status != StockStatus.normal) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: CaseritoSpacing.xs,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              // Casi agotado: la etiqueta va en rojo, como la
                              // tarjeta.
                              if (status == StockStatus.low &&
                                  level == StockLevel.critical)
                                const StatusChip(
                                  status: StockStatus.out,
                                  label: 'Por agotarse',
                                )
                              else if (status != StockStatus.normal)
                                StatusChip(status: status),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: CaseritoSpacing.xs),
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

/// Escritorio: tabla agrupada por tipo, una fila por presentación.
class _InventoryTable extends ConsumerWidget {
  const _InventoryTable({required this.sections});

  final List<(String, List<ProductType>)> sections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = ref.watch(clockProvider)();
    final headStyle = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    Widget cells(List<Widget> children, {double height = 52}) => SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(flex: 5, child: children[0]),
          Expanded(flex: 2, child: children[1]),
          Expanded(flex: 2, child: children[2]),
          Expanded(flex: 2, child: children[3]),
          Expanded(flex: 3, child: children[4]),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CaseritoSpacing.lg,
        CaseritoSpacing.xs,
        CaseritoSpacing.lg,
        CaseritoSpacing.lg,
      ),
      child: NeuSurface(
        level: 2,
        radius: 24,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CaseritoSpacing.lg,
              ),
              child: cells([
                Text('Producto · presentación', style: headStyle),
                Text('Precio', style: headStyle),
                Text('Stock', style: headStyle),
                Text('Mínimo', style: headStyle),
                Text('Estado', style: headStyle),
              ], height: 48),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: CaseritoSpacing.lg,
                  vertical: CaseritoSpacing.xs,
                ),
                children: [
                  for (final (cat, items) in sections) ...[
                    Padding(
                      padding: const EdgeInsets.only(
                        top: CaseritoSpacing.sm,
                        bottom: CaseritoSpacing.xs,
                      ),
                      child: _SectionHeader(category: cat, count: items.length),
                    ),
                    for (final t in items) ...[
                      Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          onTap: () => context.go('/inventario/${t.id}'),
                          borderRadius: BorderRadius.circular(CaseritoRadii.md),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                ProductImage(type: t, size: 44),
                                const SizedBox(width: CaseritoSpacing.sm),
                                Expanded(
                                  child: Text(
                                    t.displayName,
                                    style: CaseritoTypography.serif(18)
                                        .copyWith(color: scheme.onSurface),
                                  ),
                                ),
                                Text(
                                  'Ver ficha',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: scheme.primary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      for (final p in t.presentations)
                        Padding(
                          padding: const EdgeInsets.only(left: 56),
                          child: cells([
                            Text(
                              p.label.isEmpty ? 'Unidad' : p.label,
                              style: theme.textTheme.bodyLarge,
                            ),
                            Text(
                              '${formatCents(p.priceCents)}'
                              '${p.unit.decimals ? ' /${p.unit.short}' : ''}',
                              style: CaseritoTypography.money(context, 16),
                            ),
                            Text(
                              '${formatQuantity(p.stock)} ${p.unit.short}',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              formatQuantity(p.minStock),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: StatusChip(status: t.statusOf(p, now)),
                            ),
                          ]),
                        ),
                      const Divider(),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
