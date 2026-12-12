import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/fechas.dart';
import '../../../core/formatting/soles.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../fiados/domain/fiado.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../fiados/presentation/widgets/fiados_widgets.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../../inventario/presentation/widgets/product_image.dart';
import '../../ventas/domain/carrito.dart';
import '../../ventas/presentation/venta_controller.dart';
import '../../ventas/presentation/widgets/cobro_sheet.dart';
import '../domain/encargo.dart';
import 'encargos_controller.dart';

/// Un encargo: qué es, para quién y para cuándo; y los pasos según su
/// estado: marcar listo, avisar, entregar y cobrar (o fiar).
class EncargoDetallePage extends ConsumerWidget {
  const EncargoDetallePage({super.key, required this.encargoId});

  final String encargoId;

  void _toast(
    BuildContext context,
    String text, {
    bool success = false,
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          action: action,
          content: Row(
            children: [
              if (success) ...[
                const SuccessCheck(size: 26),
                const SizedBox(width: CaseritoSpacing.sm),
              ],
              Expanded(child: Text(text)),
            ],
          ),
        ),
      );
  }

  /// Carrito con los productos del encargo que están en el inventario.
  Cart _cartFor(WidgetRef ref, Encargo e) {
    final catalog = {for (final p in ref.read(saleCatalogProvider)) p.id: p};
    var cart = const Cart();
    for (final i in e.items) {
      final p = catalog[i.presentationId];
      if (p != null) cart = cart.add(p, i.quantity);
    }
    return cart;
  }

  Future<void> _deliver(BuildContext context, WidgetRef ref, Encargo e) async {
    final ctrl = ref.read(encargosProvider.notifier);
    final cart = _cartFor(ref, e);
    if (cart.isEmpty) {
      final ok = await showConfirmDialog(
        context,
        title: '¿Marcar como entregado?',
        message:
            'Este encargo no tiene productos del inventario, así que no se '
            'registra venta.',
        confirmLabel: 'Entregado',
      );
      if (ok) ctrl.markDelivered(e.id);
      return;
    }
    final result = await showCobroSheet(context, cart.totalCents);
    if (result == null || !context.mounted) return;
    final sale = await ref
        .read(saleControllerProvider.notifier)
        .registerCart(
          cart,
          receivedCents: result.fiadoCustomerId == null
              ? result.receivedCents
              : null,
          fiadoCustomerId: result.fiadoCustomerId,
        );
    ctrl.markDelivered(e.id, saleId: sale.id);
    if (!context.mounted) return;
    _toast(
      context,
      '${result.fiadoCustomerId != null ? 'Entregado y fiado' : 'Entregado y cobrado'}'
      ' · ${formatCents(sale.totalCents)}',
      success: true,
      action: SnackBarAction(
        label: 'Deshacer',
        onPressed: () async {
          await ref.read(saleControllerProvider.notifier).reverseSale(sale);
          ctrl.reopen(e.id);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(encargosProvider.notifier).byId(encargoId);
    ref.watch(encargosProvider);
    final mobile = screenSizeOf(context) == ScreenSize.mobile;
    final back = IconButton(
      tooltip: 'Volver a encargos',
      onPressed: () => context.go('/encargos'),
      icon: const Icon(Icons.arrow_back_rounded),
    );
    if (e == null) {
      return SafeArea(
        child: Column(
          children: [
            PageHeader(title: 'Encargo', leading: back),
            const Expanded(
              child: EmptyState(
                icon: Icons.assignment_late_outlined,
                title: 'Encargo no encontrado',
                message: 'Puede que se haya borrado.',
              ),
            ),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brand = context.brand;
    final now = ref.watch(clockProvider)();
    final ctrl = ref.read(encargosProvider.notifier);
    final cart = _cartFor(ref, e);
    ref.watch(inventoryProvider);
    final inv = ref.read(inventoryProvider.notifier);
    final fiadoCustomer = e.customerId == null
        ? null
        : ref.watch(fiadosProvider.notifier).customerById(e.customerId!);

    final card = NeuSurface(
      level: 2.5,
      radius: 28,
      padding: const EdgeInsets.all(CaseritoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InitialsAvatar(
                customer: Customer(id: e.id, name: e.customerName),
                size: 76,
              ),
              const SizedBox(width: CaseritoSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.displayName,
                      style: CaseritoTypography.serif(
                        28,
                        weight: 500,
                      ).copyWith(color: scheme.onSurface),
                    ),
                    if (e.phone != null)
                      Text(e.phone!, style: theme.textTheme.bodyLarge),
                    Text(
                      e.status.label,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: e.status == EncargoStatus.cancelado
                            ? context.statusColors.out.foreground
                            : brand.positive,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.md),
          Row(
            children: [
              Icon(
                Icons.event_outlined,
                color: e.isLateAt(now)
                    ? context.statusColors.out.foreground
                    : brand.warm,
              ),
              const SizedBox(width: CaseritoSpacing.xs),
              Expanded(
                child: Text(
                  e.due == null
                      ? 'Sin fecha'
                      : e.isLateAt(now)
                      ? 'Atrasado · ${dueLabel(e.due!, now)}'
                      : 'Para ${_lowerFirst(dueLabel(e.due!, now))}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: e.isLateAt(now)
                        ? context.statusColors.out.foreground
                        : null,
                  ),
                ),
              ),
            ],
          ),
          if (e.note != null && e.note!.isNotEmpty) ...[
            const SizedBox(height: CaseritoSpacing.xs),
            Text(
              '“${e.note}”',
              style: CaseritoTypography.serif(
                17,
                weight: 400,
              ).copyWith(fontStyle: FontStyle.italic, color: brand.warmText),
            ),
          ],
          Container(
            height: 1.5,
            margin: const EdgeInsets.symmetric(vertical: CaseritoSpacing.lg),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  brand.warm.withValues(alpha: 0.6),
                  brand.warm.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          for (final i in e.items)
            Builder(
              builder: (context) {
                final t = i.typeId == null ? null : inv.byId(i.typeId!);
                final pres = t?.presentations
                    .where((p) => p.id == i.presentationId)
                    .firstOrNull;
                final short = pres != null && pres.stock < i.quantity;
                return Padding(
                  padding: const EdgeInsets.only(bottom: CaseritoSpacing.sm),
                  child: Row(
                    children: [
                      if (t != null)
                        ProductImage(type: t, size: 44, ring: false)
                      else
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: brand.warmTint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit_note_rounded,
                            color: brand.warmText,
                          ),
                        ),
                      const SizedBox(width: CaseritoSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              i.name.replaceAll(' (ficticio)', ''),
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(
                              pres == null
                                  ? 'Fuera del inventario (no se cobra aquí)'
                                  : 'Hay ${formatQuantity(pres.stock)} ${pres.unit.short}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: short
                                    ? context.statusColors.low.foreground
                                    : scheme.onSurfaceVariant,
                                fontWeight: short ? FontWeight.w700 : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${formatQuantity(i.quantity)} ${i.unitShort}',
                        style: CaseritoTypography.money(context, 17),
                      ),
                    ],
                  ),
                );
              },
            ),
          if (!cart.isEmpty) ...[
            const SizedBox(height: CaseritoSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: Text('Total', style: theme.textTheme.titleMedium),
                ),
                Text(
                  formatCents(cart.totalCents),
                  style: CaseritoTypography.serif(
                    30,
                    weight: 500,
                  ).copyWith(color: brand.warmText),
                ),
              ],
            ),
          ],
          if (e.closedAt != null) ...[
            const SizedBox(height: CaseritoSpacing.sm),
            Text(
              '${e.status == EncargoStatus.entregado ? 'Entregado' : 'Cancelado'} '
              'el ${fechaLarga(e.closedAt!).toLowerCase()}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );

    final actions = <Widget>[
      if (e.status == EncargoStatus.pendiente)
        PrimaryButton(
          label: 'Marcar como listo',
          icon: Icons.inventory_2_outlined,
          onPressed: () {
            HapticFeedback.mediumImpact();
            ctrl.markReady(e.id);
            _toast(context, 'Listo para entregar', success: true);
          },
        ),
      if (e.status == EncargoStatus.listo)
        MoneyButton(
          label: cart.isEmpty ? 'Entregar' : 'Entregar y cobrar',
          icon: Icons.handshake_outlined,
          onPressed: () => _deliver(context, ref, e),
        ),
      if (e.status.isOpen && (e.phone != null || fiadoCustomer?.phone != null))
        SecondaryButton(
          label: 'Avisar por WhatsApp',
          icon: Icons.chat_outlined,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: readyMessage(e)));
            if (context.mounted) {
              _toast(context, 'Mensaje copiado. Pégalo en WhatsApp.');
            }
          },
        ),
      if (e.status.isOpen)
        SecondaryButton(
          label: 'Editar',
          icon: Icons.edit_outlined,
          onPressed: () => context.go('/encargos/${e.id}/editar'),
        ),
      if (e.status == EncargoStatus.listo)
        TextButton.icon(
          onPressed: () => ctrl.markPending(e.id),
          icon: const Icon(Icons.undo_rounded),
          label: const Text('Volver a pendiente'),
        ),
      if (e.status.isOpen)
        TextButton.icon(
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              title: '¿Cancelar el encargo?',
              message: 'Queda en "Cerrados" como cancelado.',
              confirmLabel: 'Cancelar encargo',
              cancelLabel: 'Volver',
              destructive: true,
            );
            if (ok) ctrl.cancel(e.id);
          },
          icon: Icon(Icons.block_rounded, color: scheme.error),
          label: Text(
            'Cancelar encargo',
            style: TextStyle(color: scheme.error),
          ),
        ),
      if (!e.status.isOpen)
        TextButton.icon(
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              title: '¿Borrar este encargo?',
              message:
                  'Se borran el nombre y el celular de quien encargó. '
                  'Las ventas registradas no cambian.',
              confirmLabel: 'Borrar',
              destructive: true,
            );
            if (!ok || !context.mounted) return;
            ctrl.delete(e.id);
            context.go('/encargos');
          },
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          label: Text('Borrar encargo', style: TextStyle(color: scheme.error)),
        ),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: mobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(title: 'Encargo', leading: back),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CaseritoSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    card,
                    const SizedBox(height: CaseritoSpacing.lg),
                    Wrap(
                      spacing: CaseritoSpacing.md,
                      runSpacing: CaseritoSpacing.md,
                      children: actions,
                    ),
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

/// "Mañana 9:00" → "mañana 9:00" (dentro de una frase).
String _lowerFirst(String s) =>
    s.isEmpty ? s : '${s[0].toLowerCase()}${s.substring(1)}';
