/// Formato de montos en soles: `S/ 1,234.50`.
///
/// Perú usa punto decimal y coma de miles en el comercio diario.
/// Sin dependencias externas para que sea rápido y predecible.
String formatSoles(num amount, {bool withSymbol = true}) {
  final negative = amount < 0;
  final cents = (amount.abs() * 100).round();
  final whole = (cents ~/ 100).toString();
  final decimals = (cents % 100).toString().padLeft(2, '0');

  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  final number = '$buffer.$decimals';
  final sign = negative ? '-' : '';
  return withSymbol ? '${sign}S/ $number' : '$sign$number';
}

/// Formato de cantidades: sin ceros sobrantes (`2.5`, `10`, `0.125`).
String formatQuantity(num value, {int maxDecimals = 3}) {
  final fixed = value.toStringAsFixed(maxDecimals);
  if (!fixed.contains('.')) return fixed;
  return fixed.replaceFirst(RegExp(r'\.?0+$'), '');
}

/// Interpreta un número escrito por el usuario. Acepta `,` o `.` como
/// separador decimal (`2,5` y `2.5` valen lo mismo). Devuelve `null` si
/// no es un número válido.
double? parseDecimal(String raw) {
  final text = raw.trim().replaceAll(' ', '');
  if (text.isEmpty) return null;
  final normalized = text.replaceAll(',', '.');
  if ('.'.allMatches(normalized).length > 1) return null;
  return double.tryParse(normalized);
}

/// Formatea un monto en céntimos: 450 → "S/ 4.50".
String formatCents(int cents, {bool withSymbol = true}) =>
    formatSoles(cents / 100, withSymbol: withSymbol);

/// Convierte soles escritos por el usuario a céntimos (redondeado).
int? parseSolesToCents(String raw) {
  final v = parseDecimal(raw);
  return v == null ? null : (v * 100).round();
}
