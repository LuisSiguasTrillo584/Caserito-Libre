import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/formatting/fechas.dart';
import '../../../core/formatting/soles.dart';
import '../../../core/theme/caserito_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../acceso/presentation/session_controller.dart';
import '../domain/caja.dart';
import 'caja_controller.dart';

/// "7:05 p. m."
String horaCorta(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour < 12 ? 'a. m.' : 'p. m.'}';
}

/// Cómo se dice el resultado del conteo, sin acusar a nadie.
String cashResultText(int differenceCents, int toleranceCents) =>
    switch (cashResultOf(differenceCents, toleranceCents)) {
      CashResult.cuadra =>
        differenceCents == 0
            ? 'Cuadra justo'
            : 'Cuadra (diferencia de ${formatCents(differenceCents.abs())})',
      CashResult.sobra =>
        'Hay ${formatCents(differenceCents)} más de lo esperado',
      CashResult.falta =>
        'Hay ${formatCents(-differenceCents)} menos de lo esperado',
    };

StatusTone _toneOf(BuildContext context, CashResult r) => switch (r) {
  CashResult.cuadra => context.statusColors.normal,
  CashResult.sobra => context.statusColors.low,
  CashResult.falta => context.statusColors.out,
};

/// Caja de hoy: cuánto debería haber, de dónde sale ese monto, la plata
/// que se sacó o se puso, y el conteo para cerrar.
class CajaPage extends ConsumerStatefulWidget {
  const CajaPage({super.key});

  @override
  ConsumerState<CajaPage> createState() => _CajaPageState();
}

class _CajaPageState extends ConsumerState<CajaPage> {
  bool _settingsOpen = false;

  void _undoSnack(String text, VoidCallback undo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          // Con botón, Flutter lo deja fijo hasta cerrarlo y taparía el
          // pie de la pantalla: se va solo a los 6 segundos.
          persist: false,
          duration: const Duration(seconds: 6),
          action: SnackBarAction(label: 'Deshacer', onPressed: undo),
        ),
      );
  }

  Future<void> _open(CashPeriod p) async {
    final r = await showCashAmountSheet(
      context,
      title: '¿Con cuánto empiezas?',
      message: 'El sencillo que hay en la caja antes de vender.',
      label: 'Empiezo con',
      initialCents: p.openingCents,
      allowZero: true,
    );
    if (r == null || !mounted) return;
    final m = ref.read(cashProvider.notifier).open(r.cents);
    if (m != null) {
      _undoSnack(
        'Empiezas con ${formatCents(r.cents)}',
        () => ref.read(cashProvider.notifier).undoMove(m.id),
      );
    }
  }

  Future<void> _move(CashMoveKind kind) async {
    final out = kind == CashMoveKind.saque;
    final r = await showCashAmountSheet(
      context,
      title: kind.label,
      message: out
          ? 'Plata que sale de la caja sin ser compra: la luz, para la casa, '
                'un pago.'
          : 'Plata que entra a la caja sin ser venta: más sencillo, por '
                'ejemplo.',
      label: out ? '¿Cuánto sacaste?' : '¿Cuánto pusiste?',
      withNote: true,
      noteHint: out ? 'Pago de la luz' : 'Sencillo del banco',
    );
    if (r == null || !mounted) return;
    final m = ref.read(cashProvider.notifier).move(kind, r.cents, note: r.note);
    if (m != null) {
      _undoSnack(
        '${kind.label}: ${formatCents(r.cents)}',
        () => ref.read(cashProvider.notifier).undoMove(m.id),
      );
    }
  }

  Future<void> _close() async {
    final c = await showCloseCashSheet(context);
    if (c == null || !mounted) return;
    final tol = ref.read(cashProvider).settings.toleranceCents;
    _undoSnack(
      'Caja cerrada · ${cashResultText(c.differenceCents, tol)}',
      () => ref.read(cashProvider.notifier).undoClose(c.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = ref.watch(cashPeriodProvider);
    final cash = ref.watch(cashProvider);
    final settings = cash.settings;
    final closes = [...cash.closes]
      ..sort((a, b) => b.closedAt.compareTo(a.closedAt));

    final since = p.lastClose != null
        ? 'Desde que cerraste a las ${horaCorta(p.lastClose!.closedAt)}'
        : 'Desde el inicio del día';

    return CaseritoBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            tooltip: 'Volver',
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/inicio'),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text('Caja de hoy'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(CaseritoSpacing.lg),
                children: [
                  // Caja cerrada: la tiendita también cierra.
                  if (p.lastClose case final close?) ...[
                    Tiendita(
                      key: ValueKey(close.closedAt),
                      height: 104,
                      // Se cierra en el momento; al volver, ya está cerrada.
                      motion:
                          ref.read(clockProvider)().difference(close.closedAt) <
                              const Duration(seconds: 5)
                          ? TienditaMotion.closing
                          : TienditaMotion.closed,
                    ),
                    const SizedBox(height: CaseritoSpacing.md),
                  ],
                  // Lo importante primero: cuánto debería haber.
                  NeuSurface(
                    radius: CaseritoRadii.lg,
                    padding: const EdgeInsets.all(CaseritoSpacing.lg),
                    child: Semantics(
                      container: true,
                      label:
                          'Debería haber en la caja ${formatCents(p.expectedCents)}',
                      child: ExcludeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Debería haber en la caja',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: CaseritoSpacing.xs),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                formatCents(p.expectedCents),
                                maxLines: 1,
                                style: CaseritoTypography.serif(44)
                                    .copyWith(color: scheme.onSurface),
                              ),
                            ),
                            Text(
                              since,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.lg),
                  Semantics(
                    header: true,
                    child: Text(
                      'Así se calcula',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.sm),
                  NeuWell(
                    radius: CaseritoRadii.lg,
                    padding: const EdgeInsets.symmetric(
                      horizontal: CaseritoSpacing.md,
                      vertical: CaseritoSpacing.sm,
                    ),
                    child: Column(
                      children: [
                        _Line(
                          label: 'Empezaste con',
                          detail: p.openingSet
                              ? 'Toca para cambiarlo'
                              : p.openingCents > 0
                              ? 'Lo que dejaste al cerrar · toca para cambiar'
                              : 'Toca para anotar el sencillo',
                          amount: formatCents(p.openingCents),
                          onTap: () => _open(p),
                        ),
                        _Line(
                          label: 'Ventas al contado',
                          detail: p.cashSalesCount == 1
                              ? '1 venta'
                              : '${p.cashSalesCount} ventas',
                          amount: '+ ${formatCents(p.cashSalesCents)}',
                        ),
                        if (p.abonosCents > 0)
                          _Line(
                            label: 'Cobros de fiados',
                            amount: '+ ${formatCents(p.abonosCents)}',
                          ),
                        if (settings.includePurchases && p.purchasesCents > 0)
                          _Line(
                            label: 'Compras pagadas',
                            amount: '− ${formatCents(p.purchasesCents)}',
                          ),
                        if (p.inCents > 0)
                          _Line(
                            label: 'Pusiste plata',
                            amount: '+ ${formatCents(p.inCents)}',
                          ),
                        if (p.outCents > 0)
                          _Line(
                            label: 'Sacaste plata',
                            amount: '− ${formatCents(p.outCents)}',
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: CaseritoSpacing.md),
                  _TwoButtons(
                    first: SecondaryButton(
                      label: 'Saqué plata',
                      icon: Icons.remove_circle_outline_rounded,
                      expand: true,
                      onPressed: () => _move(CashMoveKind.saque),
                    ),
                    second: SecondaryButton(
                      label: 'Puse plata',
                      icon: Icons.add_circle_outline_rounded,
                      expand: true,
                      onPressed: () => _move(CashMoveKind.puse),
                    ),
                  ),
                  if (p.moves.isNotEmpty) ...[
                    const SizedBox(height: CaseritoSpacing.md),
                    for (final m in p.moves)
                      _MoveRow(
                        move: m,
                        onRemove: () async {
                          final ok = await showConfirmDialog(
                            context,
                            title: '¿Quitar este apunte?',
                            message:
                                '${m.kind.label}: ${formatCents(m.amountCents)}'
                                '${m.note == null ? '' : ' (${m.note})'}',
                            confirmLabel: 'Quitar',
                          );
                          if (!ok || !mounted) return;
                          ref.read(cashProvider.notifier).undoMove(m.id);
                        },
                      ),
                  ],
                  const SizedBox(height: CaseritoSpacing.lg),
                  PrimaryButton(
                    label: 'Contar y cerrar caja',
                    icon: Icons.point_of_sale_rounded,
                    expand: true,
                    onPressed: _close,
                  ),
                  if (closes.isNotEmpty) ...[
                    const SizedBox(height: CaseritoSpacing.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        'Cierres anteriores',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const SizedBox(height: CaseritoSpacing.sm),
                    for (final c in closes.take(7))
                      _CloseRow(
                        close: c,
                        toleranceCents: settings.toleranceCents,
                      ),
                  ],
                  const SizedBox(height: CaseritoSpacing.xl),
                  PreguntaPlegable(
                    title: 'Ajustes de la caja',
                    icon: Icons.tune_rounded,
                    summary:
                        'Diferencia aceptada: '
                        '${formatCents(settings.toleranceCents)}',
                    open: _settingsOpen,
                    onToggle: () =>
                        setState(() => _settingsOpen = !_settingsOpen),
                    child: const _CashSettingsPanel(),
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

/// Fila "concepto ··· monto", centrada en su alto. El monto nunca se
/// parte; el concepto puede ocupar dos líneas con letra grande.
class _Line extends StatelessWidget {
  const _Line({
    required this.label,
    required this.amount,
    this.detail,
    this.onTap,
  });

  final String label;
  final String amount;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: CaseritoSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: theme.textTheme.bodyLarge),
                  if (detail != null)
                    Text(
                      detail!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: CaseritoSpacing.sm),
            Text(
              amount,
              maxLines: 1,
              softWrap: false,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            // Mismo espacio en todas las filas: los montos quedan alineados.
            const SizedBox(width: CaseritoSpacing.xs),
            SizedBox(
              width: 20,
              child: onTap == null
                  ? null
                  : Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
            ),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: '$label ${amount.replaceAll('/', '')}. ${detail ?? ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(CaseritoRadii.sm),
        child: row,
      ),
    );
  }
}

/// Dos botones lado a lado; uno debajo del otro si no caben.
class _TwoButtons extends StatelessWidget {
  const _TwoButtons({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final scale = MediaQuery.textScalerOf(context).scale(1);
      if (c.maxWidth / scale < 360) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            first,
            const SizedBox(height: CaseritoSpacing.sm),
            second,
          ],
        );
      }
      return Row(
        children: [
          Expanded(child: first),
          const SizedBox(width: CaseritoSpacing.sm),
          Expanded(child: second),
        ],
      );
    },
  );
}

class _MoveRow extends StatelessWidget {
  const _MoveRow({required this.move, required this.onRemove});

  final CashMove move;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final out = move.kind == CashMoveKind.saque;
    return Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            out
                ? Icons.remove_circle_outline_rounded
                : Icons.add_circle_outline_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: CaseritoSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${move.kind.label} · ${formatCents(move.amountCents)}',
                  style: theme.textTheme.bodyLarge,
                ),
                Text(
                  [horaCorta(move.date), ?move.note].join(' · '),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Quitar',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class _CloseRow extends StatelessWidget {
  const _CloseRow({required this.close, required this.toleranceCents});

  final CashClose close;
  final int toleranceCents;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = cashResultOf(close.differenceCents, toleranceCents);
    final tone = _toneOf(context, result);
    final d = close.closedAt;
    return Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.sm),
      child: NeuSurface(
        level: 1,
        radius: CaseritoRadii.md,
        padding: const EdgeInsets.all(CaseritoSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${fechaLarga(d)} · ${horaCorta(d)}',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: CaseritoSpacing.xs),
            Text(
              'Debía haber ${formatCents(close.expectedCents)} · '
              'contaste ${formatCents(close.countedCents)}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: CaseritoSpacing.xs),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: CaseritoSpacing.sm,
                vertical: CaseritoSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: tone.background,
                borderRadius: BorderRadius.circular(CaseritoRadii.sm),
              ),
              child: Text(
                cashResultText(close.differenceCents, toleranceCents),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: tone.foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Decisiones del negocio: diferencia aceptada y si las compras salen de
/// la caja.
class _CashSettingsPanel extends ConsumerWidget {
  const _CashSettingsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(cashProvider).settings;
    final ctrl = ref.read(cashProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecimalField(
          label: 'Diferencia que aceptas como "cuadra"',
          prefix: 'S/',
          decimals: 2,
          initialValue: s.toleranceCents / 100,
          step: 0.5,
          helper:
              'Sugerido: ${formatCents(CashSettings.defaultToleranceCents)}. '
              'Por monedas de redondeo o un vuelto de más.',
          onChanged: (v) {
            if (v != null) ctrl.setTolerance((v * 100).round());
          },
        ),
        const SizedBox(height: CaseritoSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: s.includePurchases,
          onChanged: ctrl.setIncludePurchases,
          title: Text(
            'Las compras se pagan con plata de la caja',
            style: theme.textTheme.bodyLarge,
          ),
          subtitle: const Text(
            'Si las pagas con otra plata, apágalo y no se restan.',
          ),
        ),
      ],
    );
  }
}

/// Monto (y nota opcional) escrito en una hoja.
class CashAmount {
  const CashAmount(this.cents, this.note);
  final int cents;
  final String? note;
}

Future<CashAmount?> showCashAmountSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String label,
  int? initialCents,
  bool allowZero = false,
  bool withNote = false,
  String? noteHint,
}) => showModalBottomSheet<CashAmount>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  sheetAnimationStyle: CaseritoMotion.sheetStyle,
  builder: (_) => _AmountSheet(
    title: title,
    message: message,
    label: label,
    initialCents: initialCents,
    allowZero: allowZero,
    withNote: withNote,
    noteHint: noteHint,
  ),
);

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({
    required this.title,
    required this.message,
    required this.label,
    required this.allowZero,
    required this.withNote,
    this.initialCents,
    this.noteHint,
  });

  final String title;
  final String message;
  final String label;
  final int? initialCents;
  final bool allowZero;
  final bool withNote;
  final String? noteHint;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  late double? _value = widget.initialCents == null
      ? null
      : widget.initialCents! / 100;
  final _note = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final v = _value;
    if (v == null || v < 0 || (!widget.allowZero && v == 0)) {
      setState(() => _error = 'Escribe el monto.');
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(
      CashAmount(
        (v * 100).round(),
        _note.text.trim().isEmpty ? null : _note.text.trim(),
      ),
    );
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
            Semantics(
              header: true,
              child: Text(widget.title, style: theme.textTheme.titleLarge),
            ),
            Text(
              widget.message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: CaseritoSpacing.md),
            DecimalField(
              label: widget.label,
              prefix: 'S/',
              decimals: 2,
              initialValue: _value,
              autofocus: true,
              onChanged: (v) => setState(() {
                _value = v;
                _error = null;
              }),
            ),
            if (widget.withNote) ...[
              const SizedBox(height: CaseritoSpacing.sm),
              TextField(
                controller: _note,
                maxLength: 60,
                decoration: InputDecoration(
                  labelText: 'Nota (opcional)',
                  hintText: widget.noteHint,
                ),
              ),
            ],
            if (_error != null)
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: CaseritoSpacing.md),
            PrimaryButton(
              label: 'Guardar',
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

/// Hoja para contar la caja y cerrarla. Devuelve el cierre, o nulo.
Future<CashClose?> showCloseCashSheet(BuildContext context) =>
    showModalBottomSheet<CashClose>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      sheetAnimationStyle: CaseritoMotion.sheetStyle,
      builder: (_) => const _CloseSheet(),
    );

class _CloseSheet extends ConsumerStatefulWidget {
  const _CloseSheet();

  @override
  ConsumerState<_CloseSheet> createState() => _CloseSheetState();
}

class _CloseSheetState extends ConsumerState<_CloseSheet> {
  /// Contar por billetes y monedas (si no, se escribe el total).
  bool _byPieces = false;
  double? _typed;
  final Map<int, int> _pieces = {for (final d in peruDenominations) d: 0};
  late double? _left = ref.read(cashPeriodProvider).openingCents / 100;
  String? _error;

  int? get _countedCents => _byPieces
      ? countTotalCents(_pieces)
      : (_typed == null ? null : (_typed! * 100).round());

  void _save() {
    final counted = _countedCents;
    if (counted == null) {
      setState(() => _error = 'Escribe cuánto hay en la caja.');
      return;
    }
    final left = _left == null ? 0 : (_left! * 100).round();
    if (left > counted) {
      setState(() => _error = 'No puedes dejar más de lo que contaste.');
      return;
    }
    final c = ref
        .read(cashProvider.notifier)
        .close(countedCents: counted, leftCents: left);
    if (c == null) {
      setState(() => _error = 'No se pudo cerrar. Inténtalo otra vez.');
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(c);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = ref.watch(cashPeriodProvider);
    final tol = ref.watch(cashProvider).settings.toleranceCents;
    final counted = _countedCents;
    final diff = counted == null ? null : counted - p.expectedCents;
    final result = diff == null ? null : cashResultOf(diff, tol);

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
              child: Text('Contar la caja', style: theme.textTheme.titleLarge),
            ),
            Text(
              'Debería haber ${formatCents(p.expectedCents)}.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: CaseritoSpacing.md),
            NeuSegmented<bool>(
              selected: _byPieces,
              onChanged: (v) => setState(() {
                _byPieces = v;
                _error = null;
              }),
              segments: const [
                NeuSegment(
                  value: false,
                  label: 'Escribir total',
                  icon: Icons.edit_outlined,
                ),
                NeuSegment(
                  value: true,
                  label: 'Billetes y monedas',
                  icon: Icons.payments_outlined,
                ),
              ],
            ),
            const SizedBox(height: CaseritoSpacing.md),
            if (!_byPieces)
              DecimalField(
                key: const ValueKey('contado'),
                label: '¿Cuánto hay en la caja?',
                prefix: 'S/',
                decimals: 2,
                initialValue: _typed,
                autofocus: true,
                onChanged: (v) => setState(() {
                  _typed = v;
                  _error = null;
                }),
              )
            else ...[
              for (final d in peruDenominations)
                _PieceRow(
                  cents: d,
                  count: _pieces[d]!,
                  onChanged: (n) => setState(() {
                    _pieces[d] = n;
                    _error = null;
                  }),
                ),
              Padding(
                padding: const EdgeInsets.only(top: CaseritoSpacing.sm),
                child: Text(
                  'Total contado: ${formatCents(countTotalCents(_pieces))}',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
            if (result != null && diff != null) ...[
              const SizedBox(height: CaseritoSpacing.md),
              _ResultBanner(result: result, text: cashResultText(diff, tol)),
            ],
            const SizedBox(height: CaseritoSpacing.md),
            DecimalField(
              label: '¿Cuánto dejas en la caja para mañana?',
              prefix: 'S/',
              decimals: 2,
              initialValue: _left,
              helper: 'Será el sencillo con el que empiezas mañana.',
              onChanged: (v) => setState(() {
                _left = v;
                _error = null;
              }),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: CaseritoSpacing.xs),
                child: Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const SizedBox(height: CaseritoSpacing.md),
            PrimaryButton(
              label: 'Cerrar caja',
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

class _ResultBanner extends StatelessWidget {
  const _ResultBanner({required this.result, required this.text});

  final CashResult result;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = _toneOf(context, result);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(CaseritoSpacing.md),
        decoration: BoxDecoration(
          color: tone.background,
          borderRadius: BorderRadius.circular(CaseritoRadii.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: theme.textTheme.titleMedium?.copyWith(
                color: tone.foreground,
              ),
            ),
            if (result == CashResult.falta)
              Text(
                'Puede ser una venta sin anotar, un vuelto de más o algo que '
                'se pagó con plata de la caja.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tone.foreground,
                ),
              ),
            if (result == CashResult.sobra)
              Text(
                'Puede ser una venta sin anotar o un fiado que se pagó al momento.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: tone.foreground,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "S/ 200", "S/ 5" o "50 céntimos" (sin partir "S/" del número).
String denominationName(int cents) =>
    cents >= 100 ? 'S/\u00A0${cents ~/ 100}' : '$cents céntimos';

/// Un billete o moneda con botones − / + para contarlo.
class _PieceRow extends StatelessWidget {
  const _PieceRow({
    required this.cents,
    required this.count,
    required this.onChanged,
  });

  final int cents;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coin = cents < 1000;
    final name = denominationName(cents);
    return Padding(
      padding: const EdgeInsets.only(bottom: CaseritoSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            coin ? Icons.circle_outlined : Icons.payments_outlined,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: CaseritoSpacing.sm),
          Expanded(
            child: Semantics(
              label: coin ? 'Moneda de $name' : 'Billete de $name',
              excludeSemantics: true,
              child: Text(name, style: theme.textTheme.titleMedium),
            ),
          ),
          IconButton(
            tooltip: 'Uno menos de $name',
            onPressed: count == 0 ? null : () => onChanged(count - 1),
            icon: const Icon(Icons.remove_rounded),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40),
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
          ),
          IconButton(
            tooltip: 'Uno más de $name',
            onPressed: () => onChanged(count + 1),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
