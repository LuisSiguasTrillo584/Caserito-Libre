import 'package:flutter/foundation.dart';

import '../../../core/formatting/soles.dart';
import '../../../core/theme/caserito_theme_extensions.dart';
import '../../ventas/domain/producto_venta.dart';

/// Ilustración por defecto cuando el producto no tiene foto.
enum ProductArt {
  huevos('Huevos'),
  botella('Botella'),
  saco('Saco o bolsa'),
  pan('Pan'),
  caja('Caja o envase'),
  lata('Lata'),
  paquete('Paquete'),
  frasco('Frasco'),
  generico('Otro');

  const ProductArt(this.label);
  final String label;

  /// Ilustración sugerida según la categoría.
  static ProductArt forCategory(String? category) =>
      switch ((category ?? '').toLowerCase()) {
        'panadería' || 'panaderia' => ProductArt.pan,
        'bebidas' || 'licores' => ProductArt.botella,
        'lácteos' || 'lacteos' => ProductArt.caja,
        'frescos' => ProductArt.huevos,
        'limpieza' || 'higiene' => ProductArt.frasco,
        'abarrotes' => ProductArt.saco,
        _ => ProductArt.generico,
      };
}

/// Cómo vence un producto.
enum ExpiryKind {
  /// Arroz, azúcar, fideos: no se controla el vencimiento.
  none('No vence'),

  /// Lácteos, refrescos, latas: la fecha viene impresa en el envase.
  package('Fecha del envase'),

  /// Verduras, huevos, pan: dura unos días desde que se compra.
  fresh('Fresco');

  const ExpiryKind(this.label);
  final String label;

  static ExpiryKind fromName(String? name) =>
      values.where((k) => k.name == name).firstOrNull ?? none;

  /// Sugerencia según la categoría (la dueña la puede cambiar).
  static ExpiryKind suggestedFor(String? category) =>
      switch ((category ?? '').toLowerCase()) {
        'lácteos' || 'lacteos' || 'bebidas' || 'licores' => package,
        'frescos' || 'panadería' || 'panaderia' => fresh,
        _ => none,
      };
}

/// Cuánto queda, para pintar la tarjeta: crema (hay suficiente), naranja
/// crema (llegó al mínimo, toca reponer) o rojo crema (casi agotado o
/// agotado: la mitad del mínimo o menos).
enum StockLevel { ok, low, critical }

/// Una presentación concreta que se vende: "Aceite vegetal · 1 L".
///
/// Cada presentación tiene su precio, su unidad de venta (unidad o a
/// granel por kg/L), su stock y, opcionalmente, código de barras.
@immutable
class Presentation {
  const Presentation({
    required this.id,
    required this.label,
    required this.unit,
    required this.priceCents,
    this.stock = 0,
    this.minStock = 0,
    this.barcode,
    this.nearestExpiry,
  });

  final String id;

  /// Lo que la distingue: "1 L", "600 ml", "Bolsa 5 kg", "A granel".
  final String label;
  final SaleUnit unit;

  /// Precio por unidad de venta, en céntimos (por kg si es a granel).
  final int priceCents;
  final double stock;

  /// Por debajo de este stock, el producto aparece como "Stock bajo".
  final double minStock;
  final String? barcode;

  /// Vencimiento del lote más próximo (la salida será FEFO en la Fase C).
  final DateTime? nearestExpiry;

  /// Días para considerar "por vencer".
  static const expiringDays = 7;

  StockLevel get stockLevel {
    if (stock <= 0) return StockLevel.critical;
    if (minStock <= 0) return StockLevel.ok;
    if (stock <= minStock / 2) return StockLevel.critical;
    if (stock < minStock) return StockLevel.low;
    return StockLevel.ok;
  }

  /// "Quedan 50 kg", "Quedan 6 unid.", "Agotado".
  String get stockText => stockTextWith();

  /// Con [tolerance] (el "más o menos" de los sacos abiertos) el stock es
  /// aproximado: "Quedan ≈ 48 kg (± 1 kg)".
  String stockTextWith({double tolerance = 0}) {
    if (stock <= 0) return 'Agotado';
    if (tolerance <= 0) return 'Quedan ${formatQuantity(stock)} ${unit.short}';
    return 'Quedan ≈ ${formatQuantity(stock)} ${unit.short} '
        '(± ${formatQuantity(tolerance)} ${unit.short})';
  }

  /// Estado según el stock y el vencimiento. [alertDays]: cuántos días antes
  /// avisar que vence (lo elige la dueña en cada producto).
  StockStatus statusAt(DateTime now, {int alertDays = expiringDays}) {
    if (stock <= 0) return StockStatus.out;
    final exp = nearestExpiry;
    if (exp != null && exp.difference(now).inDays <= alertDays) {
      return StockStatus.expiring;
    }
    if (minStock > 0 && stock < minStock) return StockStatus.low;
    return StockStatus.normal;
  }

  Presentation copyWith({
    String? label,
    SaleUnit? unit,
    int? priceCents,
    double? stock,
    double? minStock,
    String? barcode,
    bool clearBarcode = false,
    DateTime? nearestExpiry,
    bool clearExpiry = false,
  }) => Presentation(
    id: id,
    label: label ?? this.label,
    unit: unit ?? this.unit,
    priceCents: priceCents ?? this.priceCents,
    stock: stock ?? this.stock,
    minStock: minStock ?? this.minStock,
    barcode: clearBarcode ? null : (barcode ?? this.barcode),
    nearestExpiry: clearExpiry ? null : (nearestExpiry ?? this.nearestExpiry),
  );
}

/// Tipo de producto: agrupa sus presentaciones. "Aceite vegetal" con 600 ml
/// y 1 L; "Huevos" por unidad, por kg y por cartón de 30.
@immutable
class ProductType {
  const ProductType({
    required this.id,
    required this.name,
    required this.category,
    required this.presentations,
    this.art,
    this.imagePath,
    this.isFictitious = false,
    this.expiryKind = ExpiryKind.none,
    this.shelfLifeDays,
    this.alertDays,
  });

  final String id;
  final String name;
  final String category;
  final List<Presentation> presentations;

  /// Cómo vence (no vence, fecha del envase o fresco).
  final ExpiryKind expiryKind;

  /// Fresco: cuántos días dura desde que se compra (lo decide la dueña).
  final int? shelfLifeDays;

  /// Cuántos días antes de vencer avisar. Nulo: 7 para envasados y 1 para
  /// frescos.
  final int? alertDays;

  int get effectiveAlertDays =>
      alertDays ?? (expiryKind == ExpiryKind.fresh ? 1 : 7);

  /// Vencimiento sugerido para lo comprado en [boughtAt]: solo los frescos
  /// lo calculan (fecha de compra + días que dura).
  DateTime? suggestedExpiry(DateTime boughtAt) =>
      expiryKind == ExpiryKind.fresh && (shelfLifeDays ?? 0) > 0
      ? DateTime(boughtAt.year, boughtAt.month, boughtAt.day + shelfLifeDays!)
      : null;

  /// Estado de una de sus presentaciones, con el aviso de este producto.
  StockStatus statusOf(Presentation p, DateTime now) =>
      p.statusAt(now, alertDays: effectiveAlertDays);

  /// Ilustración elegida (si es nula, se usa la de la categoría).
  final ProductArt? art;

  /// Foto propia guardada en la carpeta privada de la app.
  final String? imagePath;

  /// Dato de demostración (solo modo debug). La interfaz lo indica.
  final bool isFictitious;

  ProductArt get effectiveArt => art ?? ProductArt.forCategory(category);

  /// Nombre para mostrar (marca los datos ficticios).
  String get displayName => isFictitious ? '$name (ficticio)' : name;

  /// El peor estado entre sus presentaciones (lo que más urge atender).
  StockStatus statusAt(DateTime now) {
    const order = [
      StockStatus.out,
      StockStatus.expiring,
      StockStatus.low,
      StockStatus.normal,
    ];
    final statuses = {for (final p in presentations) statusOf(p, now)};
    return order.firstWhere(
      statuses.contains,
      orElse: () => StockStatus.normal,
    );
  }

  /// El nivel más bajo entre sus presentaciones (pinta la tarjeta).
  StockLevel get stockLevel => presentations
      .map((p) => p.stockLevel)
      .fold(StockLevel.ok, (a, b) => a.index >= b.index ? a : b);

  /// Lo que queda, para la tarjeta: "Quedan 50 kg" con una presentación;
  /// "1 L: 6 unid. · 600 ml: agotado" con varias.
  String get stockSummary => stockSummaryWith();

  /// [tolerance]: el "más o menos" de cada presentación (por id), si se
  /// compró en sacos de peso aproximado.
  String stockSummaryWith([Map<String, double> tolerance = const {}]) {
    if (presentations.isEmpty) return 'Sin presentaciones';
    if (presentations.length == 1) {
      final p = presentations.first;
      return p.stockTextWith(tolerance: tolerance[p.id] ?? 0);
    }
    return [
      for (final p in presentations)
        '${p.label.isEmpty ? 'Unidad' : p.label}: '
            '${p.stock <= 0 ? 'agotado' : '${(tolerance[p.id] ?? 0) > 0 ? '≈ ' : ''}${formatQuantity(p.stock)} ${p.unit.short}'}',
    ].join(' · ');
  }

  int get minPriceCents => presentations.isEmpty
      ? 0
      : presentations.map((p) => p.priceCents).reduce((a, b) => a < b ? a : b);
  int get maxPriceCents => presentations.isEmpty
      ? 0
      : presentations.map((p) => p.priceCents).reduce((a, b) => a > b ? a : b);

  ProductType copyWith({
    String? name,
    String? category,
    List<Presentation>? presentations,
    ProductArt? art,
    String? imagePath,
    bool clearImage = false,
    ExpiryKind? expiryKind,
    int? shelfLifeDays,
    int? alertDays,
  }) => ProductType(
    id: id,
    name: name ?? this.name,
    category: category ?? this.category,
    presentations: presentations ?? this.presentations,
    art: art ?? this.art,
    imagePath: clearImage ? null : (imagePath ?? this.imagePath),
    isFictitious: isFictitious,
    expiryKind: expiryKind ?? this.expiryKind,
    shelfLifeDays: shelfLifeDays ?? this.shelfLifeDays,
    alertDays: alertDays ?? this.alertDays,
  );

  /// Nombre de una presentación en la venta: "Aceite vegetal 1 L".
  String saleNameFor(Presentation p) {
    final base = p.label.toLowerCase() == 'a granel'
        ? '$name a granel'
        : (p.label.isEmpty ? name : '$name ${p.label}');
    return isFictitious ? '$base (ficticio)' : base;
  }

  /// Convierte cada presentación en un producto vendible.
  List<SaleProduct> toSaleProducts(DateTime now) => [
    for (final p in presentations)
      SaleProduct(
        id: p.id,
        name: saleNameFor(p),
        unit: p.unit,
        priceCents: p.priceCents,
        stock: p.stock,
        barcode: p.barcode,
        category: category,
        status: statusOf(p, now),
        typeId: id,
      ),
  ];
}
