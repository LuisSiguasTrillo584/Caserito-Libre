/// Fechas en español sin dependencias externas.
const _dias = [
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];
const _meses = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// "Lunes 30 de noviembre".
String fechaLarga(DateTime d) {
  final dia = _dias[d.weekday - 1];
  return '${dia[0].toUpperCase()}${dia.substring(1)} ${d.day} de '
      '${_meses[d.month - 1]}';
}

/// Saludo según la hora: "Buenos días", "Buenas tardes", "Buenas noches".
String saludo(DateTime d) {
  if (d.hour >= 5 && d.hour < 12) return 'Buenos días';
  if (d.hour >= 12 && d.hour < 19) return 'Buenas tardes';
  return 'Buenas noches';
}
