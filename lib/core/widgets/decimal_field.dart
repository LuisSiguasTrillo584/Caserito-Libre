import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../formatting/soles.dart';
import '../theme/caserito_theme.dart';
import 'neu/neu_surface.dart';

/// Campo numérico con decimales para cantidades a granel y precios.
///
/// - Acepta `,` o `.` como separador (cada teclado Android pone uno distinto).
/// - Limita la cantidad de decimales mientras se escribe.
/// - Botones − / + de 48 dp opcionales para ajustar sin teclado.
class DecimalField extends StatefulWidget {
  const DecimalField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.unit,
    this.prefix,
    this.decimals = 3,
    this.min = 0,
    this.max,
    this.step,
    this.helper,
    this.required = false,
    this.onChanged,
    this.autofocus = false,
    this.textInputAction,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final double? initialValue;

  /// Unidad mostrada al final ("kg", "unid.").
  final String? unit;

  /// Prefijo mostrado al inicio ("S/").
  final String? prefix;
  final int decimals;
  final double min;
  final double? max;

  /// Si se indica, aparecen los botones − / +.
  final double? step;
  final String? helper;
  final bool required;
  final ValueChanged<double?>? onChanged;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<DecimalField> createState() => _DecimalFieldState();
}

class _DecimalFieldState extends State<DecimalField> {
  late final TextEditingController _controller =
      widget.controller ??
      TextEditingController(
        text: widget.initialValue == null
            ? ''
            : formatQuantity(
                widget.initialValue!,
                maxDecimals: widget.decimals,
              ),
      );
  String? _error;

  late final _formatter = TextInputFormatter.withFunction((oldValue, value) {
    final pattern = widget.decimals == 0
        ? RegExp(r'^\d*$')
        : RegExp('^\\d*([.,]\\d{0,${widget.decimals}})?\$');
    return pattern.hasMatch(value.text) ? value : oldValue;
  });

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  String? _validate(double? value, String raw) {
    if (raw.trim().isEmpty) return widget.required ? 'Ingresa un valor' : null;
    if (value == null) return 'Número no válido';
    if (value < widget.min) {
      return 'Debe ser ${formatQuantity(widget.min)} o más';
    }
    if (widget.max != null && value > widget.max!) {
      return 'Máximo ${formatQuantity(widget.max!)}';
    }
    return null;
  }

  void _handleChanged(String raw) {
    final value = parseDecimal(raw);
    setState(() => _error = _validate(value, raw));
    widget.onChanged?.call(_error == null ? value : null);
  }

  void _bump(int direction) {
    final current = parseDecimal(_controller.text) ?? 0;
    var next = current + direction * widget.step!;
    if (next < widget.min) next = widget.min;
    if (widget.max != null && next > widget.max!) next = widget.max!;
    final text = formatQuantity(next, maxDecimals: widget.decimals);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    HapticFeedback.selectionClick();
    _handleChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final valueStyle = CaseritoTypography.money(
      context,
      22,
    ).copyWith(color: scheme.onSurface);

    final field = TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.numberWithOptions(
        decimal: widget.decimals > 0,
      ),
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      inputFormatters: [_formatter],
      onChanged: _handleChanged,
      style: valueStyle,
      decoration: InputDecoration(
        labelText: widget.required ? '${widget.label} *' : widget.label,
        helperText: widget.helper,
        helperMaxLines: 2,
        errorMaxLines: 2,
        errorText: _error,
        prefixText: widget.prefix == null ? null : '${widget.prefix} ',
        prefixStyle: valueStyle.copyWith(color: scheme.onSurfaceVariant),
        suffixText: widget.unit,
        suffixStyle: theme.textTheme.titleMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
    );

    if (widget.step == null) return field;

    Widget stepButton(IconData icon, String tooltip, int direction) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: NeuPressable(
        tooltip: tooltip,
        semanticLabel: tooltip,
        onPressed: () => _bump(direction),
        radius: CaseritoRadii.md,
        minSize: const Size(CaseritoSizes.field, CaseritoSizes.field),
        // Azul, no verde: el verde se reserva para acciones de dinero.
        child: Icon(icon, color: scheme.primary, size: 26),
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        stepButton(Icons.remove_rounded, 'Restar ${widget.step}', -1),
        const SizedBox(width: CaseritoSpacing.xs),
        Expanded(child: field),
        const SizedBox(width: CaseritoSpacing.xs),
        stepButton(Icons.add_rounded, 'Sumar ${widget.step}', 1),
      ],
    );
  }
}
