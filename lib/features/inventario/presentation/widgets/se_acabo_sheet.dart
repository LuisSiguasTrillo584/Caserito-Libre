import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatting/soles.dart';
import '../../../../core/theme/caserito_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../compras/domain/compra.dart';
import '../../../compras/presentation/compras_controller.dart';
import '../../domain/producto.dart';
import '../../domain/salida.dart';
import '../salidas_controller.dart';

/// Hoja "Se acabó el saco": deja el stock en cero y cierra sus lotes. Si
/// según lo anotado todavía quedaba algo, pregunta qué pasó con eso (sin
/// acusar a nadie). Devuelve el recibo para deshacer, o nulo si se cerró
/// sin confirmar.
Future<CloseReceipt?> showCloseOutSheet(
  BuildContext context,
  ProductType type,
  Presentation presentation,
) => showModalBottomSheet<CloseReceipt>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  sheetAnimationStyle: CaseritoMotion.sheetStyle,
  builder: (_) => _CloseOutSheet(type: type, presentation: presentation),
);

/// "el saco" para lo que se vende por kilo; "el bulto" para lo demás.
String bulkWord(Presentation p) =>
    p.unit.short == 'kg' ? 'el saco' : 'el bulto';

class _CloseOutSheet extends ConsumerStatefulWidget {
  const _CloseOutSheet({required this.type, required this.presentation});

  final ProductType type;
  final Presentation presentation;

  @override
  ConsumerState<_CloseOutSheet> createState() => _CloseOutSheetState();
}

class _CloseOutSheetState extends ConsumerState<_CloseOutSheet> {
  OutReason? _reason;
  String? _error;
  late final double _tolerance = openTolerance(
    ref.read(lotsProvider),
    widget.presentation.id,
  );

  @override
  void initState() {
    super.initState();
    // Si lo que "falta" está dentro del más o menos anotado, lo más
    // probable es que el saco trajo un poco menos.
    final stock = widget.presentation.stock;
    if (stock > 0 && _tolerance > 0 && stock <= _tolerance) {
      _reason = OutReason.peso;
    }
  }

  void _save() {
    final stock = widget.presentation.stock;
    if (stock > 0 && _reason == null) {
      setState(() => _error = 'Elige qué pasó con lo que quedaba.');
      return;
    }
    final r = ref
        .read(stockOutsProvider.notifier)
        .closeOut(presentationId: widget.presentation.id, reason: _reason);
    if (r == null) {
      setState(() => _error = 'No se pudo registrar. Inténtalo otra vez.');
      return;
    }
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop(r);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = widget.presentation;
    final u = p.unit.short;
    final stock = p.stock;
    final word = bulkWord(p);
    final within = stock > 0 && _tolerance > 0 && stock <= _tolerance;

    final String explain;
    if (stock > 0) {
      explain =
          'Según lo anotado, todavía quedaban ${formatQuantity(stock)} $u. '
          '¿Qué pasó con eso?';
    } else if (stock < 0) {
      explain =
          'Vendiste ${formatQuantity(-stock)} $u más de lo anotado: '
          '$word trajo un poco más. Se anotará como "Sobró".';
    } else {
      explain = 'Cuadra justo: el stock queda en cero.';
    }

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
              child: Text(
                '¿Se acabó $word?',
                style: theme.textTheme.titleLarge,
              ),
            ),
            Text(
              '${widget.type.name} ${p.label}',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: CaseritoSpacing.sm),
            Text(explain, style: theme.textTheme.bodyLarge),
            if (within) ...[
              const SizedBox(height: CaseritoSpacing.xs),
              Text(
                'Está dentro del más o menos que anotaste '
                '(± ${formatQuantity(_tolerance)} $u).',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (stock > 0) ...[
              const SizedBox(height: CaseritoSpacing.sm),
              RadioGroup<OutReason>(
                groupValue: _reason,
                onChanged: (r) => setState(() {
                  _reason = r;
                  _error = null;
                }),
                child: Column(
                  children: [
                    for (final r in OutReason.closing)
                      RadioListTile<OutReason>(
                        value: r,
                        contentPadding: EdgeInsets.zero,
                        title: Text(r.label),
                        subtitle: Text(r.detail),
                      ),
                  ],
                ),
              ),
            ],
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
              label: 'Sí, se acabó',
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
