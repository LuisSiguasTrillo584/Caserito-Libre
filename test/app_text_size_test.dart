import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/app.dart';
import 'package:caserito/features/ajustes/presentation/appearance_controller.dart';

void main() {
  test('compacta, normal y amplia multiplican la letra del sistema', () {
    for (final size in TextSize.values) {
      final s = ScaledTextScaler(TextScaler.noScaling, size.factor);
      expect(s.scale(20), closeTo(20 * size.factor, 0.001));
    }
    // Con la letra grande del celular (1.3), la amplia la sigue agrandando.
    final big = ScaledTextScaler(const TextScaler.linear(1.3), 1.15);
    expect(big.scale(20), closeTo(20 * 1.3 * 1.15, 0.001));
    expect(TextSize.compacta.factor, lessThan(TextSize.normal.factor));
    expect(TextSize.amplia.factor, greaterThan(TextSize.normal.factor));
  });
}
