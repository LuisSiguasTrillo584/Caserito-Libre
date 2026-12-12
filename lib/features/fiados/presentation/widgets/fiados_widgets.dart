import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/telefono.dart';
import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/fiado.dart';
import '../fiados_controller.dart';

/// Avatar con iniciales en un color estable para cada persona.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.customer, this.size = 48});

  final Customer customer;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tones = context.categories.tones;
    final (fg, bg) = tones[customer.name.hashCode.abs() % tones.length];
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(
            color: context.brand.warm.withValues(alpha: 0.45),
            width: size >= 80 ? 2 : 1.2,
          ),
        ),
        child: Text(
          customer.initials,
          style: CaseritoTypography.serif(size * 0.4).copyWith(color: fg),
        ),
      ),
    );
  }
}

/// Hoja para crear o editar un cliente. Devuelve el id del cliente o nulo.
Future<String?> showCustomerSheet(
  BuildContext context,
  WidgetRef ref, {
  Customer? existing,
  String initialName = '',
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    sheetAnimationStyle: CaseritoMotion.sheetStyle,
    builder: (context) =>
        _CustomerSheet(existing: existing, initialName: initialName),
  );
}

class _CustomerSheet extends ConsumerStatefulWidget {
  const _CustomerSheet({this.existing, this.initialName = ''});

  final Customer? existing;
  final String initialName;

  @override
  ConsumerState<_CustomerSheet> createState() => _CustomerSheetState();
}

class _CustomerSheetState extends ConsumerState<_CustomerSheet> {
  late final _name = TextEditingController(
    text: widget.existing?.name ?? widget.initialName,
  );
  late final _phone = TextEditingController(text: widget.existing?.phone ?? '');
  late final _limit = TextEditingController(
    text: widget.existing?.creditLimitCents == null
        ? ''
        : (widget.existing!.creditLimitCents! / 100).toStringAsFixed(2),
  );
  String? _error;
  late bool _consent = widget.existing?.consentAt != null;
  bool _consentError = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _limit.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final phone = _phone.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Escribe el nombre del cliente.');
      return;
    }
    if (phone.isNotEmpty && !isValidPhone(phone)) {
      setState(
        () => _error = 'El celular debe tener 9 números y empezar con 9.',
      );
      return;
    }
    if (!_consent) {
      setState(() {
        _consentError = true;
        _error = 'Marca la casilla de permiso para guardar sus datos.';
      });
      return;
    }
    final limitCents = _limit.text.trim().isEmpty
        ? null
        : parseSolesToCents(_limit.text);
    final ctrl = ref.read(fiadosProvider.notifier);
    final existing = widget.existing;
    if (existing == null) {
      Navigator.of(context).pop(
        ctrl.addCustomer(
          name: name,
          phone: phone.isEmpty ? null : phone,
          creditLimitCents: limitCents,
        ),
      );
    } else {
      ctrl.updateCustomer(
        existing.copyWith(
          name: name,
          phone: phone.isEmpty ? null : phone,
          clearPhone: phone.isEmpty,
          creditLimitCents: limitCents,
          clearLimit: limitCents == null,
          consentAt: existing.consentAt ?? DateTime.now(),
        ),
      );
      Navigator.of(context).pop(existing.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            Text(
              widget.existing == null ? 'Nuevo cliente' : 'Editar cliente',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: CaseritoSpacing.md),
            TextField(
              controller: _name,
              autofocus: widget.existing == null && widget.initialName.isEmpty,
              textCapitalization: TextCapitalization.words,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Nombre *',
                hintText: 'Rosa, la del puesto de flores',
              ),
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              maxLength: 9,
              decoration: const InputDecoration(
                labelText: 'Celular (opcional)',
                hintText: '9 dígitos',
                helperText: 'Para enviarle recordatorios por WhatsApp.',
                prefixIcon: Icon(Icons.phone_iphone_rounded),
              ),
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            DecimalField(
              label: 'Límite de fiado (opcional)',
              controller: _limit,
              prefix: 'S/',
              decimals: 2,
              helper: 'Si lo pasa, la app te avisa. Tú decides.',
            ),
            ConsentCheckbox(
              value: _consent,
              showError: _consentError,
              onChanged: (v) => setState(() => _consent = v),
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Estos datos se guardan solo en este equipo y puedes '
                    'borrarlos cuando quieras.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: CaseritoSpacing.sm),
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: CaseritoSpacing.lg),
            PrimaryButton(
              label: 'Guardar cliente',
              icon: Icons.check_rounded,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Hoja para registrar un abono. Devuelve true si se registró.
Future<bool> showAbonoSheet(
  BuildContext context,
  WidgetRef ref,
  CustomerAccount account,
) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    sheetAnimationStyle: CaseritoMotion.sheetStyle,
    builder: (context) => _AbonoSheet(account: account),
  );
  return ok ?? false;
}

class _AbonoSheet extends ConsumerStatefulWidget {
  const _AbonoSheet({required this.account});

  final CustomerAccount account;

  @override
  ConsumerState<_AbonoSheet> createState() => _AbonoSheetState();
}

class _AbonoSheetState extends ConsumerState<_AbonoSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  int? _cents;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _set(int cents) {
    setState(() {
      _cents = cents;
      _error = null;
    });
    _amount.text = (cents / 100).toStringAsFixed(2);
  }

  void _save() {
    final err = ref
        .read(fiadosProvider.notifier)
        .addAbono(widget.account.customer.id, _cents ?? 0, note: _note.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final debt = widget.account.balanceCents;
    final quick = [
      debt,
      for (final c in [500, 1000, 2000])
        if (c < debt) c,
    ];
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
            Text(
              'Abono de ${widget.account.customer.name}',
              style: theme.textTheme.titleLarge,
            ),
            Text(
              'Debe ${formatCents(debt)}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: context.brand.warmText,
              ),
            ),
            const SizedBox(height: CaseritoSpacing.md),
            Wrap(
              spacing: CaseritoSpacing.sm,
              runSpacing: CaseritoSpacing.sm,
              children: [
                for (final (i, c) in quick.indexed)
                  NeuPressable(
                    onPressed: () => _set(c),
                    selected: _cents == c,
                    semanticLabel: i == 0
                        ? 'Paga todo: ${formatCents(c)}'
                        : 'Abona ${formatCents(c)}',
                    radius: CaseritoRadii.md,
                    level: 1.5,
                    minSize: const Size(96, 52),
                    padding: const EdgeInsets.symmetric(
                      horizontal: CaseritoSpacing.md,
                    ),
                    child: Text(
                      i == 0 ? 'Todo · ${formatCents(c)}' : formatCents(c),
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: CaseritoSpacing.md),
            DecimalField(
              label: 'Otro monto',
              controller: _amount,
              prefix: 'S/',
              decimals: 2,
              onChanged: (v) => setState(() {
                _cents = v == null ? null : (v * 100).round();
                _error = null;
              }),
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            TextField(
              controller: _note,
              maxLength: 60,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
                hintText: 'Pagó con Yape',
              ),
            ),
            if (_error != null)
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: CaseritoSpacing.md),
            MoneyButton(
              label: _cents == null
                  ? 'Registrar abono'
                  : 'Registrar abono · ${formatCents(_cents!)}',
              icon: Icons.savings_outlined,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Elige (o crea) el cliente al que se le fía. Devuelve su id o nulo.
Future<String?> showCustomerPicker(
  BuildContext context,
  WidgetRef ref,
  int totalCents,
) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    sheetAnimationStyle: CaseritoMotion.sheetStyle,
    builder: (context) => _CustomerPicker(totalCents: totalCents),
  );
}

class _CustomerPicker extends ConsumerStatefulWidget {
  const _CustomerPicker({required this.totalCents});

  final int totalCents;

  @override
  ConsumerState<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends ConsumerState<_CustomerPicker> {
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pick(CustomerAccount a) async {
    final limit = a.customer.creditLimitCents;
    final after = a.balanceCents + widget.totalCents;
    if (limit != null && after > limit) {
      final ok = await showConfirmDialog(
        context,
        title: 'Pasa su límite de fiado',
        message:
            '${a.customer.name} quedaría debiendo ${formatCents(after)} y su '
            'límite es ${formatCents(limit)}.',
        confirmLabel: 'Fiar de todos modos',
        icon: Icons.warning_amber_rounded,
      );
      if (!ok) return;
    }
    if (mounted) Navigator.of(context).pop(a.customer.id);
  }

  Future<void> _create() async {
    final id = await showCustomerSheet(context, ref, initialName: _q.trim());
    if (id != null && mounted) Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accounts = filterAccounts(ref.watch(accountsProvider), _q);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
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
            Text('¿A quién se le fía?', style: theme.textTheme.titleLarge),
            Text(
              'Total ${formatCents(widget.totalCents)}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: context.brand.warmText,
              ),
            ),
            const SizedBox(height: CaseritoSpacing.md),
            TextField(
              controller: _search,
              onChanged: (v) => setState(() => _q = v),
              decoration: const InputDecoration(
                labelText: 'Buscar cliente',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            SecondaryButton(
              label: _q.trim().isEmpty
                  ? 'Nuevo cliente'
                  : 'Nuevo cliente: "${_q.trim()}"',
              icon: Icons.person_add_alt_1_outlined,
              expand: true,
              onPressed: _create,
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            Expanded(
              child: ListView.separated(
                itemCount: accounts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, i) {
                  final a = accounts[i];
                  return ListTile(
                    onTap: () => _pick(a),
                    leading: InitialsAvatar(customer: a.customer, size: 44),
                    title: Text(a.customer.displayName),
                    subtitle: Text(
                      a.owes
                          ? 'Debe ${formatCents(a.balanceCents)}'
                          : 'Sin deuda',
                    ),
                    trailing: a.exceedsLimit
                        ? const StatusChip(
                            status: StockStatus.low,
                            label: 'Pasó su límite',
                          )
                        : const Icon(Icons.chevron_right_rounded),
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
