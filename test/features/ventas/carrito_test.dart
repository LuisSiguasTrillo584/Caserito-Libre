import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/formatting/texto.dart';
import 'package:caserito/features/ventas/domain/carrito.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:caserito/features/ventas/presentation/venta_controller.dart';

const pan = SaleProduct(
  id: 'pan',
  name: 'Pan',
  unit: SaleUnit.unidad,
  priceCents: 30,
  stock: 100,
);
const azucar = SaleProduct(
  id: 'azucar',
  name: 'Azúcar rubia',
  unit: SaleUnit.kg,
  priceCents: 450,
  stock: 2,
  barcode: '7751234567890',
);

void main() {
  group('Cart', () {
    test('suma en céntimos sin errores de redondeo', () {
      // 0.1 + 0.2 en soles daría 0.30000000000000004; en céntimos no.
      final c = const Cart().add(pan, 1).add(pan, 2);
      expect(c.lineFor(pan)!.quantity, 3);
      expect(c.totalCents, 90);
    });

    test('a granel: 0.25 kg a S/ 4.50 = S/ 1.13 (redondeo al céntimo)', () {
      final c = const Cart().add(azucar, 0.25);
      expect(c.totalCents, 113);
    });

    test('por monto: S/ 1.00 de azúcar a S/ 4.50 el kg ≈ 0.222 kg', () {
      final q = roundQty(100 / 450);
      expect(q, 0.222);
      expect(const Cart().add(azucar, q).totalCents, 100);
    });

    test('unidades no admiten decimales', () {
      final c = const Cart().setQuantity(pan, 2.6);
      expect(c.lineFor(pan)!.quantity, 3);
    });

    test('cantidad cero quita la línea', () {
      final c = const Cart().add(pan).setQuantity(pan, 0);
      expect(c.isEmpty, isTrue);
    });

    test('avisa si supera el stock', () {
      final c = const Cart().add(azucar, 2.5);
      expect(c.lineFor(azucar)!.exceedsStock, isTrue);
    });

    test('mantiene el orden en que se agregaron', () {
      final c = const Cart().add(pan).add(azucar, 1).add(pan);
      expect(c.lines.map((l) => l.product.id), ['pan', 'azucar']);
    });
  });

  group('Cobro', () {
    test('vuelto', () {
      expect(changeCents(totalCents: 1250, receivedCents: 2000), 750);
      expect(changeCents(totalCents: 1250, receivedCents: 1250), 0);
      expect(changeCents(totalCents: 1250, receivedCents: 1000), isNull);
    });

    test('billetes sugeridos cubren el total', () {
      expect(suggestedCashCents(1250), [1250, 2000, 5000, 10000]);
      expect(suggestedCashCents(800), [800, 1000, 2000, 5000]);
      expect(suggestedCashCents(25000), [25000]);
    });
  });

  group('Búsqueda', () {
    test('ignora tildes y mayúsculas', () {
      expect(normalizeForSearch('AZÚCAR Rubia'), 'azucar rubia');
      expect(normalizeForSearch('Año'), 'año');
    });

    test('reconoce códigos de barras', () {
      expect(looksLikeBarcode('7751234567890'), isTrue);
      expect(looksLikeBarcode('arroz'), isFalse);
      expect(looksLikeBarcode('123'), isFalse);
    });

    test('busca por palabras, sin tildes, y por código', () {
      final c = ProviderContainer(
        overrides: [
          saleCatalogProvider.overrideWithValue(const [pan, azucar]),
        ],
      );
      addTearDown(c.dispose);
      c.read(saleQueryProvider.notifier).set('azucar');
      expect(c.read(saleResultsProvider), [azucar]);
      c.read(saleQueryProvider.notifier).set('7751234567890');
      expect(c.read(saleResultsProvider), [azucar]);
      c.read(saleQueryProvider.notifier).set('');
      expect(c.read(saleResultsProvider), [pan, azucar]);
    });

    test('lector de códigos agrega el producto', () {
      final c = ProviderContainer(
        overrides: [
          saleCatalogProvider.overrideWithValue(const [pan, azucar]),
        ],
      );
      addTearDown(c.dispose);
      final added = c
          .read(saleControllerProvider.notifier)
          .addByBarcode('7751234567890');
      expect(added, azucar);
      expect(c.read(saleControllerProvider).lineFor(azucar)!.quantity, 1);
      expect(
        c.read(saleControllerProvider.notifier).addByBarcode('000000'),
        isNull,
      );
    });
  });

  test('registrar venta vacía el carrito y deshacer lo recupera', () async {
    final c = ProviderContainer(
      overrides: [
        saleCatalogProvider.overrideWithValue(const [pan, azucar]),
      ],
    );
    addTearDown(c.dispose);
    final ctrl = c.read(saleControllerProvider.notifier);
    ctrl.add(pan, 3);
    final sale = await ctrl.checkout(receivedCents: 100);
    expect(sale!.totalCents, 90);
    expect(c.read(saleControllerProvider).isEmpty, isTrue);
    await ctrl.undoLast();
    expect(c.read(saleControllerProvider).totalCents, 90);
  });
}
