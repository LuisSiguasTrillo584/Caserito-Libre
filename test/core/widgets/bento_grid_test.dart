import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/widgets/bento_grid.dart';

void main() {
  group('packBento', () {
    test('Inicio en móvil (2 columnas)', () {
      final p = packBento([
        (cols: 2, rows: 2), // vendido hoy
        (cols: 1, rows: 1),
        (cols: 1, rows: 1),
        (cols: 1, rows: 1),
        (cols: 1, rows: 1),
        (cols: 2, rows: 1), // accesos
        (cols: 2, rows: 3),
      ], 2);
      expect(p, const [
        BentoPlacement(0, 0, 2, 2),
        BentoPlacement(0, 2, 1, 1),
        BentoPlacement(1, 2, 1, 1),
        BentoPlacement(0, 3, 1, 1),
        BentoPlacement(1, 3, 1, 1),
        BentoPlacement(0, 4, 2, 1),
        BentoPlacement(0, 5, 2, 3),
      ]);
    });

    test('Panel en escritorio (6 columnas) sin huecos arriba', () {
      final p = packBento([
        (cols: 3, rows: 2),
        (cols: 1, rows: 1),
        (cols: 1, rows: 1),
        (cols: 1, rows: 1),
        (cols: 1, rows: 1),
        (cols: 2, rows: 1),
        (cols: 3, rows: 3),
        (cols: 3, rows: 3),
      ], 6);
      expect(p[0], const BentoPlacement(0, 0, 3, 2));
      expect(p[3], const BentoPlacement(5, 0, 1, 1));
      expect(p[4], const BentoPlacement(3, 1, 1, 1));
      expect(p[5], const BentoPlacement(4, 1, 2, 1));
      expect(p[6], const BentoPlacement(0, 2, 3, 3));
      expect(p[7], const BentoPlacement(3, 2, 3, 3));
    });

    test('una celda más ancha que la grilla se recorta', () {
      final p = packBento([(cols: 5, rows: 1)], 2);
      expect(p.single, const BentoPlacement(0, 0, 2, 1));
    });
  });
}
