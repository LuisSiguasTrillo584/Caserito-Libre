import 'package:flutter/material.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/carrito.dart';
import '../../domain/producto_venta.dart';

/// Pide la cantidad de un producto. Devuelve la cantidad elegida o nulo si
/// se cancela.
///
/// A granel ofrece atajos de peso (¼, ½, 1, 2) y de monto ("S/ 1 de
/// azúcar"): el monto se convierte en peso con el precio del producto.
Future<double?> showQuantitySheet(
  BuildContext context,
  SaleProduct product, {
  double? current,
}) {
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    sheetAnimationStyle: CaseritoMotion.sheetStyle,
    useSafeArea: true,
    builder: (context) => _QuantitySheet(product: product, current: current),
  );
}

class _QuantitySheet extends StatefulWidget {
  const _QuantitySheet({required this.product, this.current});

  final SaleProduct product;
  final double? current;

  @override
  State<_QuantitySheet> createState() => _QuantitySheetState();
}

class _QuantitySheetState extends State<_QuantitySheet> {
  late double? _qty =
      widget.current ?? (widget.product.unit.decimals ? null : 1);
  late final _controller = TextEditingController(
    text: _qty == null ? '' : formatQuantity(_qty!),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setQty(double q) {
    final r = roundQty(q);
    setState(() => _qty = r);
    _controller.text = formatQuantity(r);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = widget.product;
    final u = p.unit.short;
    final total = _qty == null ? null : (p.priceCents * _qty!).round();
    final bulk = p.unit.decimals;

    Widget preset(String label, VoidCallback onTap, {bool selected = false}) =>
        NeuPressable(
          onPressed: onTap,
          semanticLabel: label,
          selected: selected,
          radius: CaseritoRadii.md,
          level: 1.5,
          minSize: const Size(double.infinity, 52),
          child: Text(label, style: theme.textTheme.labelLarge),
        );

    Widget presetRow(List<Widget> children) => Row(
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0) const SizedBox(width: CaseritoSpacing.sm),
          Expanded(child: c),
        ],
      ],
    );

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
            Text(p.name, style: theme.textTheme.titleLarge),
            Text(
              '${formatCents(p.priceCents)} por $u'
              ' · stock ${formatQuantity(p.stock)} $u',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: CaseritoSpacing.lg),
            if (bulk) ...[
              Text('Por peso', style: theme.textTheme.titleSmall),
              const SizedBox(height: CaseritoSpacing.xs),
              presetRow([
                for (final (label, q) in [
                  ('¼ $u', 0.25),
                  ('½ $u', 0.5),
                  ('1 $u', 1.0),
                  ('2 $u', 2.0),
                ])
                  preset(label, () => _setQty(q), selected: _qty == q),
              ]),
              const SizedBox(height: CaseritoSpacing.md),
              Text('Por monto', style: theme.textTheme.titleSmall),
              const SizedBox(height: CaseritoSpacing.xs),
              presetRow([
                for (final cents in [100, 200, 500, 1000])
                  preset(
                    formatCents(cents),
                    () => _setQty(cents / p.priceCents),
                    selected:
                        _qty != null && (p.priceCents * _qty!).round() == cents,
                  ),
              ]),
              const SizedBox(height: CaseritoSpacing.md),
            ],
            DecimalField(
              key: ValueKey(_controller),
              label: 'Cantidad',
              controller: _controller,
              unit: u,
              decimals: bulk ? 3 : 0,
              step: bulk ? 0.25 : 1,
              min: 0,
              autofocus: !bulk,
              onChanged: (v) => setState(() => _qty = v),
            ),
            const SizedBox(height: CaseritoSpacing.lg),
            MoneyButton(
              label: total == null || _qty == null || _qty! <= 0
                  ? 'Elige una cantidad'
                  : 'Agregar ${formatQuantity(_qty!)} $u · ${formatCents(total)}',
              icon: Icons.add_shopping_cart_rounded,
              expand: true,
              onPressed: _qty == null || _qty! <= 0
                  ? null
                  : () => Navigator.of(context).pop(_qty),
            ),
          ],
        ),
      ),
    );
  }
}
