import 'package:flutter/material.dart';

import '../theme/caserito_theme.dart';

/// Muestra un diálogo de confirmación. Devuelve `true` solo si el usuario
/// confirma; cerrar o cancelar devuelve `false`.
///
/// Con [destructive] el botón de confirmar va en rojo (anular venta,
/// eliminar producto). El texto del botón dice la acción, no "Aceptar".
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancelar',
  bool destructive = false,
  IconData? icon,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AlertDialog(
        icon: icon == null
            ? null
            : Icon(
                icon,
                size: 32,
                color: destructive ? scheme.error : scheme.primary,
              ),
        title: Text(title),
        content: Text(message),
        actionsPadding: const EdgeInsets.fromLTRB(
          CaseritoSpacing.xl,
          0,
          CaseritoSpacing.xl,
          CaseritoSpacing.xl,
        ),
        actionsOverflowButtonSpacing: CaseritoSpacing.xs,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            autofocus: !destructive,
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
