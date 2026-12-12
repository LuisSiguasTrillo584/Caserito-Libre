import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/theme/caserito_theme_extensions.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/domain/validacion_producto.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:caserito/features/ventas/presentation/venta_controller.dart';

final _now = DateTime(2026, 12, 1, 10);

const _aceite = ProductType(
  id: 't1',
  name: 'Aceite vegetal',
  category: 'Abarrotes',
  presentations: [
    Presentation(
      id: 'p1',
      label: '1 L',
      unit: SaleUnit.unidad,
      priceCents: 1050,
      stock: 10,
      minStock: 4,
      barcode: '7751111111111',
    ),
    Presentation(
      id: 'p2',
      label: '600 ml',
      unit: SaleUnit.unidad,
      priceCents: 650,
      stock: 2,
      minStock: 4,
    ),
  ],
);

ProviderContainer _container([List<ProductType>? items]) {
  final c = ProviderContainer(
    overrides: [clockProvider.overrideWithValue(() => _now)],
  );
  if (items != null) {
    final inv = c.read(inventoryProvider.notifier);
    for (final t in [...c.read(inventoryProvider)]) {
      inv.remove(t.id);
    }
    for (final t in items) {
      inv.upsert(t);
    }
  }
  return c;
}

void main() {
  group('Estados de presentación', () {
    test('agotado, por vencer, stock bajo y normal', () {
      const base = Presentation(
        id: 'x',
        label: '',
        unit: SaleUnit.unidad,
        priceCents: 100,
        stock: 10,
        minStock: 5,
      );
      expect(base.statusAt(_now), StockStatus.normal);
      expect(base.copyWith(stock: 0).statusAt(_now), StockStatus.out);
      expect(base.copyWith(stock: 3).statusAt(_now), StockStatus.low);
      final venciendo = Presentation(
        id: 'y',
        label: '',
        unit: SaleUnit.unidad,
        priceCents: 100,
        stock: 10,
        nearestExpiry: _now.add(const Duration(days: 3)),
      );
      expect(venciendo.statusAt(_now), StockStatus.expiring);
    });

    test('el tipo muestra el estado más urgente', () {
      expect(_aceite.statusAt(_now), StockStatus.low);
    });
  });

  group('Validación', () {
    test('producto correcto no tiene errores', () {
      expect(validateProduct(_aceite), isEmpty);
    });

    test('detecta nombre vacío, sin precio y etiquetas faltantes', () {
      final malo = _aceite.copyWith(
        name: ' ',
        presentations: [
          _aceite.presentations[0].copyWith(priceCents: 0),
          _aceite.presentations[1].copyWith(label: ''),
        ],
      );
      final errores = validateProduct(malo);
      expect(errores, contains('Escribe el nombre del producto.'));
      expect(errores, contains('Falta el precio de la presentación 1.'));
      expect(
        errores.any((e) => e.startsWith('Ponle nombre a la presentación 2')),
        isTrue,
      );
    });

    test('código de barras inválido o usado por otro producto', () {
      final malo = _aceite.copyWith(
        presentations: [
          _aceite.presentations[0].copyWith(barcode: '12a'),
          _aceite.presentations[1].copyWith(barcode: '7752222222222'),
        ],
      );
      final errores = validateProduct(
        malo,
        barcodeTaken: (code, _) => code == '7752222222222',
      );
      expect(errores.any((e) => e.contains('6 a 14 números')), isTrue);
      expect(errores.any((e) => e.contains('ya lo usa otro')), isTrue);
    });
  });

  group('Secciones y búsqueda', () {
    test('agrupa por categoría', () {
      final c = _container([
        _aceite,
        const ProductType(
          id: 't2',
          name: 'Gaseosa',
          category: 'Bebidas',
          presentations: [
            Presentation(
              id: 'g',
              label: '500 ml',
              unit: SaleUnit.unidad,
              priceCents: 250,
              stock: 10,
            ),
          ],
        ),
      ]);
      addTearDown(c.dispose);
      final sections = c.read(inventorySectionsProvider);
      expect(sections.map((s) => s.$1), ['Abarrotes', 'Bebidas']);
    });

    test('la búsqueda es general aunque haya una categoría elegida', () {
      final c = _container([
        _aceite,
        const ProductType(
          id: 't2',
          name: 'Gaseosa',
          category: 'Bebidas',
          presentations: [
            Presentation(
              id: 'g',
              label: '500 ml',
              unit: SaleUnit.unidad,
              priceCents: 250,
              stock: 10,
            ),
          ],
        ),
      ]);
      addTearDown(c.dispose);
      final f = c.read(inventoryFilterProvider.notifier);
      f.setCategory('Bebidas');
      expect(c.read(inventorySectionsProvider).single.$1, 'Bebidas');
      f.setQuery('aceite 600');
      expect(c.read(inventorySectionsProvider).single.$1, 'Abarrotes');
      f.setQuery('7751111111111');
      expect(c.read(inventorySectionsProvider).single.$2.single.id, 't1');
    });

    test('filtro "Por reponer"', () {
      final c = _container([_aceite]);
      addTearDown(c.dispose);
      c
          .read(inventoryFilterProvider.notifier)
          .setFilter(InventoryFilter.porReponer);
      expect(c.read(inventorySectionsProvider), isNotEmpty);
      c
          .read(inventoryFilterProvider.notifier)
          .setFilter(InventoryFilter.agotados);
      expect(c.read(inventorySectionsProvider), isEmpty);
    });
  });

  group('Inventario y venta', () {
    test('cada presentación aparece en la venta con su nombre', () {
      final c = _container([_aceite]);
      addTearDown(c.dispose);
      final names = c.read(saleCatalogProvider).map((p) => p.name).toList();
      expect(names, ['Aceite vegetal 1 L', 'Aceite vegetal 600 ml']);
    });

    test('vender descuenta stock y deshacer lo devuelve', () async {
      final c = _container([_aceite]);
      addTearDown(c.dispose);
      final sale = c.read(saleControllerProvider.notifier);
      final litro = c.read(saleCatalogProvider).first;
      sale.add(litro, 3);
      await sale.checkout();
      double stockLitro() => c
          .read(inventoryProvider.notifier)
          .byId('t1')!
          .presentations
          .first
          .stock;
      expect(stockLitro(), 7);
      await sale.undoLast();
      expect(stockLitro(), 10);
    });

    test('código de barras en uso', () {
      final c = _container([_aceite]);
      addTearDown(c.dispose);
      final inv = c.read(inventoryProvider.notifier);
      expect(inv.barcodeInUse('7751111111111'), isTrue);
      expect(
        inv.barcodeInUse('7751111111111', exceptPresentationId: 'p1'),
        isFalse,
      );
    });
  });
}
