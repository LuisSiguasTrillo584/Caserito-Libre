import '../../ventas/domain/producto_venta.dart';
import '../domain/producto.dart';

/// Los productos de ejemplo tienen ids que empiezan así: se pueden quitar
/// todos juntos sin tocar los que creó la dueña.
const exampleIdPrefix = 'ej-';

bool isExampleProduct(ProductType t) => t.id.startsWith(exampleIdPrefix);

Presentation _p(
  String id,
  String label,
  int priceCents,
  double stock, {
  SaleUnit unit = SaleUnit.unidad,
  double min = 0,
}) => Presentation(
  id: '$exampleIdPrefix$id',
  label: label,
  unit: unit,
  priceCents: priceCents,
  stock: stock,
  minStock: min,
);

ProductType _t(
  String id,
  String name,
  String category,
  ProductArt art,
  List<Presentation> presentations, {
  ExpiryKind expiry = ExpiryKind.none,
  int? shelfLifeDays,
  int? alertDays,
}) => ProductType(
  id: '$exampleIdPrefix$id',
  name: name,
  category: category,
  art: art,
  expiryKind: expiry,
  shelfLifeDays: shelfLifeDays,
  alertDays: alertDays,
  presentations: presentations,
);

/// Productos de EJEMPLO de una bodega peruana, con marcas que se venden
/// en el Perú, para que la tienda no empiece en blanco y se vea cómo se
/// arma el inventario.
///
/// Los precios son referenciales (aproximados, no de una tienda real) y
/// el stock es inventado: la dueña los edita o los quita todos juntos
/// desde Más. Sin código de barras: cada tienda escanea los suyos.
List<ProductType> buildExampleInventory() {
  const fresco = ExpiryKind.fresh;
  const envase = ExpiryKind.package;
  return [
    // Abarrotes
    _t('azucar-granel', 'Azúcar rubia', 'Abarrotes', ProductArt.saco, [
      _p('azucar-granel-kg', 'A granel', 420, 25, unit: SaleUnit.kg, min: 5),
    ]),
    _t(
      'azucar-cartavio',
      'Azúcar rubia Cartavio',
      'Abarrotes',
      ProductArt.saco,
      [_p('azucar-cartavio-1', 'Bolsa 1 kg', 480, 10, min: 3)],
    ),
    _t(
      'azucar-dulfina',
      'Azúcar blanca Dulfina',
      'Abarrotes',
      ProductArt.saco,
      [_p('azucar-dulfina-1', 'Bolsa 1 kg', 550, 6, min: 2)],
    ),
    _t('arroz-granel', 'Arroz extra', 'Abarrotes', ProductArt.saco, [
      _p('arroz-granel-kg', 'A granel', 450, 30, unit: SaleUnit.kg, min: 5),
    ]),
    _t('arroz-costeno', 'Arroz Costeño extra', 'Abarrotes', ProductArt.saco, [
      _p('arroz-costeno-750', 'Bolsa 750 g', 420, 8, min: 2),
    ]),
    _t('arroz-paisana', 'Arroz Paisana extra', 'Abarrotes', ProductArt.saco, [
      _p('arroz-paisana-5', 'Bolsa 5 kg', 2190, 4, min: 1),
    ]),
    _t('aceite-primor', 'Aceite Primor', 'Abarrotes', ProductArt.botella, [
      _p('aceite-primor-900', 'Botella 900 ml', 990, 8, min: 2),
    ], expiry: envase),
    _t('aceite-cocinero', 'Aceite Cocinero', 'Abarrotes', ProductArt.botella, [
      _p('aceite-cocinero-1', 'Botella 1 L', 950, 6, min: 2),
    ], expiry: envase),
    _t('aceite-capri', 'Aceite Capri', 'Abarrotes', ProductArt.botella, [
      _p('aceite-capri-900', 'Botella 900 ml', 920, 6, min: 2),
    ], expiry: envase),
    _t('atun-florida', 'Atún Florida filete', 'Abarrotes', ProductArt.lata, [
      _p('atun-florida-140', 'Lata 140 g', 650, 12, min: 3),
    ], expiry: envase),
    _t('atun-a1', 'Atún A-1 en trozos', 'Abarrotes', ProductArt.lata, [
      _p('atun-a1-170', 'Lata 170 g', 520, 12, min: 3),
    ], expiry: envase),
    _t('atun-campomar', 'Atún Campomar filete', 'Abarrotes', ProductArt.lata, [
      _p('atun-campomar-140', 'Lata 140 g', 580, 10, min: 3),
    ], expiry: envase),

    // Lácteos
    _t('leche-gloria', 'Leche Gloria evaporada', 'Lácteos', ProductArt.lata, [
      _p('leche-gloria-400', 'Lata 400 g', 420, 24, min: 6),
    ], expiry: envase),
    _t('leche-laive', 'Leche Laive evaporada', 'Lácteos', ProductArt.lata, [
      _p('leche-laive-400', 'Lata 400 g', 390, 12, min: 4),
    ], expiry: envase),
    _t('leche-ideal', 'Leche Ideal Amanecer', 'Lácteos', ProductArt.lata, [
      _p('leche-ideal-395', 'Lata 395 g', 380, 12, min: 4),
    ], expiry: envase),

    // Frescos
    _t(
      'huevos',
      'Huevos rosados',
      'Frescos',
      ProductArt.huevos,
      [
        _p('huevos-u', 'Unidad', 60, 90, min: 30),
        _p('huevos-kg', 'Por kilo', 850, 10, unit: SaleUnit.kg, min: 2),
      ],
      expiry: fresco,
      shelfLifeDays: 21,
      alertDays: 5,
    ),
    _t(
      'huevos-calera',
      'Huevos La Calera',
      'Frescos',
      ProductArt.huevos,
      [_p('huevos-calera-15', 'Bandeja x15', 950, 6, min: 2)],
      expiry: fresco,
      shelfLifeDays: 21,
      alertDays: 5,
    ),
    _t(
      'pollo-entero',
      'Pollo entero San Fernando',
      'Frescos',
      ProductArt.generico,
      [_p('pollo-entero-kg', 'Por kilo', 1050, 12, unit: SaleUnit.kg, min: 3)],
      expiry: fresco,
      shelfLifeDays: 2,
      alertDays: 1,
    ),
    _t(
      'pollo-pechuga',
      'Pechuga de pollo Redondos',
      'Frescos',
      ProductArt.generico,
      [_p('pollo-pechuga-kg', 'Por kilo', 1450, 6, unit: SaleUnit.kg, min: 2)],
      expiry: fresco,
      shelfLifeDays: 2,
      alertDays: 1,
    ),
    _t(
      'platano-seda',
      'Plátano de seda',
      'Frescos',
      ProductArt.generico,
      [
        _p('platano-seda-u', 'Unidad', 50, 40, min: 10),
        _p('platano-seda-kg', 'Por kilo', 400, 8, unit: SaleUnit.kg, min: 2),
      ],
      expiry: fresco,
      shelfLifeDays: 5,
      alertDays: 2,
    ),
    _t(
      'platano-freir',
      'Plátano para freír (bellaco)',
      'Frescos',
      ProductArt.generico,
      [_p('platano-freir-kg', 'Por kilo', 350, 10, unit: SaleUnit.kg, min: 3)],
      expiry: fresco,
      shelfLifeDays: 7,
      alertDays: 2,
    ),
    _t(
      'platano-isla',
      'Plátano de isla',
      'Frescos',
      ProductArt.generico,
      [_p('platano-isla-u', 'Unidad', 70, 30, min: 10)],
      expiry: fresco,
      shelfLifeDays: 5,
      alertDays: 2,
    ),
    _t(
      'pan',
      'Pan francés',
      'Panadería',
      ProductArt.pan,
      [_p('pan-u', 'Unidad', 30, 50, min: 20)],
      expiry: fresco,
      shelfLifeDays: 1,
      alertDays: 0,
    ),

    // Bebidas
    _t('inca-kola', 'Inca Kola', 'Bebidas', ProductArt.botella, [
      _p('inca-kola-500', '500 ml', 250, 24, min: 6),
      _p('inca-kola-1500', '1.5 L', 650, 8, min: 2),
      _p('inca-kola-3000', '3 L', 1150, 4, min: 1),
    ], expiry: envase),
    _t('coca-cola', 'Coca-Cola', 'Bebidas', ProductArt.botella, [
      _p('coca-cola-500', '500 ml', 250, 24, min: 6),
      _p('coca-cola-1500', '1.5 L', 650, 8, min: 2),
    ], expiry: envase),
    _t('kola-real', 'Kola Real', 'Bebidas', ProductArt.botella, [
      _p('kola-real-2000', '2 L', 450, 6, min: 2),
    ], expiry: envase),
    _t('guarana', 'Guaraná Backus', 'Bebidas', ProductArt.botella, [
      _p('guarana-500', '500 ml', 200, 12, min: 4),
    ], expiry: envase),
    _t('agua-cielo', 'Agua Cielo', 'Bebidas', ProductArt.botella, [
      _p('agua-cielo-625', '625 ml', 100, 24, min: 6),
      _p('agua-cielo-2500', '2.5 L', 300, 6, min: 2),
    ], expiry: envase),
    _t('agua-san-mateo', 'Agua San Mateo', 'Bebidas', ProductArt.botella, [
      _p('agua-san-mateo-600', '600 ml', 180, 12, min: 4),
      _p('agua-san-mateo-2500', '2.5 L', 400, 4, min: 1),
    ], expiry: envase),
    _t('agua-san-luis', 'Agua San Luis', 'Bebidas', ProductArt.botella, [
      _p('agua-san-luis-625', '625 ml', 150, 12, min: 4),
    ], expiry: envase),

    // Golosinas
    _t('globo-pop', 'Chupetín Globo Pop', 'Golosinas', ProductArt.paquete, [
      _p('globo-pop-u', 'Unidad', 30, 50, min: 10),
    ]),
    _t('chupa-chups', 'Chupetín Chupa Chups', 'Golosinas', ProductArt.paquete, [
      _p('chupa-chups-u', 'Unidad', 50, 30, min: 10),
    ]),
    _t('soda-field', 'Galleta Soda Field', 'Golosinas', ProductArt.paquete, [
      _p('soda-field-u', 'Paquete', 70, 30, min: 6),
    ], expiry: envase),
    _t('casino', 'Galleta Casino', 'Golosinas', ProductArt.paquete, [
      _p('casino-u', 'Paquete', 80, 24, min: 6),
    ], expiry: envase),
    _t('oreo', 'Galleta Oreo', 'Golosinas', ProductArt.paquete, [
      _p('oreo-u', 'Paquete 36 g', 100, 24, min: 6),
    ], expiry: envase),
    _t('morochas', 'Galleta Morochas', 'Golosinas', ProductArt.paquete, [
      _p('morochas-u', 'Paquete', 100, 18, min: 6),
    ], expiry: envase),
    _t('trident', 'Chicle Trident', 'Golosinas', ProductArt.paquete, [
      _p('trident-u', 'Paquete', 100, 20, min: 5),
    ]),
    _t('bubbaloo', 'Chicle Bubbaloo', 'Golosinas', ProductArt.paquete, [
      _p('bubbaloo-u', 'Unidad', 20, 60, min: 15),
    ]),
    _t('sublime', 'Chocolate Sublime', 'Golosinas', ProductArt.paquete, [
      _p('sublime-u', 'Unidad', 180, 20, min: 5),
    ], expiry: envase),

    // Piqueos
    _t('lays', "Papas Lay's clásicas", 'Piqueos', ProductArt.paquete, [
      _p('lays-42', 'Bolsa 42 g', 200, 12, min: 4),
    ], expiry: envase),
    _t('doritos', 'Doritos queso', 'Piqueos', ProductArt.paquete, [
      _p('doritos-42', 'Bolsa 42 g', 200, 12, min: 4),
    ], expiry: envase),
    _t('cuates', 'Cuates picante', 'Piqueos', ProductArt.paquete, [
      _p('cuates-u', 'Bolsa', 100, 15, min: 5),
    ], expiry: envase),
    _t('piqueo-snax', 'Piqueo Snax', 'Piqueos', ProductArt.paquete, [
      _p('piqueo-snax-u', 'Bolsa', 200, 10, min: 3),
    ], expiry: envase),
    _t('inka-chips', 'Inka Chips', 'Piqueos', ProductArt.paquete, [
      _p('inka-chips-u', 'Bolsa', 300, 8, min: 3),
    ], expiry: envase),
    _t('habas-karinto', 'Habas Karinto', 'Piqueos', ProductArt.paquete, [
      _p('habas-karinto-u', 'Bolsa', 150, 10, min: 3),
    ], expiry: envase),
  ];
}
