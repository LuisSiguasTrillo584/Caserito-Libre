import 'dart:math';

/// Letras y números que no se confunden al leerlos o escribirlos a mano:
/// sin 0/O, 1/I/L, 2/Z, 5/S, 8/B ni G/6.
const rescueAlphabet = 'ACDEFHJKMNPRTUVWXY34679';

/// Largo del código, sin el guion.
const rescueLength = 8;

/// Código de rescate nuevo, como "KD7M-R4PX". Se muestra una sola vez para
/// anotarlo en papel; en la base solo se guarda su hash.
String newRescueCode([Random? random]) {
  final r = random ?? Random.secure();
  final chars = List.generate(
    rescueLength,
    (_) => rescueAlphabet[r.nextInt(rescueAlphabet.length)],
  ).join();
  return formatRescueCode(chars);
}

/// "kd7m r4px", "KD7M-R4PX" o "kd7mr4px" → "KD7MR4PX".
String normalizeRescueCode(String raw) =>
    raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

/// "KD7MR4PX" → "KD7M-R4PX" (más fácil de leer y dictar).
String formatRescueCode(String code) {
  final c = normalizeRescueCode(code);
  if (c.length <= 4) return c;
  return '${c.substring(0, 4)}-${c.substring(4)}';
}

/// Tiene la forma de un código de rescate (8 caracteres válidos).
bool isRescueCodeShape(String raw) {
  final c = normalizeRescueCode(raw);
  return c.length == rescueLength &&
      c.split('').every((ch) => rescueAlphabet.contains(ch));
}
