import 'package:caserito/core/theme/caserito_theme_extensions.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/domain/validacion_producto.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 3, 10);

Presentation _p({DateTime? expiry}) => Presentation(
  id: 'p',
  label: 'Unidad',
  unit: SaleUnit.unidad,
  priceCents: 150,
  stock: 10,
  nearestExpiry: expiry,
);

ProductType _t({
  ExpiryKind kind = ExpiryKind.none,
  int? shelf,
  int? alert,
  DateTime? expiry,
}) => ProductType(
  id: 't',
  name: 'Lechuga',
  category: 'Frescos',
  presentations: [_p(expiry: expiry)],
  expiryKind: kind,
  shelfLifeDays: shelf,
  alertDays: alert,
);

void main() {
  group('Cómo vence según la categoría (sugerencia)', () {
    test('lácteos y bebidas: fecha del envase', () {
      expect(ExpiryKind.suggestedFor('Lácteos'), ExpiryKind.package);
      expect(ExpiryKind.suggestedFor('Bebidas'), ExpiryKind.package);
    });
    test('frescos y panadería: frescos', () {
      expect(ExpiryKind.suggestedFor('Frescos'), ExpiryKind.fresh);
      expect(ExpiryKind.suggestedFor('Panadería'), ExpiryKind.fresh);
    });
    test('abarrotes y otras: no vence', () {
      expect(ExpiryKind.suggestedFor('Abarrotes'), ExpiryKind.none);
      expect(ExpiryKind.suggestedFor(null), ExpiryKind.none);
    });
  });

  group('Frescos: la fecha se calcula desde la compra', () {
    test('dura 4 días: vence 4 días después de comprarlo', () {
      final t = _t(kind: ExpiryKind.fresh, shelf: 4);
      expect(t.suggestedExpiry(_now), DateTime(2026, 12, 7));
    });
    test('envasados y los que no vencen no calculan fecha', () {
      expect(_t(kind: ExpiryKind.package).suggestedExpiry(_now), isNull);
      expect(_t(shelf: 4).suggestedExpiry(_now), isNull);
    });
  });

  group('Aviso de "por vencer" elegido por la dueña', () {
    test('sin elegir: 7 días para envasados y 1 para frescos', () {
      expect(_t(kind: ExpiryKind.package).effectiveAlertDays, 7);
      expect(_t(kind: ExpiryKind.fresh, shelf: 4).effectiveAlertDays, 1);
    });
    test('con 3 días de aviso, algo que vence en 5 días aún no avisa', () {
      final t = _t(
        kind: ExpiryKind.package,
        alert: 3,
        expiry: _now.add(const Duration(days: 5)),
      );
      expect(t.statusAt(_now), StockStatus.normal);
    });
    test('con 3 días de aviso, algo que vence en 2 días sí avisa', () {
      final t = _t(
        kind: ExpiryKind.package,
        alert: 3,
        expiry: _now.add(const Duration(days: 2)),
      );
      expect(t.statusAt(_now), StockStatus.expiring);
      expect(t.toSaleProducts(_now).single.status, StockStatus.expiring);
    });
  });

  group('Validación', () {
    test('un fresco necesita saber cuántos días dura', () {
      expect(
        validateProduct(_t(kind: ExpiryKind.fresh)),
        contains('Escribe cuántos días dura el producto (de 1 a 365).'),
      );
      expect(validateProduct(_t(kind: ExpiryKind.fresh, shelf: 4)), isEmpty);
    });
    test('el aviso no puede pasar de 365 días', () {
      expect(
        validateProduct(_t(kind: ExpiryKind.package, alert: 400)),
        isNotEmpty,
      );
    });
  });
}
