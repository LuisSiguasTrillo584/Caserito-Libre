import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/fechas.dart';
import '../../../core/formatting/soles.dart';
import '../../../core/formatting/texto.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../inventario/domain/producto.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../../inventario/presentation/widgets/product_image.dart';
import '../domain/lista_compras.dart';
import 'compras_controller.dart';
import 'lista_compras_controller.dart';

/// Lista de compras para ir al mercado o al mayorista. Se llena sola con lo
/// que está en stock bajo o agotado; se marca lo comprado con un toque.
class ListaComprasPage extends ConsumerStatefulWidget {
  const ListaComprasPage({super.key});

  @override
  ConsumerState<ListaComprasPage> createState() => _ListaComprasPageState();
}

class _ListaComprasPageState extends ConsumerState<ListaComprasPage> {
  final _add = TextEditingController();
  final _addFocus = FocusNode(debugLabel: 'agregar-compra');
  String _q = '';

  @override
  void dispose() {
    _add.dispose();
    _addFocus.dispose();
    super.dispose();
  }

  ShoppingListController get _ctrl => ref.read(shoppingListProvider.notifier);

  void _toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Coincidencias del inventario para lo que se está escribiendo.
  List<(ProductType, Presentation)> _matches() {
    final q = normalizeForSearch(_q);
    if (q.length < 2) return const [];
    final result = <(ProductType, Presentation)>[];
    for (final t in ref.read(inventoryProvider)) {
      for (final p in t.presentations) {
        final hay = normalizeForSearch('${t.name} ${p.label}');
        if (q.split(RegExp(r'\s+')).every(hay.contains)) result.add((t, p));
      }
    }
    return result.take(6).toList();
  }

  void _addFree() {
    final text = _add.text.trim();
    if (text.isEmpty) return;
    final m = _matches();
    if (m.isNotEmpty) {
      _addMatch(m.first.$1, m.first.$2);
      return;
    }
    _ctrl.addFreeText(text);
    _clearAdd();
  }

  void _addMatch(ProductType t, Presentation p) {
    _ctrl.addPresentation(t, p);
    _clearAdd();
  }

  void _clearAdd() {
    _add.clear();
    setState(() => _q = '');
    _addFocus.requestFocus();
  }

  Future<void> _share() async {
    final text = shoppingListText(ref.read(shoppingListProvider).items);
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _toast('Lista copiada. Pégala en WhatsApp o en tus notas.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final items = ref.watch(shoppingListProvider).items;
    final mobile = screenSizeOf(context) == ScreenSize.mobile;
    final suggested = items.where((i) => i.suggested && !i.checked).toList();
    final mine = items.where((i) => !i.suggested && !i.checked).toList();
    final done = items.where((i) => i.checked).toList();
    final matches = _matches();

    Widget sectionTitle(String text, {String? help, Widget? trailing}) =>
        Padding(
          padding: const EdgeInsets.only(
            top: CaseritoSpacing.lg,
            bottom: CaseritoSpacing.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(text, style: theme.textTheme.titleLarge),
                    ),
                    if (help != null)
                      Text(
                        help,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: mobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(
            title: 'Lista de compras',
            subtitle:
                '${suggested.length + mine.length} por comprar · '
                '${done.length} comprados',
            actions: [
              if (!mobile) ...[
                PrimaryButton(
                  label: 'Registrar compra',
                  icon: Icons.inventory_rounded,
                  onPressed: () => context.go('/compras/registrar'),
                ),
                const SizedBox(width: CaseritoSpacing.sm),
              ],
              Tooltip(
                message: 'Copiar la lista para compartirla',
                child: NeuPressable(
                  onPressed: _share,
                  semanticLabel: 'Copiar la lista para compartirla',
                  shape: BoxShape.circle,
                  minSize: const Size.square(52),
                  child: Icon(Icons.ios_share_rounded, color: scheme.primary),
                ),
              ),
            ],
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 860),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CaseritoSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NeuWell(
                      radius: CaseritoRadii.lg,
                      child: TextField(
                        controller: _add,
                        focusNode: _addFocus,
                        textInputAction: TextInputAction.done,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (v) => setState(() => _q = v),
                        onSubmitted: (_) => _addFree(),
                        style: theme.textTheme.bodyLarge,
                        decoration: InputDecoration(
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: 'Agregar: arroz, bolsas, foco…',
                          prefixIcon: const Icon(Icons.add_rounded),
                          suffixIcon: _q.trim().isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Agregar a la lista',
                                  onPressed: _addFree,
                                  icon: const Icon(Icons.check_rounded),
                                ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: CaseritoSpacing.md,
                          ),
                        ),
                      ),
                    ),
                    if (matches.isNotEmpty) ...[
                      const SizedBox(height: CaseritoSpacing.xs),
                      Wrap(
                        spacing: CaseritoSpacing.xs,
                        runSpacing: CaseritoSpacing.xs,
                        children: [
                          for (final (t, p) in matches)
                            ActionChip(
                              avatar: const Icon(Icons.add_rounded, size: 18),
                              label: Text(t.saleNameFor(p)),
                              materialTapTargetSize:
                                  MaterialTapTargetSize.padded,
                              onPressed: () => _addMatch(t, p),
                            ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.edit_note_rounded,
                              size: 18,
                            ),
                            label: Text('Solo "${_q.trim()}"'),
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            onPressed: () {
                              _ctrl.addFreeText(_q);
                              _clearAdd();
                            },
                          ),
                        ],
                      ),
                    ],
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: CaseritoSpacing.xxl),
                        child: EmptyState(
                          icon: Icons.checklist_rounded,
                          title: 'No falta nada',
                          message:
                              'Cuando algo quede en stock bajo, aparecerá aquí '
                              'solo. También puedes agregar lo que quieras.',
                        ),
                      ),
                    if (suggested.isNotEmpty) ...[
                      sectionTitle(
                        'Sugeridos por stock bajo',
                        help: 'Para volver al doble del stock mínimo.',
                      ),
                      for (final i in suggested) _ItemRow(item: i),
                    ],
                    if (mine.isNotEmpty) ...[
                      sectionTitle('Agregados por ti'),
                      for (final i in mine) _ItemRow(item: i),
                    ],
                    if (done.isNotEmpty) ...[
                      sectionTitle(
                        'Comprados',
                        help:
                            'Regístralos con su costo y vencimiento para que '
                            'entren al stock.',
                        trailing: TextButton.icon(
                          onPressed: () {
                            _ctrl.clearChecked();
                            _toast('Comprados quitados de la lista');
                          },
                          icon: const Icon(Icons.clear_all_rounded),
                          label: const Text('Quitar'),
                        ),
                      ),
                      for (final i in done) _ItemRow(item: i),
                      const SizedBox(height: CaseritoSpacing.xs),
                      PrimaryButton(
                        label: 'Registrar lo comprado (${done.length})',
                        icon: Icons.inventory_rounded,
                        expand: true,
                        onPressed: () =>
                            context.go('/compras/registrar?desdeLista=1'),
                      ),
                    ],
                    if (mobile) ...[
                      const SizedBox(height: CaseritoSpacing.lg),
                      SecondaryButton(
                        label: 'Registrar una compra',
                        icon: Icons.inventory_rounded,
                        expand: true,
                        onPressed: () => context.go('/compras/registrar'),
                      ),
                    ],
                    const _RecentPurchases(),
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

/// Últimas compras registradas.
class _RecentPurchases extends ConsumerWidget {
  const _RecentPurchases();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchases = ref.watch(purchasesProvider).purchases;
    if (purchases.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: CaseritoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Últimas compras', style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          for (final p in purchases.take(5))
            Padding(
              padding: const EdgeInsets.only(bottom: CaseritoSpacing.sm),
              child: NeuSurface(
                level: 1,
                radius: CaseritoRadii.md,
                padding: const EdgeInsets.all(CaseritoSpacing.md),
                child: Row(
                  children: [
                    Icon(Icons.receipt_long_outlined, color: scheme.primary),
                    const SizedBox(width: CaseritoSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${p.supplier ?? 'Compra'} · ${fechaLarga(p.date)}',
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            p.lines
                                .map(
                                  (l) =>
                                      '${formatQuantity(l.saleQuantity)} ${l.saleUnitShort} '
                                      '${l.productName.replaceAll(' (ficticio)', '')}',
                                )
                                .join(', '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: CaseritoSpacing.sm),
                    Text(
                      formatCents(p.totalCents),
                      style: CaseritoTypography.money(context, 17),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.item});

  final ShoppingItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ctrl = ref.read(shoppingListProvider.notifier);
    final i = item;
    final type = i.typeId == null
        ? null
        : ref.watch(inventoryProvider.notifier).byId(i.typeId!);
    Presentation? pres;
    if (type != null) {
      for (final p in type.presentations) {
        if (p.id == i.presentationId) pres = p;
      }
    }
    final now = ref.watch(clockProvider)();
    final step = i.unitShort == 'kg' || i.unitShort == 'L' ? 0.5 : 1.0;
    final qty = '${formatQuantity(i.quantity)} ${i.unitShort}';

    return Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.sm),
      child: Dismissible(
        key: ValueKey(i.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => ctrl.remove(i.id),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: CaseritoSpacing.lg),
          decoration: BoxDecoration(
            color: context.statusColors.out.background,
            borderRadius: CaseritoRadii.card,
          ),
          child: Icon(Icons.delete_outline_rounded, color: scheme.error),
        ),
        child: AnimatedOpacity(
          // Lo comprado se atenúa, pero sigue legible.
          opacity: i.checked ? 0.65 : 1,
          duration: CaseritoMotion.fast,
          child: NeuSurface(
            level: i.checked ? 0.5 : 1.5,
            radius: CaseritoRadii.lg,
            padding: const EdgeInsets.all(CaseritoSpacing.sm),
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  NeuPressable(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      ctrl.toggle(i.id);
                    },
                    selected: i.checked,
                    semanticLabel:
                        '${i.checked ? 'Comprado' : 'Marcar como comprado'}: '
                        '${i.name}',
                    shape: BoxShape.circle,
                    level: 1.5,
                    minSize: const Size.square(48),
                    child: AnimatedSwitcher(
                      duration: CaseritoMotion.fast,
                      child: i.checked
                          ? Icon(
                              Icons.check_rounded,
                              key: const ValueKey(true),
                              color: context.brand.positive,
                              size: 28,
                            )
                          // Aro visible: se reconoce como casilla por marcar.
                          : Container(
                              key: const ValueKey(false),
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: scheme.outline,
                                  width: 2,
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: CaseritoSpacing.sm),
                  // En pantallas angostas se omite la foto para dar espacio
                  // al nombre y a la cantidad.
                  if (type != null && box.maxWidth >= 420) ...[
                    ProductImage(type: type, size: 44, ring: false),
                    const SizedBox(width: CaseritoSpacing.sm),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          i.name.replaceAll(' (ficticio)', ''),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            decoration: i.checked
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (pres != null)
                          Text(
                            'Quedan ${formatQuantity(pres.stock)} ${pres.unit.short}'
                            '${pres.minStock > 0 ? ' · mín. ${formatQuantity(pres.minStock)}' : ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        if (pres != null &&
                            !i.checked &&
                            type!.statusOf(pres, now) !=
                                StockStatus.normal) ...[
                          const SizedBox(height: 4),
                          StatusChip(status: type.statusOf(pres, now)),
                        ],
                        const SizedBox(height: 6),
                        // Cantidad en su propia línea: cabe en cualquier
                        // celular, con teclas grandes.
                        if (!i.checked)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _Step(
                                icon: Icons.remove_rounded,
                                label: 'Menos ${i.name}',
                                onTap: () =>
                                    ctrl.setQuantity(i.id, i.quantity - step),
                              ),
                              ConstrainedBox(
                                constraints: const BoxConstraints(minWidth: 72),
                                child: Text(
                                  qty,
                                  textAlign: TextAlign.center,
                                  style: CaseritoTypography.money(context, 16),
                                ),
                              ),
                              _Step(
                                icon: Icons.add_rounded,
                                label: 'Más ${i.name}',
                                onTap: () =>
                                    ctrl.setQuantity(i.id, i.quantity + step),
                              ),
                            ],
                          )
                        else
                          Text(
                            qty,
                            style: CaseritoTypography.money(context, 15),
                          ),
                      ],
                    ),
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

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NeuPressable(
    onPressed: onTap,
    semanticLabel: label,
    tooltip: label,
    shape: BoxShape.circle,
    level: 1,
    child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
  );
}
