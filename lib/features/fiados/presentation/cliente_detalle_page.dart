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
import '../domain/fiado.dart';
import 'fiados_controller.dart';
import 'widgets/fiados_widgets.dart';

/// Cuenta de un cliente: cuánto debe, abonos y su historial.
class ClienteDetallePage extends ConsumerWidget {
  const ClienteDetallePage({super.key, required this.customerId});

  final String customerId;

  void _toast(BuildContext context, String text, {bool success = false}) {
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
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(fiadosProvider);
    final account = ref.read(fiadosProvider.notifier).accountOf(customerId);
    final mobile = screenSizeOf(context) == ScreenSize.mobile;
    final back = IconButton(
      tooltip: 'Volver a fiados',
      onPressed: () => context.go('/fiados'),
      icon: const Icon(Icons.arrow_back_rounded),
    );

    if (account == null) {
      return SafeArea(
        child: Column(
          children: [
            PageHeader(title: 'Cliente', leading: back),
            const Expanded(
              child: EmptyState(
                icon: Icons.person_off_outlined,
                title: 'Cliente no encontrado',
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
    final c = account.customer;

    Future<void> remind() async {
      final text = reminderMessage(account, formatCents(account.balanceCents));
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) {
        _toast(context, 'Mensaje copiado. Pégalo en WhatsApp.');
      }
    }

    Future<void> delete() async {
      final ok = await showConfirmDialog(
        context,
        title: '¿Borrar a ${c.name}?',
        message: account.owes
            ? 'Todavía debe ${formatCents(account.balanceCents)}. Se borran '
                  'sus datos y todo su historial, y no se puede deshacer.'
            : 'Se borran sus datos y su historial. No se puede deshacer.',
        confirmLabel: 'Borrar cliente',
        destructive: true,
        icon: Icons.person_remove_outlined,
      );
      if (!ok || !context.mounted) return;
      ref.read(fiadosProvider.notifier).deleteCustomer(c.id);
      context.go('/fiados');
      _toast(context, 'Cliente borrado');
    }

    final card = NeuSurface(
      level: 2.5,
      radius: 28,
      padding: const EdgeInsets.all(CaseritoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InitialsAvatar(customer: c, size: 88),
              const SizedBox(width: CaseritoSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.displayName,
                      style: CaseritoTypography.serif(
                        30,
                        weight: 500,
                      ).copyWith(color: scheme.onSurface),
                    ),
                    if (c.phone != null)
                      Text(
                        c.phone!,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    if (c.creditLimitCents != null)
                      Text(
                        'Límite ${formatCents(c.creditLimitCents!)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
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
          Text(
            account.owes ? 'Debe' : 'Sin deuda',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          Text(
            formatCents(account.balanceCents),
            style: CaseritoTypography.serif(44, weight: 500).copyWith(
              color: account.owes ? brand.warmText : scheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.liningFigures()],
            ),
          ),
          if (account.owes)
            Text(
              account.daysOwedAt(now) == 0
                  ? 'Desde hoy'
                  : 'Lo más antiguo es de hace ${account.daysOwedAt(now)} días',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: account.isOverdueAt(now)
                    ? context.statusColors.out.foreground
                    : scheme.onSurfaceVariant,
                fontWeight: account.isOverdueAt(now)
                    ? FontWeight.w700
                    : FontWeight.w400,
              ),
            ),
        ],
      ),
    );

    final actions = Wrap(
      spacing: CaseritoSpacing.md,
      runSpacing: CaseritoSpacing.md,
      children: [
        if (account.owes)
          MoneyButton(
            label: 'Registrar abono',
            icon: Icons.savings_outlined,
            onPressed: () async {
              final ok = await showAbonoSheet(context, ref, account);
              if (ok && context.mounted) {
                final left = ref
                    .read(fiadosProvider.notifier)
                    .accountOf(c.id)!
                    .balanceCents;
                _toast(
                  context,
                  left == 0
                      ? '${c.name} quedó al día'
                      : 'Abono registrado · queda ${formatCents(left)}',
                  success: true,
                );
              }
            },
          ),
        if (account.owes)
          SecondaryButton(
            label: 'Recordatorio para WhatsApp',
            icon: Icons.chat_outlined,
            onPressed: remind,
          ),
        SecondaryButton(
          label: 'Editar',
          icon: Icons.edit_outlined,
          onPressed: () => showCustomerSheet(context, ref, existing: c),
        ),
        TextButton.icon(
          onPressed: delete,
          icon: Icon(Icons.person_remove_outlined, color: scheme.error),
          label: Text('Borrar cliente', style: TextStyle(color: scheme.error)),
        ),
      ],
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: mobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(title: 'Cuenta del cliente', leading: back),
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
                    card,
                    const SizedBox(height: CaseritoSpacing.lg),
                    actions,
                    const SizedBox(height: CaseritoSpacing.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        'Historial',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: CaseritoSpacing.sm),
                    if (account.movements.isEmpty)
                      Text(
                        'Aún no hay apuntes.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      )
                    else
                      for (final m in account.movements.reversed)
                        _MovementRow(movement: m),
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

class _MovementRow extends StatelessWidget {
  const _MovementRow({required this.movement});

  final CreditMovement movement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final m = movement;
    final isFiado = m.kind == MovementKind.fiado;
    final color = isFiado ? context.brand.warmText : context.brand.positive;
    final d = m.date;
    final date =
        '${fechaLarga(d)} · ${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';

    return Semantics(
      label:
          '${isFiado ? 'Fiado' : 'Abono'} de ${formatCents(m.amountCents)}, '
          '$date${m.detail != null ? ', ${m.detail}' : ''}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: CaseritoSpacing.sm),
        child: NeuSurface(
          level: 1,
          radius: CaseritoRadii.md,
          padding: const EdgeInsets.all(CaseritoSpacing.sm),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isFiado
                      ? context.brand.warmTint
                      : scheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isFiado
                      ? Icons.shopping_basket_outlined
                      : Icons.savings_outlined,
                  size: 20,
                  color: color,
                ),
              ),
              const SizedBox(width: CaseritoSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isFiado ? 'Fiado' : 'Abono',
                      style: theme.textTheme.titleSmall,
                    ),
                    if (m.detail != null)
                      Text(
                        m.detail!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    Text(
                      date,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: CaseritoSpacing.sm),
              Text(
                '${isFiado ? '+' : '−'} ${formatCents(m.amountCents)}',
                style: CaseritoTypography.money(
                  context,
                  17,
                ).copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
