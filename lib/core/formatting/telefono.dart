/// Celulares de los datos de ejemplo: los 4 últimos números van ocultos
/// ("98741****"), así nunca coinciden con el de una persona real.
bool isExamplePhone(String phone) => RegExp(r'^9\d{4}\*{4}$').hasMatch(phone);

/// Celular peruano válido (9 números, empieza con 9), o uno de ejemplo
/// con los últimos números ocultos.
bool isValidPhone(String phone) =>
    RegExp(r'^9\d{8}$').hasMatch(phone) || isExamplePhone(phone);
