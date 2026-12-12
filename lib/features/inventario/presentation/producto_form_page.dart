import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/router/destinations.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../compras/domain/compra.dart';
import '../../compras/presentation/compras_controller.dart';
import '../../ventas/domain/producto_venta.dart';
import '../data/product_image_store.dart';
import '../domain/producto.dart';
import '../domain/validacion_producto.dart';
import 'inventario_controller.dart';
import 'widgets/product_image.dart';

final productImageStoreProvider = Provider<ProductImageStore>(
  (ref) => ProductImageStore(),
);

/// Categorías sugeridas para empezar (la dueña puede crear otras).
const suggestedCategories = [
  'Abarrotes',
  'Bebidas',
  'Lácteos',
  'Panadería',
  'Frescos',
  'Limpieza',
  'Higiene',
  'Golosinas',
  'Piqueos',
];

/// Nuevo producto o edición: nombre, categoría, foto o ilustración y sus
/// presentaciones, cada una con su precio por unidad o por kilo.
class ProductoFormPage extends ConsumerStatefulWidget {
  const ProductoFormPage({super.key, this.typeId});

  /// Nulo = producto nuevo.
  final String? typeId;

  @override
  ConsumerState<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _PresentationDraft {
  _PresentationDraft({
    required this.id,
    String label = '',
    this.unit = SaleUnit.unidad,
    int priceCents = 0,
    double stock = 0,
    double minStock = 0,
    String? barcode,
    this.nearestExpiry,
    this.isNew = true,
  }) : label = TextEditingController(text: label),
       price = TextEditingController(
         // Sin separador de miles: el campo acepta coma o punto decimal.
         text: priceCents == 0 ? '' : (priceCents / 100).toStringAsFixed(2),
       ),
       stock = TextEditingController(
         text: stock == 0 ? '' : formatQuantity(stock),
       ),
       minStock = TextEditingController(
         text: minStock == 0 ? '' : formatQuantity(minStock),
       ),
       barcode = TextEditingController(text: barcode ?? '');

  final String id;
  final TextEditingController label;
  SaleUnit unit;
  final TextEditingController price;
  final TextEditingController stock;
  final TextEditingController minStock;
  final TextEditingController barcode;
  final DateTime? nearestExpiry;

  /// Presentación nueva: su stock inicial entra como un lote, con su costo
  /// y vencimiento.
  final bool isNew;
  final TextEditingController cost = TextEditingController();
  final TextEditingController expiryText = TextEditingController();
  DateTime? expiry;

  int? get costCents => parseSolesToCents(cost.text);
  double get stockValue => parseDecimal(stock.text) ?? 0;

  Presentation toPresentation() => Presentation(
    id: id,
    label: label.text.trim(),
    unit: unit,
    priceCents: parseSolesToCents(price.text) ?? 0,
    stock: parseDecimal(stock.text) ?? 0,
    minStock: parseDecimal(minStock.text) ?? 0,
    barcode: barcode.text.trim().isEmpty ? null : barcode.text.trim(),
    nearestExpiry: nearestExpiry,
  );

  void dispose() {
    label.dispose();
    price.dispose();
    stock.dispose();
    minStock.dispose();
    barcode.dispose();
    cost.dispose();
    expiryText.dispose();
  }
}

class _ProductoFormPageState extends ConsumerState<ProductoFormPage> {
  late final ProductType? _original = widget.typeId == null
      ? null
      : ref.read(inventoryProvider.notifier).byId(widget.typeId!);
  late final String _id = _original?.id ?? InventoryController.newId('t');
  late final _name = TextEditingController(text: _original?.name ?? '');
  late final _otherCategory = TextEditingController();
  late String _category = _original?.category ?? '';
  late ProductArt? _art = _original?.art;
  late String? _imagePath = _original?.imagePath;
  late final List<_PresentationDraft> _drafts = [
    if (_original != null)
      for (final p in _original.presentations)
        _PresentationDraft(
          id: p.id,
          label: p.label,
          unit: p.unit,
          priceCents: p.priceCents,
          stock: p.stock,
          minStock: p.minStock,
          barcode: p.barcode,
          nearestExpiry: p.nearestExpiry,
          isNew: false,
        )
    else
      _PresentationDraft(id: InventoryController.newId('p')),
  ];
  late ExpiryKind _expiryKind = _original?.expiryKind ?? ExpiryKind.none;

  /// La dueña eligió cómo vence (ya no se sugiere por la categoría).
  late bool _kindChosen = _original != null;
  late final _shelfLife = TextEditingController(
    text: _original?.shelfLifeDays?.toString() ?? '',
  );
  late final _alertDays = TextEditingController(
    text: _original?.alertDays?.toString() ?? '',
  );
  List<String> _errors = const [];
  bool _busyPhoto = false;

  bool get _isNew => _original == null;

  @override
  void dispose() {
    _name.dispose();
    _otherCategory.dispose();
    _shelfLife.dispose();
    _alertDays.dispose();
    for (final d in _drafts) {
      d.dispose();
    }
    super.dispose();
  }

  ProductType _build() => ProductType(
    id: _id,
    name: _name.text.trim(),
    category: _category == '__otra' ? _otherCategory.text.trim() : _category,
    presentations: [for (final d in _drafts) d.toPresentation()],
    art: _art,
    imagePath: _imagePath,
    isFictitious: _original?.isFictitious ?? false,
    expiryKind: _expiryKind,
    shelfLifeDays: _expiryKind == ExpiryKind.fresh
        ? int.tryParse(_shelfLife.text.trim())
        : null,
    alertDays: _expiryKind == ExpiryKind.none
        ? null
        : int.tryParse(_alertDays.text.trim()),
  );

  void _save() {
    final type = _build();
    final inv = ref.read(inventoryProvider.notifier);
    final errors = [
      ...validateProduct(
        type,
        barcodeTaken: (code, pid) =>
            inv.barcodeInUse(code, exceptPresentationId: pid),
      ),
      for (final (i, d) in _drafts.indexed)
        if (d.isNew &&
            _expiryKind == ExpiryKind.package &&
            d.expiryText.text.trim().isNotEmpty &&
            d.expiry == null)
          'La fecha de vencimiento${_drafts.length > 1 ? ' de la presentación ${i + 1}' : ''} '
              'no es válida. Escríbela como 15/03/27.',
    ];
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      HapticFeedback.heavyImpact();
      return;
    }
    // Los lotes se cargan ANTES de guardar el producto (en modo demostración
    // se arman a partir del inventario y duplicarían el stock inicial).
    final lots = ref.read(lotsProvider.notifier);
    inv.upsert(type);
    _addInitialLots(type, lots);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SuccessCheck(size: 26),
            const SizedBox(width: CaseritoSpacing.sm),
            Expanded(
              child: Text(_isNew ? 'Producto creado' : 'Cambios guardados'),
            ),
          ],
        ),
      ),
    );
    context.go('/inventario/${type.id}');
  }

  /// El stock inicial de una presentación nueva entra como un lote: con su
  /// costo (para saber cuánto se gana) y su vencimiento.
  void _addInitialLots(ProductType type, LotsController lots) {
    final now = ref.read(clockProvider)();
    final inv = ref.read(inventoryProvider.notifier);
    for (final d in _drafts) {
      final qty = d.stockValue;
      if (!d.isNew || qty <= 0) continue;
      final expiry = _expiryKind == ExpiryKind.package
          ? d.expiry
          : type.suggestedExpiry(now);
      final cost = d.costCents ?? 0;
      if (cost > 0) {
        lots.addLot(
          Lot(
            id: LotsController.newId('lote'),
            presentationId: d.id,
            quantity: qty,
            remaining: qty,
            unitCostCents: cost,
            receivedAt: now,
            expiry: expiry,
          ),
        );
      } else if (expiry != null) {
        inv.setNearestExpiry(d.id, expiry);
      }
    }
  }

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: '¿Eliminar este producto?',
      message:
          'Se quitan sus ${_drafts.length} presentaciones del inventario. '
          'Las ventas ya registradas no cambian.',
      confirmLabel: 'Eliminar producto',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !mounted) return;
    ref.read(inventoryProvider.notifier).remove(_id);
    await ref.read(productImageStoreProvider).delete(_imagePath);
    if (mounted) context.go(AppDestination.inventario.path);
  }

  Future<void> _pickPhoto(PhotoSource source) async {
    setState(() => _busyPhoto = true);
    final result = await ref.read(productImageStoreProvider).pick(source, _id);
    if (!mounted) return;
    setState(() => _busyPhoto = false);
    switch (result) {
      case PhotoSaved(:final path):
        setState(() => _imagePath = path);
      case PhotoRejected(:final reason):
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(reason)));
      case PhotoCancelled():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final existing = ref.watch(categoriesProvider);
    final categories = {...suggestedCategories, ...existing}.toList();
    final preview = _build();

    Widget section(String title, Widget child, {String? help}) => Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleLarge),
          ),
          if (help != null)
            Text(
              help,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: CaseritoSpacing.md),
          child,
        ],
      ),
    );

    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Cerrar sin guardar',
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(AppDestination.inventario.path),
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(_isNew ? 'Nuevo producto' : 'Editar producto'),
          actions: [
            if (!_isNew)
              IconButton(
                tooltip: 'Eliminar producto',
                onPressed: _delete,
                icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
              ),
            const SizedBox(width: CaseritoSpacing.xs),
          ],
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
                  section(
                    'Foto',
                    help:
                        'Una foto propia o, si prefieres, una ilustración. '
                        'Se guarda solo en este equipo.',
                    _PhotoPicker(
                      preview: preview,
                      busy: _busyPhoto,
                      hasPhoto: _imagePath != null,
                      selectedArt: _art ?? preview.effectiveArt,
                      onCamera: ProductImageStore.cameraAvailable
                          ? () => _pickPhoto(PhotoSource.camera)
                          : null,
                      onGallery: () => _pickPhoto(PhotoSource.gallery),
                      onRemovePhoto: () => setState(() => _imagePath = null),
                      onArt: (a) => setState(() => _art = a),
                    ),
                  ),
                  section(
                    'Datos',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _name,
                          textCapitalization: TextCapitalization.sentences,
                          maxLength: 60,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Nombre del producto *',
                            hintText: 'Aceite vegetal',
                            helperText:
                                'El tipo, sin tamaño: los tamaños van en '
                                'presentaciones.',
                          ),
                        ),
                        const SizedBox(height: CaseritoSpacing.md),
                        Text('Categoría *', style: theme.textTheme.titleSmall),
                        const SizedBox(height: CaseritoSpacing.xs),
                        Wrap(
                          spacing: CaseritoSpacing.xs,
                          runSpacing: CaseritoSpacing.xs,
                          children: [
                            for (final c in categories)
                              Builder(
                                builder: (context) {
                                  final tone = context.categories.of(c);
                                  return ChoiceChip(
                                    avatar: Icon(
                                      tone.icon,
                                      size: 18,
                                      color: tone.foreground,
                                    ),
                                    label: Text(c),
                                    selected: _category == c,
                                    showCheckmark: false,
                                    selectedColor: tone.background,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.padded,
                                    onSelected: (_) => setState(() {
                                      _category = c;
                                      if (!_kindChosen) {
                                        _expiryKind = ExpiryKind.suggestedFor(
                                          c,
                                        );
                                      }
                                    }),
                                  );
                                },
                              ),
                            ChoiceChip(
                              avatar: const Icon(Icons.add_rounded, size: 18),
                              label: const Text('Otra'),
                              selected: _category == '__otra',
                              showCheckmark: false,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.padded,
                              onSelected: (_) =>
                                  setState(() => _category = '__otra'),
                            ),
                          ],
                        ),
                        if (_category == '__otra') ...[
                          const SizedBox(height: CaseritoSpacing.sm),
                          TextField(
                            controller: _otherCategory,
                            autofocus: true,
                            textCapitalization: TextCapitalization.sentences,
                            maxLength: 30,
                            decoration: const InputDecoration(
                              labelText: 'Nombre de la categoría',
                              hintText: 'Mascotas',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  section(
                    'Vencimiento',
                    help:
                        'Cada compra queda con su propia fecha: lo que vence '
                        'primero se vende primero.',
                    _ExpirySettings(
                      kind: _expiryKind,
                      shelfLife: _shelfLife,
                      alertDays: _alertDays,
                      onKind: (k) => setState(() {
                        _expiryKind = k;
                        _kindChosen = true;
                      }),
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  section(
                    'Presentaciones y precios',
                    help:
                        'Cada tamaño o forma de venta con su precio: por '
                        'unidad (botella de 1 L) o por kilo (a granel).',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, d) in _drafts.indexed) ...[
                          _PresentationEditor(
                            key: ValueKey(d.id),
                            index: i,
                            draft: d,
                            expiryKind: _expiryKind,
                            freshExpiry: preview.suggestedExpiry(
                              ref.read(clockProvider)(),
                            ),
                            canRemove: _drafts.length > 1,
                            onChanged: () => setState(() {}),
                            onRemove: () => setState(() {
                              _drafts.removeAt(i).dispose();
                            }),
                          ),
                          const SizedBox(height: CaseritoSpacing.md),
                        ],
                        SecondaryButton(
                          label: 'Agregar presentación',
                          icon: Icons.add_rounded,
                          expand: true,
                          onPressed: () => setState(
                            () => _drafts.add(
                              _PresentationDraft(
                                id: InventoryController.newId('p'),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_errors.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: CaseritoSpacing.md,
                      ),
                      child: Semantics(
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
                                      color:
                                          context.statusColors.out.foreground,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  PrimaryButton(
                    label: _isNew ? 'Guardar producto' : 'Guardar cambios',
                    icon: Icons.check_rounded,
                    expand: true,
                    onPressed: _save,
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

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker({
    required this.preview,
    required this.busy,
    required this.hasPhoto,
    required this.selectedArt,
    required this.onCamera,
    required this.onGallery,
    required this.onRemovePhoto,
    required this.onArt,
  });

  final ProductType preview;
  final bool busy;
  final bool hasPhoto;
  final ProductArt selectedArt;
  final VoidCallback? onCamera;
  final VoidCallback onGallery;
  final VoidCallback onRemovePhoto;
  final ValueChanged<ProductArt> onArt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttons = Wrap(
      spacing: CaseritoSpacing.sm,
      runSpacing: CaseritoSpacing.sm,
      children: [
        if (onCamera != null)
          SecondaryButton(
            label: 'Tomar foto',
            icon: Icons.photo_camera_outlined,
            onPressed: busy ? null : onCamera,
          ),
        SecondaryButton(
          label: onCamera != null ? 'Elegir de galería' : 'Elegir imagen',
          icon: Icons.photo_library_outlined,
          onPressed: busy ? null : onGallery,
        ),
        if (hasPhoto)
          TextButton.icon(
            onPressed: onRemovePhoto,
            icon: const Icon(Icons.hide_image_outlined),
            label: const Text('Quitar foto'),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ProductImage(type: preview, size: 120),
            const SizedBox(width: CaseritoSpacing.lg),
            Expanded(child: buttons),
          ],
        ),
        if (!hasPhoto) ...[
          const SizedBox(height: CaseritoSpacing.md),
          Text('O elige una ilustración', style: theme.textTheme.titleSmall),
          const SizedBox(height: CaseritoSpacing.xs),
          Wrap(
            spacing: CaseritoSpacing.sm,
            runSpacing: CaseritoSpacing.sm,
            children: [
              for (final a in ProductArt.values)
                NeuPressable(
                  onPressed: () => onArt(a),
                  selected: a == selectedArt,
                  semanticLabel: 'Ilustración: ${a.label}',
                  tooltip: a.label,
                  radius: CaseritoRadii.md,
                  level: 1,
                  minSize: const Size.square(64),
                  child: ProductArtwork(
                    art: a,
                    category: preview.category,
                    size: 48,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _PresentationEditor extends StatelessWidget {
  const _PresentationEditor({
    super.key,
    required this.index,
    required this.draft,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
    this.expiryKind = ExpiryKind.none,
    this.freshExpiry,
  });

  final int index;
  final _PresentationDraft draft;
  final ExpiryKind expiryKind;

  /// Fresco: fecha en que vencería lo que entra hoy.
  final DateTime? freshExpiry;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final u = draft.unit;
    final unitWord = switch (u) {
      SaleUnit.kg => 'kilo',
      SaleUnit.litro => 'litro',
      SaleUnit.metro => 'metro',
      SaleUnit.unidad => 'unidad',
    };

    return NeuSurface(
      level: 1.5,
      radius: CaseritoRadii.lg,
      padding: const EdgeInsets.all(CaseritoSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Presentación ${index + 1}',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (canRemove)
                IconButton(
                  tooltip: 'Quitar presentación ${index + 1}',
                  onPressed: onRemove,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.error,
                  ),
                ),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.xs),
          TextField(
            controller: draft.label,
            maxLength: 30,
            onChanged: (_) => onChanged(),
            decoration: const InputDecoration(
              labelText: 'Tamaño o forma',
              hintText: '1 L · 600 ml · Bolsa 5 kg · A granel',
            ),
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          Text('Se vende por', style: theme.textTheme.titleSmall),
          const SizedBox(height: CaseritoSpacing.xs),
          NeuSegmented<SaleUnit>(
            selected: u,
            onChanged: (v) {
              draft.unit = v;
              onChanged();
            },
            segments: const [
              NeuSegment(value: SaleUnit.unidad, label: 'Unidad'),
              NeuSegment(value: SaleUnit.kg, label: 'Kilo'),
              NeuSegment(value: SaleUnit.litro, label: 'Litro'),
            ],
          ),
          const SizedBox(height: CaseritoSpacing.md),
          DecimalField(
            key: ValueKey('${draft.id}-precio'),
            label: 'Precio por $unitWord',
            controller: draft.price,
            prefix: 'S/',
            decimals: 2,
            required: true,
            max: 99999,
            onChanged: (_) => onChanged(),
          ),
          if (draft.isNew) ...[
            const SizedBox(height: CaseritoSpacing.md),
            DecimalField(
              key: ValueKey('${draft.id}-costo'),
              label: 'Te costó por $unitWord',
              controller: draft.cost,
              prefix: 'S/',
              decimals: 2,
              max: 99999,
              helper: 'Opcional: para saber cuánto ganas.',
              onChanged: (_) => onChanged(),
            ),
            _MarginLine(
              priceCents: parseSolesToCents(draft.price.text),
              costCents: draft.costCents,
              unitWord: unitWord,
            ),
          ],
          const SizedBox(height: CaseritoSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DecimalField(
                  key: ValueKey('${draft.id}-stock-$u'),
                  label: 'Stock actual',
                  controller: draft.stock,
                  unit: u.short,
                  decimals: u.decimals ? 3 : 0,
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: CaseritoSpacing.sm),
              Expanded(
                child: DecimalField(
                  key: ValueKey('${draft.id}-min-$u'),
                  label: 'Avisar bajo',
                  controller: draft.minStock,
                  unit: u.short,
                  decimals: u.decimals ? 3 : 0,
                  helper: 'Stock mínimo',
                ),
              ),
            ],
          ),
          if (draft.isNew && draft.stockValue > 0) ...[
            if (expiryKind == ExpiryKind.package) ...[
              const SizedBox(height: CaseritoSpacing.md),
              TextField(
                key: ValueKey('${draft.id}-vence'),
                controller: draft.expiryText,
                keyboardType: TextInputType.datetime,
                maxLength: 10,
                onChanged: (v) {
                  draft.expiry = parseExpiry(v);
                  onChanged();
                },
                decoration: InputDecoration(
                  labelText: 'Vence el (fecha del envase)',
                  hintText: '15/03/27',
                  prefixIcon: const Icon(Icons.event_outlined),
                  helperText: draft.expiry == null
                      ? 'Opcional. Día/mes/año.'
                      : formatDate(draft.expiry!),
                ),
              ),
            ],
            if (expiryKind == ExpiryKind.fresh) ...[
              const SizedBox(height: CaseritoSpacing.sm),
              Text(
                freshExpiry == null
                    ? 'Escribe arriba cuántos días dura para calcular su '
                          'vencimiento.'
                    : 'Lo de hoy vence el ${formatDate(freshExpiry!)}.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: context.statusColors.expiring.foreground,
                ),
              ),
            ],
          ],
          const SizedBox(height: CaseritoSpacing.md),
          TextField(
            controller: draft.barcode,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 14,
            decoration: const InputDecoration(
              labelText: 'Código de barras (opcional)',
              prefixIcon: Icon(Icons.qr_code_2_rounded),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cómo vence el producto y cuándo avisar.
class _ExpirySettings extends StatelessWidget {
  const _ExpirySettings({
    required this.kind,
    required this.shelfLife,
    required this.alertDays,
    required this.onKind,
    required this.onChanged,
  });

  final ExpiryKind kind;
  final TextEditingController shelfLife;
  final TextEditingController alertDays;
  final ValueChanged<ExpiryKind> onKind;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final explain = switch (kind) {
      ExpiryKind.none => 'Arroz, azúcar, fideos: no se controla la fecha.',
      ExpiryKind.package =>
        'Leche, refrescos, latas: al comprar escribes la fecha impresa.',
      ExpiryKind.fresh =>
        'Verduras, huevos, pan: la fecha se calcula sola desde el día de la '
            'compra.',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NeuSegmented<ExpiryKind>(
          selected: kind,
          onChanged: onKind,
          segments: const [
            NeuSegment(value: ExpiryKind.none, label: 'No vence'),
            NeuSegment(value: ExpiryKind.package, label: 'Con fecha'),
            NeuSegment(value: ExpiryKind.fresh, label: 'Fresco'),
          ],
        ),
        const SizedBox(height: CaseritoSpacing.xs),
        Text(
          explain,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (kind != ExpiryKind.none) ...[
          const SizedBox(height: CaseritoSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (kind == ExpiryKind.fresh) ...[
                Expanded(
                  child: DecimalField(
                    key: const ValueKey('dura-dias'),
                    label: 'Dura unos',
                    controller: shelfLife,
                    unit: 'días',
                    decimals: 0,
                    max: 365,
                    required: true,
                    helper: 'Antes de perder su valor.',
                    onChanged: (_) => onChanged(),
                  ),
                ),
                const SizedBox(width: CaseritoSpacing.sm),
              ],
              Expanded(
                child: DecimalField(
                  key: const ValueKey('avisar-dias'),
                  label: 'Avisarme',
                  controller: alertDays,
                  unit: 'días antes',
                  decimals: 0,
                  max: 365,
                  helper:
                      'Si lo dejas vacío: '
                      '${kind == ExpiryKind.fresh ? 1 : 7} '
                      '${kind == ExpiryKind.fresh ? 'día' : 'días'}.',
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// "Ganas S/ 0.70 por kilo (16 %)" o un aviso si se vende al costo o menos.
class _MarginLine extends StatelessWidget {
  const _MarginLine({
    required this.priceCents,
    required this.costCents,
    required this.unitWord,
  });

  final int? priceCents;
  final int? costCents;
  final String unitWord;

  @override
  Widget build(BuildContext context) {
    final price = priceCents ?? 0;
    final cost = costCents ?? 0;
    if (price <= 0 || cost <= 0) return const SizedBox.shrink();
    final gain = price - cost;
    final tone = gain > 0
        ? context.statusColors.normal
        : context.statusColors.out;
    final text = gain > 0
        ? 'Ganas ${formatCents(gain)} por $unitWord '
              '(${marginPercent(cost, price).toStringAsFixed(0)} % del precio).'
        : gain == 0
        ? 'Lo vendes al mismo precio que te costó: no ganas nada.'
        : 'Lo vendes más barato de lo que te costó: pierdes '
              '${formatCents(-gain)} por $unitWord.';
    return Padding(
      padding: const EdgeInsets.only(top: CaseritoSpacing.xs),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              gain > 0
                  ? Icons.trending_up_rounded
                  : Icons.warning_amber_rounded,
              size: 20,
              color: tone.foreground,
            ),
            const SizedBox(width: CaseritoSpacing.xs),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tone.foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
