import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';

/// Texto del consentimiento para anotar datos de una persona (Ley 29733:
/// los datos de menores necesitan el permiso de su madre, padre o tutor).
const consentText =
    'Es mayor de edad, o su mamá, papá o tutor está de acuerdo con que '
    'anote estos datos.';

/// Casilla obligatoria antes de guardar nombre o celular de una persona.
class ConsentCheckbox extends StatelessWidget {
  const ConsentCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.showError = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      checked: value,
      label: consentText,
      excludeSemantics: true,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: BorderRadius.circular(CaseritoRadii.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: value,
                onChanged: (v) => onChanged(v ?? false),
                isError: showError && !value,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    consentText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: showError && !value ? scheme.error : null,
                      fontWeight: showError && !value ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
