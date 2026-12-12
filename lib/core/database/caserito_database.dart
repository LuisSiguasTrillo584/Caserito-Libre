import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'caserito_database.g.dart';

// Base de datos local de Caserito (SQLite con Drift). Todo queda en el equipo,
// en la carpeta privada de la app; nada se envía a internet.
//
// Los montos se guardan en céntimos (enteros) y las cantidades como REAL
// (hasta 3 decimales, venta a granel).

@DataClassName('ProductTypeRow')
class ProductTypes extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get category => text()();
  TextColumn get art => text().nullable()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get fictitious => boolean().withDefault(const Constant(false))();
  IntColumn get position => integer().withDefault(const Constant(0))();

  /// Cómo vence: none, package o fresh (versión 2 de la base).
  TextColumn get expiryKind => text().nullable()();

  /// Fresco: días que dura desde la compra.
  IntColumn get shelfLifeDays => integer().nullable()();

  /// Días antes del vencimiento para avisar.
  IntColumn get alertDays => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PresentationRow')
class Presentations extends Table {
  TextColumn get id => text()();
  TextColumn get typeId =>
      text().references(ProductTypes, #id, onDelete: KeyAction.cascade)();
  TextColumn get label => text()();
  TextColumn get unit => text()();
  IntColumn get priceCents => integer()();
  RealColumn get stock => real()();
  RealColumn get minStock => real()();
  TextColumn get barcode => text().nullable()();
  DateTimeColumn get nearestExpiry => dateTime().nullable()();
  IntColumn get position => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LotRow')
class Lots extends Table {
  TextColumn get id => text()();
  TextColumn get presentationId => text()();
  RealColumn get quantity => real()();
  RealColumn get remaining => real()();
  IntColumn get unitCostCents => integer()();
  DateTimeColumn get receivedAt => dateTime()();
  DateTimeColumn get expiry => dateTime().nullable()();
  TextColumn get purchaseId => text().nullable()();

  /// Saco o bulto de peso aproximado: cuánto puede traer de más o de menos
  /// (en la unidad de venta). Versión 3 de la base.
  RealColumn get tolerance => real().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Salidas de stock que no son ventas: consumo propio, lo que ya no está
/// para vender, faltantes y diferencias de peso. Versión 3 de la base.
@DataClassName('StockOutRow')
class StockOuts extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get presentationId => text()();
  TextColumn get typeId => text().nullable()();
  TextColumn get productName => text()();
  TextColumn get unitShort => text()();
  RealColumn get quantity => real()();
  IntColumn get costCents => integer()();
  TextColumn get reason => text()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Plata que entra o sale de la caja sin ser venta, y con cuánto se
/// empezó. Versión 4 de la base.
@DataClassName('CashMoveRow')
class CashMoves extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get kind => text()();
  IntColumn get amountCents => integer()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Cierres de caja: lo que debía haber y lo que se contó. Versión 4.
@DataClassName('CashCloseRow')
class CashCloses extends Table {
  TextColumn get id => text()();
  DateTimeColumn get fromDate => dateTime()();
  DateTimeColumn get closedAt => dateTime()();
  IntColumn get openingCents => integer()();
  IntColumn get cashSalesCents => integer()();
  IntColumn get abonosCents => integer()();
  IntColumn get purchasesCents => integer()();
  IntColumn get inCents => integer()();
  IntColumn get outCents => integer()();
  IntColumn get countedCents => integer()();
  IntColumn get leftCents => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PurchaseRow')
class Purchases extends Table {
  TextColumn get id => text()();
  DateTimeColumn get date => dateTime()();
  TextColumn get supplier => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PurchaseLineRow')
class PurchaseLines extends Table {
  TextColumn get purchaseId =>
      text().references(Purchases, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get presentationId => text()();
  TextColumn get productName => text()();
  TextColumn get purchaseUnit => text()();
  RealColumn get factor => real()();
  RealColumn get purchaseQuantity => real()();
  IntColumn get totalCostCents => integer()();
  TextColumn get saleUnitShort => text()();
  DateTimeColumn get expiry => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {purchaseId, position};
}

@DataClassName('SaleRow')
class Sales extends Table {
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get totalCents => integer()();
  IntColumn get receivedCents => integer().nullable()();
  TextColumn get fiadoCustomerId => text().nullable()();
  IntColumn get costCents => integer().withDefault(const Constant(0))();
  IntColumn get uncostedLines => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Línea de venta con una copia del producto tal como se vendió (el
/// historial no cambia si luego se edita o borra el producto).
@DataClassName('SaleLineRow')
class SaleLines extends Table {
  TextColumn get saleId =>
      text().references(Sales, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get productId => text()();
  TextColumn get productName => text()();
  TextColumn get unit => text()();
  IntColumn get priceCents => integer()();
  RealColumn get quantity => real()();
  TextColumn get category => text().nullable()();
  TextColumn get typeId => text().nullable()();

  @override
  Set<Column> get primaryKey => {saleId, position};
}

/// Qué se sacó de cada lote en una venta (para deshacerla).
@DataClassName('SaleLotTakeRow')
class SaleLotTakes extends Table {
  TextColumn get saleId =>
      text().references(Sales, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get presentationId => text()();
  TextColumn get lotId => text()();
  RealColumn get quantity => real()();
  IntColumn get unitCostCents => integer()();

  @override
  Set<Column> get primaryKey => {saleId, position};
}

@DataClassName('CustomerRow')
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get creditLimitCents => integer().nullable()();
  BoolColumn get fictitious => boolean().withDefault(const Constant(false))();

  /// Cuándo se confirmó que es mayor de edad o que su madre, padre o
  /// tutor está de acuerdo (Ley 29733).
  DateTimeColumn get consentAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CreditMovementRow')
class CreditMovements extends Table {
  TextColumn get id => text()();
  TextColumn get customerId =>
      text().references(Customers, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  IntColumn get amountCents => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get detail => text().nullable()();
  TextColumn get saleId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EncargoRow')
class Encargos extends Table {
  TextColumn get id => text()();
  TextColumn get customerName => text()();
  TextColumn get customerId => text().nullable()();
  TextColumn get phone => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get due => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get status => text()();
  TextColumn get saleId => text().nullable()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  BoolColumn get fictitious => boolean().withDefault(const Constant(false))();
  DateTimeColumn get consentAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EncargoItemRow')
class EncargoItems extends Table {
  TextColumn get encargoId =>
      text().references(Encargos, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  RealColumn get quantity => real()();
  TextColumn get unitShort => text()();
  TextColumn get presentationId => text().nullable()();
  TextColumn get typeId => text().nullable()();

  @override
  Set<Column> get primaryKey => {encargoId, position};
}

@DataClassName('ShoppingItemRow')
class ShoppingItems extends Table {
  TextColumn get id => text()();
  IntColumn get position => integer()();
  TextColumn get name => text()();
  RealColumn get quantity => real()();
  TextColumn get unitShort => text()();
  TextColumn get presentationId => text().nullable()();
  TextColumn get typeId => text().nullable()();
  BoolColumn get suggested => boolean()();
  BoolColumn get checked => boolean()();
  TextColumn get note => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Ajustes sueltos (tema, tipografía, PIN con hash, bloqueo por intentos…).
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    ProductTypes,
    Presentations,
    Lots,
    Purchases,
    PurchaseLines,
    Sales,
    SaleLines,
    SaleLotTakes,
    Customers,
    CreditMovements,
    Encargos,
    EncargoItems,
    ShoppingItems,
    Settings,
    StockOuts,
    CashMoves,
    CashCloses,
  ],
)
class CaseritoDatabase extends _$CaseritoDatabase {
  CaseritoDatabase(super.executor);

  /// Abre el archivo `caserito.sqlite` en la carpeta privada de soporte de la
  /// app (no en Documentos): Android, datos privados de la app; Windows,
  /// %APPDATA%\pe.caserito.libre\Caserito.
  /// [name] es "caserito" para la tienda real y otro para la de práctica.
  factory CaseritoDatabase.open({String name = 'caserito'}) => CaseritoDatabase(
    driftDatabase(
      name: name,
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    ),
  );

  @override
  /// 1: primera versión. 2: cómo vence cada producto (vencimiento por tipo).
  /// 3: salidas sin venta (consumo propio…) y sacos de peso aproximado.
  /// 4: cuadre de caja.
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX idx_lots_presentation ON lots (presentation_id)',
      );
      await customStatement(
        'CREATE INDEX idx_sales_created ON sales (created_at)',
      );
      await customStatement(
        'CREATE INDEX idx_movements_customer ON credit_movements (customer_id)',
      );
    },
    // Las actualizaciones solo AGREGAN columnas: nunca se pierden datos.
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(productTypes, productTypes.expiryKind);
        await m.addColumn(productTypes, productTypes.shelfLifeDays);
        await m.addColumn(productTypes, productTypes.alertDays);
      }
      if (from < 3) {
        await m.addColumn(lots, lots.tolerance);
        await m.createTable(stockOuts);
      }
      if (from < 4) {
        await m.createTable(cashMoves);
        await m.createTable(cashCloses);
      }
    },
    beforeOpen: (details) async {
      // Respeta las relaciones (borrar una venta borra sus líneas).
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<String?> setting(String key) async => (await (select(
    settings,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> putSetting(String key, String value) => into(settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<void> deleteSetting(String key) =>
      (delete(settings)..where((s) => s.key.equals(key))).go();
}
