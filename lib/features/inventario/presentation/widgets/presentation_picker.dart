import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/formatting/texto.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/producto.dart';
import '../inventario_controller.dart';
import 'product_image.dart';

/// Abre el buscador y devuelve el tipo y la presentación elegidos.
Future<(ProductType, Presentation)?> showPresentationPicker(
  BuildContext context, {
  required String title,
}) {
  return showModalBottomSheet<(ProductType, Presentation)>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: CaseritoMotion.sheetStyle,
    builder: (context) => _ProductPicker(title: title),
  );
}

/// Buscador de presentaciones del inventario (compras, encargos).
class _ProductPicker extends ConsumerStatefulWidget {
  const _ProductPicker({required this.title});

  final String title;

  @override
  ConsumerState<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends ConsumerState<_ProductPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = normalizeForSearch(_q);
    final options = [
      for (final t in ref.watch(inventoryProvider))
        for (final p in t.presentations)
          if (q.isEmpty ||
              q
                  .split(RegExp(r'\s+'))
                  .every(
                    normalizeForSearch('${t.name} ${p.label} ${t.category}')
                        .contains,
                  ) ||
              p.barcode == q)
            (t, p),
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.78,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          CaseritoSpacing.lg,
          0,
          CaseritoSpacing.lg,
          CaseritoSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: theme.textTheme.titleLarge),
            const SizedBox(height: CaseritoSpacing.sm),
            TextField(
              autofocus: true,
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(
                labelText: 'Buscar producto o código',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            Expanded(
              child: options.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No está en el inventario',
                      message:
                          'Primero créalo en Inventario, con Nuevo producto.',
                    )
                  : ListView.builder(
                      itemCount: options.length,
                      itemBuilder: (context, i) {
                        final (t, p) = options[i];
                        return ListTile(
                          onTap: () => Navigator.of(context).pop((t, p)),
                          leading: ProductImage(type: t, size: 44, ring: false),
                          title: Text(t.saleNameFor(p)),
                          subtitle: Text(
                            'Hay ${formatQuantity(p.stock)} ${p.unit.short}',
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
