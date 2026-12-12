import 'producto.dart';

/// Revisa que un producto esté completo y coherente antes de guardarlo.
/// Devuelve la lista de problemas (vacía si todo está bien), en palabras
/// simples para la dueña.
List<String> validateProduct(
  ProductType type, {
  bool Function(String barcode, String presentationId)? barcodeTaken,
}) {
  final errors = <String>[];
  if (type.name.trim().isEmpty) errors.add('Escribe el nombre del producto.');
  if (type.name.trim().length > 60) {
    errors.add('El nombre es muy largo (máximo 60 letras).');
  }
  if (type.category.trim().isEmpty) errors.add('Elige una categoría.');
  if (type.presentations.isEmpty) {
    errors.add('Agrega al menos una presentación con su precio.');
  }
  if (type.expiryKind == ExpiryKind.fresh) {
    final days = type.shelfLifeDays ?? 0;
    if (days < 1 || days > 365) {
      errors.add('Escribe cuántos días dura el producto (de 1 a 365).');
    }
  }
  if ((type.alertDays ?? 0) < 0 || (type.alertDays ?? 0) > 365) {
    errors.add('El aviso de vencimiento va de 0 a 365 días antes.');
  }

  final labels = <String>{};
  final codes = <String>{};
  for (final (i, p) in type.presentations.indexed) {
    final n = type.presentations.length > 1 ? ' ${i + 1}' : '';
    final label = p.label.trim().toLowerCase();
    if (type.presentations.length > 1 && label.isEmpty) {
      errors.add('Ponle nombre a la presentación$n (por ejemplo "1 L").');
    }
    if (label.isNotEmpty && !labels.add(label)) {
      errors.add('Hay dos presentaciones llamadas "${p.label.trim()}".');
    }
    if (p.priceCents <= 0) errors.add('Falta el precio de la presentación$n.');
    if (p.priceCents > 9999900) {
      errors.add('El precio de la presentación$n parece demasiado alto.');
    }
    if (p.stock < 0 || p.minStock < 0) {
      errors.add('El stock de la presentación$n no puede ser negativo.');
    }
    final code = p.barcode?.trim() ?? '';
    if (code.isNotEmpty) {
      if (!RegExp(r'^\d{6,14}$').hasMatch(code)) {
        errors.add('El código de barras$n debe tener de 6 a 14 números.');
      } else if (!codes.add(code)) {
        errors.add('El código $code está repetido en este producto.');
      } else if (barcodeTaken?.call(code, p.id) ?? false) {
        errors.add('El código $code ya lo usa otro producto.');
      }
    }
  }
  return errors;
}
