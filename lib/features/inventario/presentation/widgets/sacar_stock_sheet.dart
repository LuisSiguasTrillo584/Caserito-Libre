import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/producto.dart';
import '../../domain/salida.dart';
import '../salidas_controller.dart';

/// Hoja para sacar mercadería del stock sin venderla (para la casa, lo que
/// ya no está para vender o lo que no aparece). Devuelve el recibo para
/// poder deshacer, o nulo si se cerró sin registrar.
Future<StockOutReceipt?> showStockOutSheet(
  BuildContext context,
  ProductType type,
) => showModalBottomSheet<StockOutReceipt>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  sheetAnimationStyle: CaseritoMotion.sheetStyle,
  builder: (_) => _StockOutSheet(type: type),
);

class _StockOutSheet extends ConsumerStatefulWidget {
  const _StockOutSheet({required this.type});

  final ProductType type;

  @override
  ConsumerState<_StockOutSheet> createState() => _StockOutSheetState();
}

class _StockOutSheetState extends ConsumerState<_StockOutSheet> {
  late Presentation _p = widget.type.presentations.first;
  final _qty = TextEditingController();
  final _note = TextEditingController();
  double? _value;
  OutReason _reason = OutReason.propio;
  String? _error;

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final q = _value;
    if (q == null || q <= 0) {
      setState(() => _error = 'Escribe cuánto sacas.');
      return;
    }
    final receipt = ref
        .read(stockOutsProvider.notifier)
        .register(
          presentationId: _p.id,
          quantity: q,
          reason: _reason,
          note: _note.text,
        );
    if (receipt == null) {
      setState(() => _error = 'No se pudo registrar. Inténtalo otra vez.');
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(receipt);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unit = _p.unit;
    final over = _value != null && _value! > _p.stock;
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
            Semantics(
              header: true,
              child: Text('Sacar del stock', style: theme.textTheme.titleLarge),
            ),
            Text(
              'Para lo que sale de la tienda sin venderse. No cuenta como '
              'venta.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (widget.type.presentations.length > 1) ...[
              const SizedBox(height: CaseritoSpacing.md),
              Wrap(
                spacing: CaseritoSpacing.sm,
                runSpacing: CaseritoSpacing.sm,
                children: [
                  for (final p in widget.type.presentations)
                    NeuPressable(
                      onPressed: () => setState(() {
                        _p = p;
                        _error = null;
                      }),
                      selected: p.id == _p.id,
                      semanticLabel: '${p.label}, ${p.stockText}',
                      radius: CaseritoRadii.md,
                      level: 1.5,
                      minSize: const Size(96, 52),
                      padding: const EdgeInsets.symmetric(
                        horizontal: CaseritoSpacing.md,
                      ),
                      child: Text(p.label, style: theme.textTheme.labelLarge),
                    ),
                ],
              ),
            ],
            const SizedBox(height: CaseritoSpacing.md),
            Text(
              '${widget.type.name} ${_p.label} · ${_p.stockText}',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            DecimalField(
              key: ValueKey('qty-${_p.id}'),
              label: '¿Cuánto sacas?',
              controller: _qty,
              unit: unit.short,
              decimals: unit.decimals ? 3 : 0,
              step: 1,
              autofocus: true,
              onChanged: (v) => setState(() {
                _value = v;
                _error = null;
              }),
            ),
            if (over)
              Padding(
                padding: const EdgeInsets.only(top: CaseritoSpacing.xs),
                child: Text(
                  'Es más de lo que figura en el stock. Se registra igual.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.brand.warmText,
                  ),
                ),
              ),
            const SizedBox(height: CaseritoSpacing.md),
            Text('¿Por qué sale?', style: theme.textTheme.titleSmall),
            const SizedBox(height: CaseritoSpacing.xs),
            RadioGroup<OutReason>(
              groupValue: _reason,
              onChanged: (r) => setState(() => _reason = r ?? _reason),
              child: Column(
                children: [
                  for (final r in OutReason.manual)
                    RadioListTile<OutReason>(
                      value: r,
                      contentPadding: EdgeInsets.zero,
                      title: Text(r.label),
                      subtitle: Text(r.detail),
                    ),
                ],
              ),
            ),
            TextField(
              controller: _note,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: 'Para el almuerzo',
              ),
            ),
            if (_error != null)
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: CaseritoSpacing.md),
            PrimaryButton(
              label: 'Sacar del stock',
              icon: Icons.outbox_outlined,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
