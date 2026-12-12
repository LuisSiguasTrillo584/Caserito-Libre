import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/router/destinations.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../inventario/domain/producto.dart';
import '../../inventario/presentation/inventario_controller.dart';
import '../../inventario/presentation/widgets/presentation_picker.dart';
import '../../inventario/presentation/widgets/product_image.dart';
import '../../ventas/domain/producto_venta.dart';
import '../domain/compra.dart';
import 'compras_controller.dart';
import 'lista_compras_controller.dart';

/// Registrar una compra: qué se trajo, cómo se compró (por kilo, por
/// unidad o por bulto), cuánto se pagó y cuándo vence. Cada renglón crea
/// un lote con su costo; la venta luego sale primero de lo que vence antes.
class RegistrarCompraPage extends ConsumerStatefulWidget {
  const RegistrarCompraPage({super.key, this.fromList = false, this.typeId});

  /// Trae lo marcado como comprado en la lista de compras.
  final bool fromList;

  /// Abre la compra con este producto ya elegido (desde su ficha).
  final String? typeId;

  @override
  ConsumerState<RegistrarCompraPage> createState() =>
      _RegistrarCompraPageState();
}

class _LineDraft {
  _LineDraft({
    required this.type,
    required this.presentation,
    PurchaseUnitMemory? memory,
    double quantity = 0,
    DateTime? now,
  }) : bulk = memory != null && memory.factor != 1,
       bulkLabel = TextEditingController(
         text: memory != null && memory.factor != 1 ? memory.unit : 'Saco',
       ),
       factor = TextEditingController(
         text: memory != null && memory.factor != 1
             ? formatQuantity(memory.factor)
             : '',
       ),
       quantity = TextEditingController(
         text: quantity <= 0
             ? ''
             : formatQuantity(
                 memory != null && memory.factor > 1
                     ? (quantity / memory.factor).ceilToDouble()
                     : quantity,
               ),
       ),
       cost = TextEditingController(),
       tolerance = TextEditingController(),
       expiryText = TextEditingController() {
    // Según cómo vence el producto: los frescos traen la fecha calculada
    // (día de compra + días que dura); los envasados piden la del envase.
    if (now == null) return;
    switch (type.expiryKind) {
      case ExpiryKind.fresh:
        final e = type.suggestedExpiry(now);
        if (e != null) {
          noExpiry = false;
          expiry = e;
          expiryText.text = formatDate(e);
        }
      case ExpiryKind.package:
        noExpiry = false;
      case ExpiryKind.none:
        break;
    }
  }

  final ProductType type;
  final Presentation presentation;
  bool bulk;
  final TextEditingController bulkLabel;
  final TextEditingController factor;
  final TextEditingController quantity;
  final TextEditingController cost;

  /// "Más o menos" de cada bulto (opcional, solo a granel).
  final TextEditingController tolerance;
  final TextEditingController expiryText;
  DateTime? expiry;
  bool noExpiry = true;

  String get unitShort => presentation.unit.short;

  PurchaseLine toLine() {
    final f = bulk ? (parseDecimal(factor.text) ?? 0) : 1.0;
    return PurchaseLine(
      presentationId: presentation.id,
      productName: type.saleNameFor(presentation),
      purchaseUnit: bulk
          ? (bulkLabel.text.trim().isEmpty ? 'Bulto' : bulkLabel.text.trim())
          : unitShort,
      factor: f,
      purchaseQuantity: parseDecimal(quantity.text) ?? 0,
      totalCostCents: parseSolesToCents(cost.text) ?? 0,
      saleUnitShort: unitShort,
      expiry: noExpiry ? null : expiry,
      tolerancePerUnit: bulk && presentation.unit.decimals
          ? parseDecimal(tolerance.text)
          : null,
    );
  }

  void dispose() {
    bulkLabel.dispose();
    factor.dispose();
    quantity.dispose();
    cost.dispose();
    tolerance.dispose();
    expiryText.dispose();
  }
}

class _RegistrarCompraPageState extends ConsumerState<RegistrarCompraPage> {
  final _supplier = TextEditingController();
  final List<_LineDraft> _lines = [];
  List<String> _errors = const [];

  // Solo para capturas en desarrollo: --dart-define=CASERITO_DEMO_COMPRA=true
  // precarga una compra ficticia (2 sacos de arroz). Sin efecto en
  // lanzamiento.
  static const _demoCompra = bool.fromEnvironment('CASERITO_DEMO_COMPRA');

  @override
  void initState() {
    super.initState();
    if (widget.fromList) _bringFromList();
    if (widget.typeId != null) _startWith(widget.typeId!);
    if (kDebugMode && _demoCompra) _demoLine();
  }

  void _demoLine() {
    final t = ref.read(inventoryProvider.notifier).byId('t-arroz');
    if (t == null) return;
    final d = _LineDraft(
      type: t,
      presentation: t.presentations.first,
      memory: const PurchaseUnitMemory('Saco', 50),
      quantity: 100,
    );
    d.cost.text = '380';
    _lines.add(d);
    _supplier.text = 'Mercado mayorista';
  }

  void _startWith(String typeId) {
    final t = ref.read(inventoryProvider.notifier).byId(typeId);
    if (t == null || t.presentations.isEmpty) return;
    final p = t.presentations.first;
    _lines.add(
      _LineDraft(
        type: t,
        presentation: p,
        memory: ref.read(purchasesProvider).unitMemory[p.id],
        now: ref.read(clockProvider)(),
      ),
    );
  }

  void _bringFromList() {
    final memory = ref.read(purchasesProvider).unitMemory;
    final inv = ref.read(inventoryProvider.notifier);
    for (final item in ref.read(shoppingListProvider).items) {
      if (!item.checked || item.typeId == null) continue;
      final t = inv.byId(item.typeId!);
      if (t == null) continue;
      for (final p in t.presentations) {
        if (p.id == item.presentationId) {
          _lines.add(
            _LineDraft(
              type: t,
              presentation: p,
              memory: memory[p.id],
              now: ref.read(clockProvider)(),
              quantity: item.quantity,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _supplier.dispose();
    for (final l in _lines) {
      l.dispose();
    }
    super.dispose();
  }

  Future<void> _addProduct() async {
    final picked = await showPresentationPicker(
      context,
      title: '¿Qué compraste?',
    );
    if (picked == null || !mounted) return;
    final memory = ref.read(purchasesProvider).unitMemory[picked.$2.id];
    setState(
      () => _lines.add(
        _LineDraft(
          type: picked.$1,
          presentation: picked.$2,
          memory: memory,
          now: ref.read(clockProvider)(),
        ),
      ),
    );
  }

  void _save() {
    final now = ref.read(clockProvider)();
    final lines = [for (final l in _lines) l.toLine()];
    final draft = Purchase(id: '', date: now, lines: lines);
    final errors = validatePurchase(draft, now);
    for (final l in _lines) {
      if (!l.noExpiry && l.expiry == null) {
        errors.add(
          'Escribe la fecha de vencimiento de ${l.type.name} (dd/mm/aa).',
        );
      }
    }
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      HapticFeedback.heavyImpact();
      return;
    }
    final purchase = ref
        .read(purchasesProvider.notifier)
        .register(lines: lines, supplier: _supplier.text);
    ref.read(shoppingListProvider.notifier).removeByPresentations({
      for (final l in lines) l.presentationId,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SuccessCheck(size: 26),
            const SizedBox(width: CaseritoSpacing.sm),
            Expanded(
              child: Text(
                'Compra registrada · ${formatCents(purchase.totalCents)} · '
                '${lines.length} ${lines.length == 1 ? 'producto' : 'productos'} al stock',
              ),
            ),
          ],
        ),
      ),
    );
    context.go(AppDestination.compras.path);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = _lines.fold(
      0,
      (s, l) => s + (parseSolesToCents(l.cost.text) ?? 0),
    );

    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Cerrar sin registrar',
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(AppDestination.compras.path),
            icon: const Icon(Icons.close_rounded),
          ),
          title: const Text('Registrar compra'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  CaseritoSpacing.lg,
                  CaseritoSpacing.sm,
                  CaseritoSpacing.lg,
                  CaseritoSpacing.xxl,
                ),
                children: [
                  TextField(
                    controller: _supplier,
                    textCapitalization: TextCapitalization.sentences,
                    maxLength: 40,
                    decoration: const InputDecoration(
                      labelText: '¿Dónde compraste? (opcional)',
                      hintText: 'Mercado mayorista',
                      prefixIcon: Icon(Icons.storefront_outlined),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.md),
                  if (_lines.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: CaseritoSpacing.lg,
                      ),
                      child: EmptyState(
                        icon: Icons.local_shipping_outlined,
                        title: 'Agrega lo que compraste',
                        message:
                            'Cada producto entra al stock con su costo y su '
                            'vencimiento.',
                        actionLabel: 'Agregar producto',
                        actionIcon: Icons.add_rounded,
                        onAction: _addProduct,
                      ),
                    )
                  else ...[
                    for (final (i, l) in _lines.indexed) ...[
                      _LineEditor(
                        key: ValueKey(l),
                        draft: l,
                        onChanged: () => setState(() {}),
                        onRemove: () => setState(() {
                          _lines.removeAt(i).dispose();
                        }),
                      ),
                      const SizedBox(height: CaseritoSpacing.md),
                    ],
                    SecondaryButton(
                      label: 'Agregar otro producto',
                      icon: Icons.add_rounded,
                      expand: true,
                      onPressed: _addProduct,
                    ),
                    const SizedBox(height: CaseritoSpacing.lg),
                    NeuWell(
                      radius: CaseritoRadii.lg,
                      padding: const EdgeInsets.all(CaseritoSpacing.md),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Total de la compra',
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          Text(
                            formatCents(total),
                            style: CaseritoTypography.money(context, 26),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_errors.isNotEmpty) ...[
                    const SizedBox(height: CaseritoSpacing.md),
                    Semantics(
                      liveRegion: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.statusColors.out.background,
                          borderRadius: CaseritoRadii.button,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(CaseritoSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (final e in _errors)
                                Text(
                                  '• $e',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: context.statusColors.out.foreground,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: CaseritoSpacing.lg),
                  if (_lines.isNotEmpty)
                    PrimaryButton(
                      label: 'Registrar compra',
                      icon: Icons.inventory_rounded,
                      expand: true,
                      onPressed: _save,
                    ),
                  const SizedBox(height: CaseritoSpacing.sm),
                  Text(
                    'Pagar la compra sale de la caja; eso se verá en '
                    'Reportes.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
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

class _LineEditor extends ConsumerWidget {
  const _LineEditor({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onRemove,
  });

  final _LineDraft draft;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = draft;
    final p = d.presentation;
    final u = d.unitShort;
    final line = d.toLine();
    final now = ref.watch(clockProvider)();
    final byWord = p.unit == SaleUnit.kg
        ? 'Por kilo'
        : p.unit == SaleUnit.litro
        ? 'Por litro'
        : 'Por unidad';
    final purchaseUnit = d.bulk
        ? (d.bulkLabel.text.trim().isEmpty ? 'bulto' : d.bulkLabel.text.trim())
        : u;

    // Lo que significa la compra, en palabras.
    Widget summary() {
      if (line.saleQuantity <= 0 || line.totalCostCents <= 0) {
        return Text(
          'Escribe cantidad y costo para ver cuánto te sale.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        );
      }
      final unitCost = line.unitCostCents;
      final margin = marginPercent(unitCost, p.priceCents);
      final gain = p.priceCents - unitCost;
      final loses = gain < 0;
      final tone = loses
          ? context.statusColors.out
          : context.statusColors.normal;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Entran ${formatQuantity(line.saleQuantity)} $u al stock · '
            'te sale a ${formatCents(unitCost)} por $u',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                loses ? Icons.trending_down_rounded : Icons.trending_up_rounded,
                color: tone.foreground,
                size: 20,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  loses
                      ? 'Vendes a ${formatCents(p.priceCents)}: pierdes '
                            '${formatCents(-gain)} por $u. Revisa el precio.'
                      : 'Vendes a ${formatCents(p.priceCents)}: ganas '
                            '${formatCents(gain)} por $u '
                            '(${margin.toStringAsFixed(0)} %)',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: tone.foreground,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }

    Widget expiryChip(String label, int? days) {
      final selected = days == null
          ? d.noExpiry
          : (!d.noExpiry &&
                d.expiry != null &&
                d.expiry ==
                    DateTime(
                      now.year,
                      now.month,
                      now.day,
                    ).add(Duration(days: days)));
      return ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        onSelected: (_) {
          if (days == null) {
            d.noExpiry = true;
            d.expiry = null;
            d.expiryText.clear();
          } else {
            d.noExpiry = false;
            d.expiry = DateTime(
              now.year,
              now.month,
              now.day,
            ).add(Duration(days: days));
            d.expiryText.text = formatDate(d.expiry!);
          }
          onChanged();
        },
      );
    }

    return NeuSurface(
      level: 1.5,
      radius: CaseritoRadii.lg,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ProductImage(type: d.type, size: 52),
              const SizedBox(width: CaseritoSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.type.saleNameFor(p).replaceAll(' (ficticio)', ''),
                      style: CaseritoTypography.serif(19)
                          .copyWith(color: scheme.onSurface),
                    ),
                    Text(
                      'Hay ${formatQuantity(p.stock)} $u · vendes a '
                      '${formatCents(p.priceCents)}${p.unit.decimals ? ' /$u' : ''}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Quitar de la compra',
                onPressed: onRemove,
                icon: Icon(Icons.close_rounded, color: scheme.error),
              ),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.md),
          Text('¿Cómo lo compraste?', style: theme.textTheme.titleSmall),
          const SizedBox(height: CaseritoSpacing.xs),
          NeuSegmented<bool>(
            selected: d.bulk,
            onChanged: (v) {
              d.bulk = v;
              onChanged();
            },
            segments: [
              NeuSegment(value: false, label: byWord),
              const NeuSegment(value: true, label: 'Por bulto'),
            ],
          ),
          if (d.bulk) ...[
            const SizedBox(height: CaseritoSpacing.sm),
            Wrap(
              spacing: CaseritoSpacing.xs,
              runSpacing: CaseritoSpacing.xs,
              children: [
                for (final b in const [
                  'Saco',
                  'Caja',
                  'Paquete',
                  'Fardo',
                  'Six pack',
                ])
                  ChoiceChip(
                    label: Text(b),
                    selected: d.bulkLabel.text == b,
                    showCheckmark: false,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: (_) {
                      d.bulkLabel.text = b;
                      onChanged();
                    },
                  ),
              ],
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            DecimalField(
              key: ValueKey('${d.hashCode}-factor-$u'),
              label: '¿Cuántos $u trae cada ${purchaseUnit.toLowerCase()}?',
              controller: d.factor,
              unit: u,
              decimals: p.unit.decimals ? 3 : 0,
              onChanged: (_) => onChanged(),
            ),
            if (p.unit.decimals) ...[
              const SizedBox(height: CaseritoSpacing.sm),
              DecimalField(
                key: ValueKey('${d.hashCode}-tol-$u'),
                label:
                    'Más o menos por ${purchaseUnit.toLowerCase()} (opcional)',
                controller: d.tolerance,
                unit: u,
                decimals: 3,
                helper:
                    'Si dice 50 $u pero puede traer 49 o 51, pon 1. '
                    'El stock se verá aproximado.',
                onChanged: (_) => onChanged(),
              ),
            ],
          ],
          const SizedBox(height: CaseritoSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DecimalField(
                  key: ValueKey('${d.hashCode}-qty-${d.bulk}'),
                  label: 'Cantidad',
                  controller: d.quantity,
                  unit: d.bulk ? purchaseUnit.toLowerCase() : u,
                  decimals: d.bulk || !p.unit.decimals ? 0 : 3,
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: CaseritoSpacing.sm),
              Expanded(
                child: DecimalField(
                  key: ValueKey('${d.hashCode}-cost'),
                  label: 'Pagaste en total',
                  controller: d.cost,
                  prefix: 'S/',
                  decimals: 2,
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          NeuWell(
            radius: CaseritoRadii.md,
            padding: const EdgeInsets.all(CaseritoSpacing.sm),
            child: summary(),
          ),
          const SizedBox(height: CaseritoSpacing.md),
          Text('Vencimiento', style: theme.textTheme.titleSmall),
          const SizedBox(height: CaseritoSpacing.xs),
          Wrap(
            spacing: CaseritoSpacing.xs,
            runSpacing: CaseritoSpacing.xs,
            children: [
              expiryChip('No vence', null),
              expiryChip('En 7 días', 7),
              expiryChip('En 1 mes', 30),
              expiryChip('En 3 meses', 90),
              expiryChip('En 6 meses', 180),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          TextField(
            controller: d.expiryText,
            keyboardType: TextInputType.datetime,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9/]')),
            ],
            maxLength: 10,
            onChanged: (v) {
              d.expiry = parseExpiry(v);
              d.noExpiry = v.trim().isEmpty;
              onChanged();
            },
            decoration: InputDecoration(
              labelText: 'O escribe la fecha del empaque',
              hintText: '15/03/27',
              prefixIcon: const Icon(Icons.event_outlined),
              errorText: d.expiryText.text.isNotEmpty && d.expiry == null
                  ? 'Usa el formato día/mes/año'
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
