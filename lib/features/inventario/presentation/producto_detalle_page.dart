import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/router/destinations.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../compras/presentation/compras_controller.dart';
import '../domain/producto.dart';
import 'inventario_controller.dart';
import 'salidas_controller.dart';
import 'widgets/ficha_presentacion.dart';
import 'widgets/sacar_stock_sheet.dart';
import 'widgets/se_acabo_sheet.dart';
import '../domain/salida.dart';
import 'widgets/product_image.dart';

/// Ficha de producto: qué es, y por cada presentación cuánto queda, los
/// precios y cuándo vence.
class ProductoDetallePage extends ConsumerWidget {
  const ProductoDetallePage({super.key, required this.typeId});

  final String typeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(inventoryProvider);
    final type = ref.read(inventoryProvider.notifier).byId(typeId);
    final mobile = screenSizeOf(context) == ScreenSize.mobile;

    final back = IconButton(
      tooltip: 'Volver al inventario',
      onPressed: () => context.go(AppDestination.inventario.path),
      icon: const Icon(Icons.arrow_back_rounded),
    );

    if (type == null) {
      return SafeArea(
        child: Column(
          children: [
            PageHeader(title: 'Producto', leading: back),
            const Expanded(
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Producto no encontrado',
                message: 'Puede que se haya eliminado.',
              ),
            ),
          ],
        ),
      );
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: mobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(
            title: 'Ficha del producto',
            subtitle: type.category,
            leading: back,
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
                    _ProductHeader(type: type),
                    const SizedBox(height: CaseritoSpacing.lg),
                    _Presentations(type: type),
                    const SizedBox(height: CaseritoSpacing.lg),
                    _Actions(type: type),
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

/// Una debajo de otra; en pantallas anchas, de a dos.
class _Presentations extends StatelessWidget {
  const _Presentations({required this.type});

  final ProductType type;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const gap = CaseritoSpacing.lg;
      final two = c.maxWidth >= 720 && type.presentations.length > 1;
      final width = two ? (c.maxWidth - gap) / 2 : c.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final p in type.presentations)
            SizedBox(
              width: width,
              child: _Presentation(type: type, presentation: p),
            ),
        ],
      );
    },
  );
}

/// Foto chica, nombre y categoría: lo justo para saber qué producto es.
class _ProductHeader extends StatelessWidget {
  const _ProductHeader({required this.type});

  final ProductType type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        ProductImage(type: type, size: 84),
        const SizedBox(width: CaseritoSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                type.name,
                style: CaseritoTypography.serif(
                  28,
                  weight: 700,
                ).copyWith(color: theme.colorScheme.onSurface),
              ),
              if (type.isFictitious)
                Text(
                  'Dato ficticio de demostración',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: context.statusColors.expiring.foreground,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Presentation extends ConsumerWidget {
  const _Presentation({required this.type, required this.presentation});

  final ProductType type;
  final Presentation presentation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = presentation;
    final hasLots = ref
        .watch(lotsProvider)
        .any((l) => l.presentationId == p.id && l.remaining > 0);
    // A granel (kg, L): cuando se termina el saco se cierra y se ve si
    // quedó algo por explicar o si sobró.
    final canClose = p.unit.decimals && (hasLots || p.stock != 0);
    return PresentationCard(
      type: type,
      presentation: p,
      now: ref.watch(clockProvider)(),
      footer: canClose
          ? Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _closeOut(context, ref),
                icon: const Icon(Icons.inventory_outlined),
                label: Text('Se acabó ${bulkWord(p)}'),
              ),
            )
          : null,
    );
  }

  Future<void> _closeOut(BuildContext context, WidgetRef ref) async {
    final r = await showCloseOutSheet(context, type, presentation);
    if (r == null || !context.mounted) return;
    final out = r.out?.out;
    final text = out == null
        ? 'Listo: ${presentation.label} quedó en cero.'
        : out.reason == OutReason.sobrante
        ? 'Listo: se anotó que sobraron '
              '${formatQuantity(-out.quantity)} ${out.unitShort}.'
        : 'Listo: ${formatQuantity(out.quantity)} ${out.unitShort} '
              '(${out.reason.label.toLowerCase()}).';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => ref.read(stockOutsProvider.notifier).undoClose(r),
          ),
        ),
      );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.type});

  final ProductType type;

  Future<void> _takeOut(BuildContext context, WidgetRef ref) async {
    final receipt = await showStockOutSheet(context, type);
    if (receipt == null || !context.mounted) return;
    final o = receipt.out;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Listo: salieron ${formatQuantity(o.quantity)} ${o.unitShort} '
            '(${o.reason.label.toLowerCase()}).',
          ),
          action: SnackBarAction(
            label: 'Deshacer',
            onPressed: () => ref.read(stockOutsProvider.notifier).undo(receipt),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buttons = [
      MoneyButton(
        label: 'Vender',
        icon: Icons.point_of_sale_outlined,
        expand: true,
        onPressed: () => context.go(AppDestination.vender.path),
      ),
      SecondaryButton(
        label: 'Registrar compra',
        icon: Icons.add_shopping_cart_rounded,
        expand: true,
        onPressed: () => context.push(
          '${AppDestination.compras.path}/registrar?producto=${type.id}',
        ),
      ),
      SecondaryButton(
        label: 'Sacar del stock',
        icon: Icons.outbox_outlined,
        expand: true,
        onPressed: () => _takeOut(context, ref),
      ),
      PrimaryButton(
        label: 'Editar producto',
        icon: Icons.edit_outlined,
        expand: true,
        onPressed: () => context.go('/inventario/${type.id}/editar'),
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 760
          ? Row(
              children: [
                for (final (i, b) in buttons.indexed) ...[
                  if (i > 0) const SizedBox(width: CaseritoSpacing.md),
                  Expanded(child: b),
                ],
              ],
            )
          : Column(
              children: [
                for (final (i, b) in buttons.indexed) ...[
                  if (i > 0) const SizedBox(height: CaseritoSpacing.md),
                  b,
                ],
              ],
            ),
    );
  }
}
