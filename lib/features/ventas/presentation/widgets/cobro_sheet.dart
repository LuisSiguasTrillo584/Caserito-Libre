import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../fiados/presentation/widgets/fiados_widgets.dart';
import '../../domain/carrito.dart';

/// Resultado del cobro: efectivo recibido en céntimos, o el cliente al que
/// se le fía (entonces no se recibe dinero).
typedef CobroResult = ({int receivedCents, String? fiadoCustomerId});

/// Cobro. "Monto exacto" registra al toque (el caso más común). Con un
/// billete, muestra el vuelto antes de registrar.
Future<CobroResult?> showCobroSheet(BuildContext context, int totalCents) {
  return showModalBottomSheet<CobroResult>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    sheetAnimationStyle: CaseritoMotion.sheetStyle,
    useSafeArea: true,
    builder: (context) => _CobroSheet(totalCents: totalCents),
  );
}

class _CobroSheet extends ConsumerStatefulWidget {
  const _CobroSheet({required this.totalCents});

  final int totalCents;

  @override
  ConsumerState<_CobroSheet> createState() => _CobroSheetState();
}

class _CobroSheetState extends ConsumerState<_CobroSheet> {
  int? _received;

  void _finish(int received) {
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop((receivedCents: received, fiadoCustomerId: null));
  }

  Future<void> _fiar() async {
    final id = await showCustomerPicker(context, ref, widget.totalCents);
    if (id == null || !mounted) return;
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop((receivedCents: 0, fiadoCustomerId: id));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = widget.totalCents;
    final bills = suggestedCashCents(total).skip(1).toList();
    final change = _received == null
        ? null
        : changeCents(totalCents: total, receivedCents: _received!);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        CaseritoSpacing.lg,
        0,
        CaseritoSpacing.lg,
        CaseritoSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 150,
              child: KpiCard.hero(
                label: 'Total a cobrar',
                value: formatCents(total),
              ),
            ),
            const SizedBox(height: CaseritoSpacing.lg),
            MoneyButton(
              label: 'Monto exacto · registrar',
              icon: Icons.check_rounded,
              expand: true,
              onPressed: () => _finish(total),
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            // Fiar no es cobrar: va en estilo secundario, no en verde.
            SecondaryButton(
              label: 'Fiar a un cliente',
              icon: Icons.menu_book_outlined,
              expand: true,
              onPressed: _fiar,
            ),
            const SizedBox(height: CaseritoSpacing.lg),
            Text('Paga con', style: theme.textTheme.titleSmall),
            const SizedBox(height: CaseritoSpacing.xs),
            Row(
              children: [
                for (final (i, b) in bills.indexed) ...[
                  if (i > 0) const SizedBox(width: CaseritoSpacing.sm),
                  Expanded(
                    child: NeuPressable(
                      onPressed: () => setState(() => _received = b),
                      selected: _received == b,
                      semanticLabel: 'Paga con ${formatCents(b)}',
                      radius: CaseritoRadii.md,
                      level: 1.5,
                      minSize: const Size(double.infinity, 56),
                      child: Text(
                        formatCents(b),
                        style: CaseritoTypography.money(context, 17),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: CaseritoSpacing.md),
            DecimalField(
              label: 'Otro monto recibido',
              prefix: 'S/',
              decimals: 2,
              onChanged: (v) => setState(
                () => _received = v == null ? null : (v * 100).round(),
              ),
            ),
            const SizedBox(height: CaseritoSpacing.md),
            AnimatedSwitcher(
              duration: CaseritoMotion.base,
              child: _received == null
                  ? const SizedBox(height: 0)
                  : NeuWell(
                      key: ValueKey(_received),
                      radius: CaseritoRadii.lg,
                      padding: const EdgeInsets.all(CaseritoSpacing.md),
                      child: Semantics(
                        liveRegion: true,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                change == null ? 'Falta' : 'Vuelto',
                                style: theme.textTheme.titleMedium,
                              ),
                            ),
                            Text(
                              change == null
                                  ? formatCents(total - _received!)
                                  : formatCents(change),
                              style: CaseritoTypography.money(context, 30)
                                  .copyWith(
                                    color: change == null
                                        ? scheme.error
                                        : context.brand.positive,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: CaseritoSpacing.md),
            PrimaryButton(
              label: 'Registrar venta',
              icon: Icons.receipt_long_rounded,
              expand: true,
              onPressed: change == null ? null : () => _finish(_received!),
            ),
          ],
        ),
      ),
    );
  }
}
