import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/formatting/soles.dart';

void main() {
  group('formatSoles', () {
    test('formatea con símbolo, miles y 2 decimales', () {
      expect(formatSoles(0), 'S/ 0.00');
      expect(formatSoles(4.5), 'S/ 4.50');
      expect(formatSoles(1234.5), 'S/ 1,234.50');
      expect(formatSoles(1234567.891), 'S/ 1,234,567.89');
      expect(formatSoles(-12.3), '-S/ 12.30');
      expect(formatSoles(9.999), 'S/ 10.00');
    });
    test('sin símbolo', () {
      expect(formatSoles(1500, withSymbol: false), '1,500.00');
    });
  });

  test('formatQuantity quita ceros sobrantes', () {
    expect(formatQuantity(2.5), '2.5');
    expect(formatQuantity(10), '10');
    expect(formatQuantity(0.125), '0.125');
    expect(formatQuantity(0.1 + 0.2), '0.3');
  });

  group('parseDecimal', () {
    test('acepta coma y punto', () {
      expect(parseDecimal('2,5'), 2.5);
      expect(parseDecimal('2.5'), 2.5);
      expect(parseDecimal(' 3 '), 3);
      expect(parseDecimal('.5'), 0.5);
    });
    test('rechaza entradas inválidas', () {
      expect(parseDecimal(''), isNull);
      expect(parseDecimal('1.2.3'), isNull);
      expect(parseDecimal('1,2.3'), isNull);
      expect(parseDecimal('abc'), isNull);
    });
  });
}
