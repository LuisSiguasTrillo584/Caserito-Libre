import 'package:caserito/core/formatting/telefono.dart';
import 'package:caserito/data/datos_practica.dart';
import 'package:caserito/features/fiados/data/demo_fiados.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('celulares válidos y de ejemplo', () {
    expect(isValidPhone('900000000'), isTrue);
    expect(isValidPhone('98741****'), isTrue);
    expect(isExamplePhone('98741****'), isTrue);
    expect(isExamplePhone('900000001'), isFalse);
    expect(isValidPhone('8874****'), isFalse);
    expect(isValidPhone('9874*****'), isFalse);
  });

  test('los datos de ejemplo nunca traen un celular completo', () {
    final now = DateTime(2026, 12, 11, 10);
    final phones = [
      for (final c in buildDemoFiados(now).customers) ?c.phone,
      for (final e in buildPracticeEncargos(now)) ?e.phone,
    ];
    expect(phones, isNotEmpty);
    expect(phones.every(isExamplePhone), isTrue);
  });
}
