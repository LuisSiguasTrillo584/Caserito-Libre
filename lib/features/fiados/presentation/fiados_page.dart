import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/tiendas.dart';

import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/layout/adaptive_shell.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../domain/fiado.dart';
import 'fiados_controller.dart';
import 'widgets/fiados_widgets.dart';

/// El cuaderno de fiados: cuánto hay por cobrar y quién debe.
class FiadosPage extends ConsumerStatefulWidget {
  const FiadosPage({super.key});

  @override
  ConsumerState<FiadosPage> createState() => _FiadosPageState();
}

class _FiadosPageState extends ConsumerState<FiadosPage> {
  final _search = TextEditingController();
  String _q = '';
  bool _onlyDebtors = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _newCustomer() async {
    final id = await showCustomerSheet(context, ref);
    if (id != null && mounted) context.go('/fiados/$id');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final receivable = ref.watch(receivableProvider);
    final all = ref.watch(accountsProvider);
    final accounts = filterAccounts(
      all,
      _q,
      onlyDebtors: _onlyDebtors && _q.isEmpty,
    );
    final now = ref.watch(clockProvider)();
    final mobile = screenSizeOf(context) == ScreenSize.mobile;
    final fictitious =
        all.any((a) => a.customer.isFictitious)
        // En la tienda de práctica ya lo dice la franja de arriba.
        &&
        !ref.watch(isPracticeProvider);
    final overdue = all.where((a) => a.isOverdueAt(now)).length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.only(bottom: mobile ? 120 : CaseritoSpacing.xl),
        children: [
          PageHeader(
            title: 'Fiados',
            subtitle: 'El cuaderno de la bodega',
            actions: [
              if (mobile)
                NeuPressable(
                  onPressed: _newCustomer,
                  semanticLabel: 'Nuevo cliente',
                  tooltip: 'Nuevo cliente',
                  shape: BoxShape.circle,
                  minSize: const Size.square(52),
                  child: Icon(
                    Icons.person_add_alt_1_outlined,
                    color: scheme.primary,
                  ),
                )
              else
                PrimaryButton(
                  label: 'Nuevo cliente',
                  icon: Icons.person_add_alt_1_outlined,
                  onPressed: _newCustomer,
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: CaseritoSpacing.lg),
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
                SizedBox(
                  height: 168,
                  child: KpiCard.hero(
                    label: 'Por cobrar',
                    value: formatCents(receivable.totalCents),
                    countUpCents: receivable.totalCents,
                    caption:
                        '${receivable.debtors} '
                        '${receivable.debtors == 1 ? 'cliente debe' : 'clientes deben'}'
                        '${overdue > 0 ? ' · $overdue atrasado${overdue == 1 ? '' : 's'}' : ''}',
                  ),
                ),
                const SizedBox(height: CaseritoSpacing.lg),
                NeuWell(
                  radius: CaseritoRadii.lg,
                  child: TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _q = v),
                    style: theme.textTheme.bodyLarge,
                    decoration: InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: 'Buscar cliente por nombre o celular',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _q.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpiar búsqueda',
                              onPressed: () {
                                _search.clear();
                                setState(() => _q = '');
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
                NeuSegmented<bool>(
                  selected: _onlyDebtors,
                  onChanged: (v) => setState(() => _onlyDebtors = v),
                  segments: const [
                    NeuSegment(value: true, label: 'Con deuda'),
                    NeuSegment(value: false, label: 'Todos'),
                  ],
                ),
                const SizedBox(height: CaseritoSpacing.md),
                if (accounts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: CaseritoSpacing.xl),
                    child: EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: all.isEmpty
                          ? 'Tu cuaderno está vacío'
                          : (_q.isEmpty ? 'Nadie debe' : 'Sin resultados'),
                      message: all.isEmpty
                          ? 'Al cobrar una venta, elige "Fiar" para anotarla '
                                'aquí.'
                          : (_q.isEmpty
                                ? 'Todas las cuentas están al día.'
                                : 'No hay clientes que coincidan con "$_q".'),
                      actionLabel: all.isEmpty ? 'Nuevo cliente' : null,
                      onAction: _newCustomer,
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, c) {
                      final columns = c.maxWidth >= 720 ? 2 : 1;
                      const gap = CaseritoSpacing.md;
                      final w = (c.maxWidth - gap * (columns - 1)) / columns;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final a in accounts)
                            SizedBox(
                              width: w,
                              child: _AccountCard(account: a, now: now),
                            ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.account, required this.now});

  final CustomerAccount account;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a = account;
    final days = a.daysOwedAt(now);
    final overdue = a.isOverdueAt(now);
    final since = !a.owes
        ? 'Al día'
        : days == 0
        ? 'Desde hoy'
        : 'Desde hace $days ${days == 1 ? 'día' : 'días'}';

    return Semantics(
      button: true,
      label:
          '${a.customer.displayName}, '
          '${a.owes ? 'debe ${formatCents(a.balanceCents)}' : 'sin deuda'}, '
          '$since${overdue ? ', atrasado' : ''}'
          '${a.exceedsLimit ? ', pasó su límite' : ''}',
      excludeSemantics: true,
      child: NeuSurface(
        level: 1.5,
        radius: CaseritoRadii.lg,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: CaseritoRadii.card,
            onTap: () => context.go('/fiados/${a.customer.id}'),
            child: Padding(
              padding: const EdgeInsets.all(CaseritoSpacing.md),
              child: Row(
                children: [
                  InitialsAvatar(customer: a.customer, size: 56),
                  const SizedBox(width: CaseritoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.customer.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: CaseritoTypography.serif(20)
                              .copyWith(color: scheme.onSurface),
                        ),
                        Text(
                          since,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (overdue || a.exceedsLimit) ...[
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (overdue)
                                const StatusChip(
                                  status: StockStatus.out,
                                  label: 'Atrasado',
                                ),
                              if (a.exceedsLimit)
                                const StatusChip(
                                  status: StockStatus.low,
                                  label: 'Pasó su límite',
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: CaseritoSpacing.sm),
                  Text(
                    a.owes ? formatCents(a.balanceCents) : '—',
                    style: CaseritoTypography.money(context, 20).copyWith(
                      color: a.owes ? context.brand.warmText : scheme.outline,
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
