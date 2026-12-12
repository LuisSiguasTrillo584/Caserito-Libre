import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/features/inventario/data/productos_ejemplo.dart';
import 'package:caserito/core/theme/caserito_theme_extensions.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/ventas/domain/producto_venta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  final items = buildExampleInventory();
  final now = DateTime(2026, 12, 3);

  test('trae productos típicos de una bodega peruana, con marcas', () {
    final names = items.map((t) => t.name).join(' | ');
    for (final word in [
      'Azúcar',
      'Arroz',
      'Huevos',
      'Leche Gloria',
      'Aceite Primor',
      'Atún Florida',
      'Inca Kola',
      'Chupetín',
      'Galleta',
      'Chicle',
      "Lay's",
      'Pollo',
      'Plátano de seda',
      'Plátano para freír',
      'Plátano de isla',
      'Agua Cielo',
      'Agua San Mateo',
    ]) {
      expect(names, contains(word));
    }
    expect(items.every(isExampleProduct), isTrue);
  });

  test('ids únicos, precios válidos y sin la marca de ficticio', () {
    final ids = [
      for (final t in items) ...[t.id, for (final p in t.presentations) p.id],
    ];
    expect(ids.toSet().length, ids.length);
    for (final t in items) {
      expect(t.isFictitious, isFalse);
      expect(t.displayName, t.name);
      expect(t.presentations, isNotEmpty);
      for (final p in t.presentations) {
        expect(p.priceCents, greaterThan(0));
        expect(p.barcode, isNull);
      }
    }
  });

  test('se agregan y se quitan juntos, sin tocar los de la dueña', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final inv = c.read(inventoryProvider.notifier);
    const mine = ProductType(
      id: 'mio-1',
      name: 'Queso fresco',
      category: 'Lácteos',
      presentations: [
        Presentation(
          id: 'mio-1-kg',
          label: 'Por kilo',
          unit: SaleUnit.kg,
          priceCents: 2000,
        ),
      ],
    );
    inv.removeExamples();
    inv.upsert(mine);
    expect(inv.hasExamples, isFalse);
    final added = inv.addExamples();
    expect(added, hasLength(items.length));
    expect(inv.addExamples(), isEmpty); // no se duplican
    final removed = inv.removeExamples();
    expect(removed, hasLength(items.length));
    // Los de la dueña siguen (en desarrollo también hay ficticios).
    final left = c.read(inventoryProvider);
    expect(left.any((t) => t.id == 'mio-1'), isTrue);
    expect(left.any(isExampleProduct), isFalse);
    inv.restoreTypes(removed);
    expect(
      c.read(inventoryProvider).where(isExampleProduct),
      hasLength(items.length),
    );
  });

  test('arrancan sin alertas de stock', () {
    for (final t in items) {
      expect(t.statusAt(now), StockStatus.normal, reason: t.name);
    }
  });
}
