import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/formatting/texto.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/router/destinations.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../domain/carrito.dart';
import '../domain/producto_venta.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../../inventario/presentation/widgets/product_image.dart';
import '../../fiados/presentation/fiados_controller.dart';
import 'venta_controller.dart';
import 'widgets/cart_panel.dart';
import 'widgets/cobro_sheet.dart';
import 'widgets/product_tile.dart';
import 'widgets/quantity_sheet.dart';

/// Nueva venta. Pensada para ser rápida:
/// - Móvil: grilla de productos grandes; un toque agrega. La barra inferior
///   muestra el total y "Cobrar" siempre a la vista (una mano).
/// - Escritorio: buscador con foco permanente (escribir + Enter agrega el
///   primer resultado; un lector de códigos funciona igual), venta a la
///   derecha. F12 o Ctrl+Enter cobra; Esc limpia la búsqueda.
/// Vender 3 productos: 3 toques + Cobrar + Monto exacto = 5 toques.
class NuevaVentaPage extends ConsumerStatefulWidget {
  const NuevaVentaPage({super.key});

  /// Ancho a partir del cual la venta va en un panel lateral fijo.
  /// (Pensado también para Windows con escalado de pantalla al 125 % o
  /// 150 %, donde el ancho lógico es menor que el de la ventana.)
  static const twoPaneWidth = 720.0;

  @override
  ConsumerState<NuevaVentaPage> createState() => _NuevaVentaPageState();
}

class _NuevaVentaPageState extends ConsumerState<NuevaVentaPage> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode(debugLabel: 'buscador-venta');
  bool _wide = false;

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  SaleController get _sale => ref.read(saleControllerProvider.notifier);

  void _toast(String text, {SnackBarAction? action, bool success = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              if (success) ...[
                const SuccessCheck(size: 26),
                const SizedBox(width: CaseritoSpacing.sm),
              ],
              Expanded(child: Text(text)),
            ],
          ),
          action: action,
        ),
      );
  }

  Future<void> _addProduct(SaleProduct p) async {
    if (p.unit.decimals) {
      final q = await showQuantitySheet(context, p);
      if (q != null && q > 0) _sale.add(p, q);
    } else {
      HapticFeedback.selectionClick();
      _sale.add(p);
    }
    if (_wide) _searchFocus.requestFocus();
  }

  Future<void> _askQuantity(SaleProduct p) async {
    final current = ref.read(saleControllerProvider).lineFor(p)?.quantity;
    final q = await showQuantitySheet(context, p, current: current);
    if (q != null) _sale.setQuantity(p, q);
  }

  void _clearSearch() {
    _search.clear();
    ref.read(saleQueryProvider.notifier).clear();
  }

  Future<void> _submitSearch(String text) async {
    final t = text.trim();
    if (t.isEmpty) return;
    if (looksLikeBarcode(t)) {
      final p = _sale.addByBarcode(t);
      if (p == null) _toast('No hay ningún producto con el código $t.');
      _clearSearch();
      _searchFocus.requestFocus();
      return;
    }
    final results = ref.read(saleResultsProvider);
    if (results.isEmpty) return;
    _clearSearch();
    await _addProduct(results.first);
  }

  Future<void> _charge() async {
    final cart = ref.read(saleControllerProvider);
    if (cart.isEmpty) return;
    final result = await showCobroSheet(context, cart.totalCents);
    if (result == null || !mounted) return;
    final sale = await _sale.checkout(
      receivedCents: result.fiadoCustomerId == null
          ? result.receivedCents
          : null,
      fiadoCustomerId: result.fiadoCustomerId,
    );
    if (sale == null || !mounted) return;
    final undo = SnackBarAction(label: 'Deshacer', onPressed: _sale.undoLast);
    if (result.fiadoCustomerId != null) {
      final account = ref
          .read(fiadosProvider.notifier)
          .accountOf(result.fiadoCustomerId!);
      _toast(
        'Fiado a ${account?.customer.name ?? 'cliente'} · '
        '${formatCents(sale.totalCents)} · '
        'debe ${formatCents(account?.balanceCents ?? sale.totalCents)}',
        action: undo,
        success: true,
      );
    } else {
      final change = changeCents(
        totalCents: sale.totalCents,
        receivedCents: result.receivedCents,
      );
      _toast(
        'Venta registrada · ${formatCents(sale.totalCents)}'
        '${change != null && change > 0 ? ' · Vuelto ${formatCents(change)}' : ''}',
        action: undo,
        success: true,
      );
    }
    if (_wide) _searchFocus.requestFocus();
  }

  Future<void> _openScan() async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      // Sobre toda la app (también sobre la barra de navegación).
      useRootNavigator: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      useSafeArea: true,
      builder: (context) => const _ManualCodeSheet(),
    );
    if (code != null && code.isNotEmpty) await _submitSearch(code);
  }

  void _openCartSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      // Sobre toda la app (también sobre la barra de navegación).
      useRootNavigator: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      useSafeArea: true,
      builder: (sheetContext) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            CaseritoSpacing.lg,
            0,
            CaseritoSpacing.lg,
            CaseritoSpacing.lg,
          ),
          child: Consumer(
            builder: (context, ref, _) => _cartPanel(
              ref.watch(saleControllerProvider),
              onCharge: () {
                Navigator.of(sheetContext).pop();
                _charge();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _cartPanel(Cart cart, {VoidCallback? onCharge}) => CartPanel(
    cart: cart,
    showChargeShortcut: _wide,
    onSetQuantity: _sale.setQuantity,
    onEditQuantity: (l) => _askQuantity(l.product),
    onRemove: _sale.remove,
    onClear: _sale.clear,
    onCharge: onCharge ?? _charge,
  );

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(saleCatalogProvider);
    final cart = ref.watch(saleControllerProvider);

    if (catalog.isEmpty) {
      return SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PageHeader(title: 'Nueva venta'),
            Expanded(
              child: EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'Aún no hay productos',
                message: 'Registra tus productos para empezar a vender.',
                actionLabel: 'Ir a Inventario',
                onAction: () => context.go(AppDestination.inventario.path),
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        _wide = constraints.maxWidth >= NuevaVentaPage.twoPaneWidth;
        final catalogPane = _CatalogPane(
          search: _search,
          searchFocus: _searchFocus,
          autofocus: _wide,
          onSubmit: _submitSearch,
          onScan: _openScan,
          onTapProduct: _addProduct,
          onLongPressProduct: _askQuantity,
          cart: cart,
          bottomPadding: _wide ? CaseritoSpacing.xl : CaseritoSpacing.md,
        );

        if (_wide) {
          return CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.f12): _charge,
              const SingleActivator(LogicalKeyboardKey.enter, control: true):
                  _charge,
              const SingleActivator(LogicalKeyboardKey.escape): _clearSearch,
            },
            child: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: catalogPane),
                  SizedBox(
                    // Panel de venta: 42 % del ancho, entre 340 y 440 px.
                    width: (constraints.maxWidth * 0.42).clamp(340, 440),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        0,
                        CaseritoSpacing.md,
                        CaseritoSpacing.md,
                        CaseritoSpacing.md,
                      ),
                      child: NeuSurface(
                        level: 2,
                        radius: 26,
                        padding: const EdgeInsets.all(CaseritoSpacing.lg),
                        child: _cartPanel(cart),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // La barra de la venta va debajo de la lista (no encima), así
        // ningún producto queda tapado. En el móvil, el relleno inferior ya
        // incluye la barra de navegación flotante.
        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(child: catalogPane),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  CaseritoSpacing.sm,
                  CaseritoSpacing.xs,
                  CaseritoSpacing.sm,
                  screenSizeOf(context) == ScreenSize.mobile
                      ? MediaQuery.paddingOf(context).bottom +
                            CaseritoSpacing.sm
                      : CaseritoSpacing.md,
                ),
                child: _CartSummaryBar(
                  cart: cart,
                  onOpen: _openCartSheet,
                  onCharge: _charge,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CatalogPane extends ConsumerWidget {
  const _CatalogPane({
    required this.search,
    required this.searchFocus,
    required this.autofocus,
    required this.onSubmit,
    required this.onScan,
    required this.onTapProduct,
    required this.onLongPressProduct,
    required this.cart,
    required this.bottomPadding,
  });

  final TextEditingController search;
  final FocusNode searchFocus;
  final bool autofocus;
  final ValueChanged<String> onSubmit;
  final VoidCallback onScan;
  final ValueChanged<SaleProduct> onTapProduct;
  final ValueChanged<SaleProduct> onLongPressProduct;
  final Cart cart;
  final double bottomPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final results = ref.watch(saleResultsProvider);
    final query = ref.watch(saleQueryProvider);
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(title: 'Nueva venta'),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            CaseritoSpacing.lg,
            0,
            CaseritoSpacing.lg,
            CaseritoSpacing.md,
          ),
          child: Row(
            children: [
              Expanded(
                child: NeuWell(
                  radius: CaseritoRadii.lg,
                  child: TextField(
                    controller: search,
                    focusNode: searchFocus,
                    autofocus: autofocus,
                    textInputAction: TextInputAction.search,
                    onChanged: ref.read(saleQueryProvider.notifier).set,
                    onSubmitted: onSubmit,
                    style: theme.textTheme.bodyLarge,
                    decoration: InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: autofocus
                          ? 'Buscar o escanear código · Enter agrega'
                          : 'Buscar producto o código',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpiar búsqueda',
                              onPressed: () {
                                search.clear();
                                ref.read(saleQueryProvider.notifier).clear();
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: CaseritoSpacing.md,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: CaseritoSpacing.sm),
              NeuPressable(
                onPressed: onScan,
                semanticLabel: 'Escanear código',
                tooltip: 'Escanear código',
                radius: CaseritoRadii.lg,
                minSize: const Size(56, 56),
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Sin resultados',
                  message: 'No hay productos que coincidan con "$query".',
                )
              : GridView.builder(
                  padding: EdgeInsets.fromLTRB(
                    CaseritoSpacing.lg,
                    CaseritoSpacing.xs,
                    CaseritoSpacing.lg,
                    bottomPadding,
                  ),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 210,
                    mainAxisExtent: 150 * (scale < 1 ? 1 : scale),
                    crossAxisSpacing: CaseritoSpacing.md,
                    mainAxisSpacing: CaseritoSpacing.md,
                  ),
                  itemCount: results.length,
                  itemBuilder: (context, i) {
                    final p = results[i];
                    final type = p.typeId == null
                        ? null
                        : ref.read(inventoryProvider.notifier).byId(p.typeId!);
                    return ProductTile(
                      image: type == null
                          ? null
                          : ProductImage(type: type, size: 44, ring: false),
                      product: p,
                      inCart: cart.lineFor(p)?.quantity ?? 0,
                      onTap: () => onTapProduct(p),
                      onLongPress: () => onLongPressProduct(p),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Barra fija del móvil: cuántos productos, total y "Cobrar".
class _CartSummaryBar extends StatelessWidget {
  const _CartSummaryBar({
    required this.cart,
    required this.onOpen,
    required this.onCharge,
  });

  final Cart cart;
  final VoidCallback onOpen;
  final VoidCallback onCharge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return NeuSurface(
      level: 3,
      radius: 24,
      padding: const EdgeInsets.all(CaseritoSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label:
                  'Ver venta: ${cart.itemCount} productos, '
                  '${formatCents(cart.totalCents)}',
              excludeSemantics: true,
              child: InkWell(
                onTap: onOpen,
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: CaseritoSpacing.sm,
                    vertical: CaseritoSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              cart.isEmpty
                                  ? 'Venta vacía'
                                  : '${cart.itemCount} '
                                        '${cart.itemCount == 1 ? 'producto' : 'productos'}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_up_rounded,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                      // El total sube suave al cambiar (confirma que se
                      // agregó), sin demorar nada.
                      AnimatedSwitcher(
                        duration: CaseritoMotion.fast,
                        switchInCurve: CaseritoMotion.out,
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.25),
                              end: Offset.zero,
                            ).animate(a),
                            child: child,
                          ),
                        ),
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.centerLeft,
                          children: [?current],
                        ),
                        child: FittedBox(
                          key: ValueKey(cart.totalCents),
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            formatCents(cart.totalCents),
                            style: CaseritoTypography.money(context, 24),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          MoneyButton(
            label: 'Cobrar',
            icon: Icons.payments_outlined,
            onPressed: cart.isEmpty ? null : onCharge,
          ),
        ],
      ),
    );
  }
}

/// Escaneo: un lector de códigos USB o Bluetooth escribe el código y
/// presiona Enter, así que basta con un campo enfocado. (La cámara del
/// celular necesita un paquete adicional; se propone aparte.)
class _ManualCodeSheet extends StatefulWidget {
  const _ManualCodeSheet();

  @override
  State<_ManualCodeSheet> createState() => _ManualCodeSheetState();
}

class _ManualCodeSheetState extends State<_ManualCodeSheet> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        CaseritoSpacing.lg,
        0,
        CaseritoSpacing.lg,
        CaseritoSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Escanear código', style: theme.textTheme.titleLarge),
          const SizedBox(height: CaseritoSpacing.xs),
          Text(
            'Usa tu lector de códigos o escribe el número que está bajo las '
            'barras.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Código de barras',
              prefixIcon: Icon(Icons.qr_code_2_rounded),
            ),
            onSubmitted: (v) => Navigator.of(context).pop(v.trim()),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          PrimaryButton(
            label: 'Agregar',
            icon: Icons.add_rounded,
            expand: true,
            onPressed: () => Navigator.of(context).pop(_code.text.trim()),
          ),
        ],
      ),
    );
  }
}
