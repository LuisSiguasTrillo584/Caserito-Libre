import 'dart:math';

import 'package:caserito/features/acceso/domain/codigo_rescate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el código nuevo tiene 8 caracteres fáciles de leer', () {
    final r = Random(7);
    for (var i = 0; i < 200; i++) {
      final code = newRescueCode(r);
      expect(code, matches(RegExp(r'^[A-Z0-9]{4}-[A-Z0-9]{4}$')));
      expect(isRescueCodeShape(code), isTrue);
      // Nada que se confunda al escribirlo a mano.
      expect(code, isNot(matches(RegExp('[015820OILZSBG]'))));
    }
  });

  test('se acepta como lo escriba la persona', () {
    expect(normalizeRescueCode(' kd7m r4px '), 'KD7MR4PX');
    expect(normalizeRescueCode('KD7M-R4PX'), 'KD7MR4PX');
    expect(formatRescueCode('kd7mr4px'), 'KD7M-R4PX');
    expect(isRescueCodeShape('kd7m-r4px'), isTrue);
    expect(isRescueCodeShape('KD7M-R4P'), isFalse);
    expect(isRescueCodeShape('KD7M-R4P0'), isFalse);
  });
}
