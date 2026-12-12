import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:flutter_test/flutter_test.dart';

Presentation _p(double stock, double min, {String label = 'A granel'}) =>
    Presentation(
      id: label,
      label: label,
      unit: label == 'A granel' ? SaleUnit.kg : SaleUnit.unidad,
      priceCents: 450,
      stock: stock,
      minStock: min,
    );

void main() {
  group('Nivel de stock (color de la tarjeta)', () {
    test('crema mientras está sobre el mínimo', () {
      expect(_p(50, 20).stockLevel, StockLevel.ok);
      expect(_p(20, 20).stockLevel, StockLevel.ok);
    });
    test('naranja crema bajo el mínimo', () {
      expect(_p(19, 20).stockLevel, StockLevel.low);
      expect(_p(11, 20).stockLevel, StockLevel.low);
    });
    test('rojo crema con la mitad del mínimo o menos, o agotado', () {
      expect(_p(10, 20).stockLevel, StockLevel.critical);
      expect(_p(0, 20).stockLevel, StockLevel.critical);
      expect(_p(0, 0).stockLevel, StockLevel.critical);
    });
    test('sin mínimo definido solo cambia al agotarse', () {
      expect(_p(1, 0).stockLevel, StockLevel.ok);
    });
    test('el producto toma el nivel más bajo de sus presentaciones', () {
      final t = ProductType(
        id: 't',
        name: 'Aceite',
        category: 'Abarrotes',
        presentations: [
          _p(50, 20, label: '1 L'),
          _p(3, 10, label: '600 ml'),
        ],
      );
      expect(t.stockLevel, StockLevel.critical);
    });
  });

  group('Texto del stock', () {
    test('una presentación', () {
      final t = ProductType(
        id: 't',
        name: 'Arroz',
        category: 'Abarrotes',
        presentations: [_p(50, 20)],
      );
      expect(t.stockSummary, 'Quedan 50 kg');
    });
    test('agotado', () => expect(_p(0, 5).stockText, 'Agotado'));
    test('varias presentaciones', () {
      final t = ProductType(
        id: 't',
        name: 'Aceite',
        category: 'Abarrotes',
        presentations: [
          _p(6, 2, label: '1 L'),
          _p(0, 2, label: '600 ml'),
        ],
      );
      expect(t.stockSummary, '1 L: 6 unid. · 600 ml: agotado');
    });
  });
}
