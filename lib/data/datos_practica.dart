import '../features/compras/domain/compra.dart';
import '../features/encargos/domain/encargo.dart';
import '../features/inventario/data/productos_ejemplo.dart';
import '../features/inventario/domain/producto.dart';

/// Datos de la TIENDA DE PRÁCTICA. Viven solo en su propia base, nunca en
/// la tienda real. Las ventas, los lotes y los fiados de ejemplo se arman
/// solos a partir de este inventario (los mismos generadores del modo
/// desarrollo).

/// Productos de ejemplo con algunos casos para aprender: agotados, por
/// reponer y por vencer.
List<ProductType> buildPracticeInventory(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  DateTime inDays(int d) => today.add(Duration(days: d));

  // Qué le pasa a cada presentación en la práctica.
  final stock = <String, double>{
    // Agotados.
    'ej-kola-real-2000': 0,
    'ej-oreo-u': 0,
    'ej-inka-chips-u': 0,
    // Por reponer (menos de lo mínimo).
    'ej-aceite-capri-900': 1,
    'ej-pan-u': 8,
    'ej-huevos-u': 18,
    'ej-agua-san-luis-625': 2,
    'ej-azucar-dulfina-1': 1,
  };
  final expiry = <String, DateTime>{
    // Por vencer.
    'ej-pollo-entero-kg': inDays(1),
    'ej-leche-laive-400': inDays(3),
    'ej-soda-field-u': inDays(5),
  };

  return [
    for (final t in buildExampleInventory())
      t.copyWith(
        presentations: [
          for (final p in t.presentations)
            p.copyWith(
              stock: stock[p.id] ?? p.stock,
              nearestExpiry:
                  expiry[p.id] ??
                  switch (t.expiryKind) {
                    // Lo que trae fecha en el envase vence en unos meses.
                    ExpiryKind.package => inDays(120),
                    ExpiryKind.fresh => inDays(t.shelfLifeDays ?? 5),
                    ExpiryKind.none => null,
                  },
            ),
        ],
      ),
  ];
}

/// Encargos de ejemplo de clientes ficticios (los mismos de los fiados).
List<Encargo> buildPracticeEncargos(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  return [
    Encargo(
      id: 'e-practica-1',
      customerName: 'Rosa',
      customerId: 'c-rosa',
      isFictitious: true,
      createdAt: now.subtract(const Duration(hours: 4)),
      due: today.add(const Duration(hours: 18)),
      note: 'Pasa a recogerlo saliendo del trabajo',
      items: const [
        EncargoItem(
          name: 'Huevos La Calera Bandeja x15',
          quantity: 1,
          unitShort: 'unid.',
          presentationId: 'ej-huevos-calera-15',
          typeId: 'ej-huevos-calera',
        ),
        EncargoItem(
          name: 'Pan francés',
          quantity: 20,
          unitShort: 'unid.',
          presentationId: 'ej-pan-u',
          typeId: 'ej-pan',
        ),
      ],
    ),
    Encargo(
      id: 'e-practica-2',
      customerName: 'Don Julio',
      customerId: 'c-julio',
      isFictitious: true,
      status: EncargoStatus.listo,
      createdAt: now.subtract(const Duration(days: 1)),
      due: today.add(const Duration(days: 1, hours: 9)),
      items: const [
        EncargoItem(
          name: 'Inca Kola 3 L',
          quantity: 2,
          unitShort: 'unid.',
          presentationId: 'ej-inca-kola-3000',
          typeId: 'ej-inca-kola',
        ),
        EncargoItem(
          name: 'Arroz Paisana extra Bolsa 5 kg',
          quantity: 1,
          unitShort: 'unid.',
          presentationId: 'ej-arroz-paisana-5',
          typeId: 'ej-arroz-paisana',
        ),
      ],
    ),
    Encargo(
      id: 'e-practica-3',
      customerName: 'Señora Marta',
      phone: '91234****', // ejemplo: últimos números ocultos
      isFictitious: true,
      createdAt: now.subtract(const Duration(days: 2)),
      due: today.subtract(const Duration(hours: 4)),
      items: const [
        EncargoItem(
          name: 'Leche Gloria evaporada Lata 400 g',
          quantity: 6,
          unitShort: 'unid.',
          presentationId: 'ej-leche-gloria-400',
          typeId: 'ej-leche-gloria',
        ),
      ],
    ),
  ];
}

/// Dos compras de ejemplo: ayer y hoy.
List<Purchase> buildPracticePurchases(DateTime now) => [
  Purchase(
    id: 'compra-practica-1',
    date: now.subtract(const Duration(days: 1, hours: 2)),
    supplier: 'Distribuidora (ejemplo)',
    lines: const [
      PurchaseLine(
        presentationId: 'ej-leche-gloria-400',
        productName: 'Leche Gloria evaporada Lata 400 g',
        purchaseUnit: 'Caja',
        factor: 24,
        purchaseQuantity: 1,
        totalCostCents: 8400,
        saleUnitShort: 'unid.',
      ),
      PurchaseLine(
        presentationId: 'ej-inca-kola-500',
        productName: 'Inca Kola 500 ml',
        purchaseUnit: 'Paquete',
        factor: 12,
        purchaseQuantity: 2,
        totalCostCents: 4560,
        saleUnitShort: 'unid.',
      ),
    ],
  ),
  Purchase(
    id: 'compra-practica-2',
    date: now.subtract(const Duration(hours: 3)),
    supplier: 'Mercado (ejemplo)',
    lines: const [
      PurchaseLine(
        presentationId: 'ej-arroz-granel-kg',
        productName: 'Arroz extra a granel',
        purchaseUnit: 'Saco',
        factor: 50,
        purchaseQuantity: 1,
        totalCostCents: 17500,
        saleUnitShort: 'kg',
      ),
    ],
  ),
];
