/// Normaliza texto para búsquedas: minúsculas y sin tildes
/// ("Azúcar" y "azucar" coinciden). La ñ se conserva.
String normalizeForSearch(String text) {
  const from = 'áàäâéèëêíìïîóòöôúùüû';
  const to = 'aaaaeeeeiiiioooouuuu';
  final lower = text.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final ch in lower.split('')) {
    final i = from.indexOf(ch);
    buffer.write(i >= 0 ? to[i] : ch);
  }
  return buffer.toString();
}

/// Un texto que parece código de barras (solo dígitos, 6 o más).
bool looksLikeBarcode(String text) => RegExp(r'^\d{6,}$').hasMatch(text.trim());
