import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../../fiados/presentation/fiados_controller.dart';
import '../../inventario/presentation/widgets/presentation_picker.dart';
import '../domain/encargo.dart';
import 'encargos_controller.dart';

/// Nuevo encargo o edición: quién, qué y para cuándo.
class EncargoFormPage extends ConsumerStatefulWidget {
  const EncargoFormPage({super.key, this.encargoId});

  final String? encargoId;

  @override
  ConsumerState<EncargoFormPage> createState() => _EncargoFormPageState();
}

class _EncargoFormPageState extends ConsumerState<EncargoFormPage> {
  late final Encargo? _original = widget.encargoId == null
      ? null
      : ref.read(encargosProvider.notifier).byId(widget.encargoId!);
  late final _name = TextEditingController(text: _original?.customerName);
  late final _phone = TextEditingController(text: _original?.phone);
  late final _note = TextEditingController(text: _original?.note);
  final _free = TextEditingController();
  late String? _customerId = _original?.customerId;
  late final List<EncargoItem> _items = [...?_original?.items];

  /// Día elegido (0 hoy, 1 mañana, 2 pasado) o nulo = sin fecha.
  int? _day;

  /// Hora elegida.
  int _hour = 17;
  List<String> _errors = const [];
  late bool _consent = _original?.consentAt != null;

  @override
  void initState() {
    super.initState();
    final due = _original?.due;
    if (due != null) {
      final now = ref.read(clockProvider)();
      final today = DateTime(now.year, now.month, now.day);
      final d = DateTime(due.year, due.month, due.day).difference(today).inDays;
      _day = d.clamp(0, 2);
      _hour = due.hour;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    _free.dispose();
    super.dispose();
  }

  DateTime? _due() {
    final day = _day;
    if (day == null) return null;
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day + day, _hour);
  }

  Future<void> _addFromInventory() async {
    final picked = await showPresentationPicker(
      context,
      title: '¿Qué te encargaron?',
    );
    if (picked == null) return;
    final (t, p) = picked;
    setState(() {
      final i = _items.indexWhere((x) => x.presentationId == p.id);
      if (i >= 0) {
        _items[i] = _items[i].copyWith(quantity: _items[i].quantity + 1);
      } else {
        _items.add(
          EncargoItem(
            name: t.saleNameFor(p),
            quantity: 1,
            unitShort: p.unit.short,
            presentationId: p.id,
            typeId: t.id,
          ),
        );
      }
    });
  }

  void _addFree() {
    final text = _free.text.trim();
    if (text.isEmpty) return;
    setState(
      () =>
          _items.add(EncargoItem(name: text, quantity: 1, unitShort: 'unid.')),
    );
    _free.clear();
  }

  void _save() {
    final now = ref.read(clockProvider)();
    final e = Encargo(
      id: _original?.id ?? EncargosController.newId(),
      customerName: _name.text.trim(),
      customerId: _customerId,
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      items: _items,
      createdAt: _original?.createdAt ?? now,
      due: _due(),
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
      status: _original?.status ?? EncargoStatus.pendiente,
      isFictitious: _original?.isFictitious ?? false,
      consentAt: _consent ? (_original?.consentAt ?? now) : null,
    );
    final errors = [
      ...validateEncargo(e),
      if (!_consent) 'Marca la casilla de permiso para guardar sus datos.',
    ];
    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      HapticFeedback.heavyImpact();
      return;
    }
    ref.read(encargosProvider.notifier).upsert(e);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SuccessCheck(size: 26),
            const SizedBox(width: CaseritoSpacing.sm),
            Expanded(
              child: Text(
                _original == null ? 'Encargo anotado' : 'Encargo actualizado',
              ),
            ),
          ],
        ),
      ),
    );
    context.go('/encargos/${e.id}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final customers = ref
        .watch(accountsProvider)
        .map((a) => a.customer)
        .toList();

    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleLarge),
          ),
          const SizedBox(height: CaseritoSpacing.sm),
          child,
        ],
      ),
    );

    ChoiceChip chip(String label, bool selected, VoidCallback onTap) =>
        ChoiceChip(
          label: Text(label),
          selected: selected,
          showCheckmark: false,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          onSelected: (_) => setState(onTap),
        );

    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Cerrar sin guardar',
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/encargos'),
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(_original == null ? 'Nuevo encargo' : 'Editar encargo'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  CaseritoSpacing.lg,
                  CaseritoSpacing.sm,
                  CaseritoSpacing.lg,
                  CaseritoSpacing.xxl,
                ),
                children: [
                  section(
                    '¿Para quién?',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (customers.isNotEmpty) ...[
                          Wrap(
                            spacing: CaseritoSpacing.xs,
                            runSpacing: CaseritoSpacing.xs,
                            children: [
                              for (final c in customers.take(8))
                                chip(c.name, _customerId == c.id, () {
                                  _customerId = c.id;
                                  _name.text = c.name;
                                  // Ya dio su permiso como cliente.
                                  if (c.consentAt != null) _consent = true;
                                  if (c.phone != null) _phone.text = c.phone!;
                                }),
                            ],
                          ),
                          const SizedBox(height: CaseritoSpacing.sm),
                        ],
                        TextField(
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          maxLength: 40,
                          // Escribir a mano desliga al cliente de fiados.
                          onChanged: (_) => setState(() => _customerId = null),
                          decoration: const InputDecoration(
                            labelText: 'Nombre *',
                            hintText: 'Señora Marta',
                          ),
                        ),
                        TextField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          maxLength: 9,
                          decoration: const InputDecoration(
                            labelText: 'Celular (opcional)',
                            hintText: '9 dígitos',
                            helperText: 'Para avisarle cuando esté listo.',
                            prefixIcon: Icon(Icons.phone_iphone_rounded),
                          ),
                        ),
                        ConsentCheckbox(
                          value: _consent,
                          showError: _errors.isNotEmpty && !_consent,
                          onChanged: (v) => setState(() => _consent = v),
                        ),
                      ],
                    ),
                  ),
                  section(
                    '¿Qué encargó?',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, item) in _items.indexed)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: CaseritoSpacing.sm,
                            ),
                            child: NeuSurface(
                              level: 1,
                              radius: CaseritoRadii.md,
                              padding: const EdgeInsets.all(CaseritoSpacing.sm),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.name.replaceAll(' (ficticio)', ''),
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Menos',
                                    onPressed: () => setState(() {
                                      final q =
                                          item.quantity -
                                          (item.unitShort == 'kg' ? 0.5 : 1);
                                      if (q <= 0) {
                                        _items.removeAt(i);
                                      } else {
                                        _items[i] = item.copyWith(quantity: q);
                                      }
                                    }),
                                    icon: const Icon(Icons.remove_rounded),
                                  ),
                                  Text(
                                    '${formatQuantity(item.quantity)} ${item.unitShort}',
                                    style: CaseritoTypography.money(
                                      context,
                                      16,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Más',
                                    onPressed: () => setState(
                                      () => _items[i] = item.copyWith(
                                        quantity:
                                            item.quantity +
                                            (item.unitShort == 'kg' ? 0.5 : 1),
                                      ),
                                    ),
                                    icon: const Icon(Icons.add_rounded),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        SecondaryButton(
                          label: 'Agregar del inventario',
                          icon: Icons.inventory_2_outlined,
                          expand: true,
                          onPressed: _addFromInventory,
                        ),
                        const SizedBox(height: CaseritoSpacing.sm),
                        TextField(
                          controller: _free,
                          textCapitalization: TextCapitalization.sentences,
                          onSubmitted: (_) => _addFree(),
                          decoration: InputDecoration(
                            labelText: 'O escribe algo que no vendes',
                            hintText: 'Balón de gas, torta',
                            suffixIcon: IconButton(
                              tooltip: 'Agregar',
                              onPressed: _addFree,
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  section(
                    '¿Para cuándo?',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: CaseritoSpacing.xs,
                          runSpacing: CaseritoSpacing.xs,
                          children: [
                            chip('Sin fecha', _day == null, () => _day = null),
                            chip('Hoy', _day == 0, () => _day = 0),
                            chip('Mañana', _day == 1, () => _day = 1),
                            chip('Pasado mañana', _day == 2, () => _day = 2),
                          ],
                        ),
                        if (_day != null) ...[
                          const SizedBox(height: CaseritoSpacing.sm),
                          Wrap(
                            spacing: CaseritoSpacing.xs,
                            runSpacing: CaseritoSpacing.xs,
                            children: [
                              for (final (label, h) in const [
                                ('9 a. m.', 9),
                                ('12 del día', 12),
                                ('5 p. m.', 17),
                                ('8 p. m.', 20),
                              ])
                                chip(label, _hour == h, () => _hour = h),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  section(
                    'Nota (opcional)',
                    TextField(
                      controller: _note,
                      maxLength: 120,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Pasa a recogerlo saliendo del trabajo',
                      ),
                    ),
                  ),
                  if (_errors.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: CaseritoSpacing.md,
                      ),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _errors.map((e) => '• $e').join('\n'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.error,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  PrimaryButton(
                    label: _original == null
                        ? 'Anotar encargo'
                        : 'Guardar cambios',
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
