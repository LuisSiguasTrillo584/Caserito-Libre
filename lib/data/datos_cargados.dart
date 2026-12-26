import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/caserito_database.dart';
import '../core/theme/caserito_typography.dart';
import '../features/ajustes/presentation/appearance_controller.dart'
    show TextSize;
import '../features/caja/domain/caja.dart';
import '../features/compras/domain/compra.dart';
import '../features/compras/domain/lista_compras.dart';
import '../features/encargos/domain/encargo.dart';
import '../features/encargos/domain/lista_hoy_choice.dart';
import '../features/encargos/domain/lista_web.dart';
import '../features/fiados/domain/fiado.dart';
import '../features/inventario/domain/producto.dart';
import '../features/inventario/domain/salida.dart';
import '../features/ventas/domain/carrito.dart';
import '../features/ventas/domain/producto_venta.dart';
import '../features/ventas/domain/venta.dart';

/// Base de datos abierta (nula en pruebas: todo queda en memoria).
final databaseProvider = Provider<CaseritoDatabase?>((ref) => null);

/// Datos leídos de la base al abrir la app. Nulo si la base es nueva (o en
/// pruebas): entonces cada módulo arranca vacío (o con datos ficticios en
/// modo desarrollo) y se guardan por primera vez.
final loadedDataProvider = Provider<LoadedData?>((ref) => null);

/// Base de la tienda REAL: guarda el PIN, la apariencia y el bloqueo,
/// aunque esté abierta la tienda de práctica. Con una sola tienda (o en
/// pruebas) es la misma que [databaseProvider].
final realDatabaseProvider = Provider<CaseritoDatabase?>(
  (ref) => ref.watch(databaseProvider),
);

/// Lo cargado de la tienda REAL (apariencia, bloqueo, intentos de PIN).
final realLoadedDataProvider = Provider<LoadedData?>(
  (ref) => ref.watch(loadedDataProvider),
);

/// Claves de la tabla de ajustes.
abstract final class SettingKeys {
  static const initialized = 'inicializado';
  static const theme = 'apariencia.tema';
  static const font = 'apariencia.fuente';
  static const textSize = 'apariencia.tamano';
  static const unitMemory = 'compras.unidades';
  static const dismissed = 'lista.descartados';
  static const failedAttempts = 'acceso.intentos';
  static const lockedUntil = 'acceso.bloqueado_hasta';
  static const autoLockMinutes = 'acceso.bloqueo_minutos';
  static const lastUse = 'acceso.ultimo_uso';
  static const pinHash = 'pin.hash';
  static const pinSalt = 'pin.sal';
  static const pinIterations = 'pin.vueltas';
  static const pinLength = 'pin.largo';
  static const rescueHash = 'rescate.hash';
  static const rescueSalt = 'rescate.sal';
  static const rescueIterations = 'rescate.vueltas';
  static const listaWeb = 'lista.web';
  static const todayList = 'lista.elegido';
  static const cashTolerance = 'caja.tolerancia';
  static const cashIncludesPurchases = 'caja.compras';
}

class LoadedData {
  const LoadedData({
    required this.inventory,
    required this.lots,
    required this.purchases,
    required this.unitMemory,
    required this.sales,
    required this.customers,
    required this.movements,
    required this.encargos,
    required this.shoppingItems,
    this.stockOuts = const [],
    this.cashMoves = const [],
    this.cashCloses = const [],
    this.cashSettings = const CashSettings(),
    this.autoLockMinutes,
    this.lastUse,
    this.listaWeb,
    this.todayList,
    required this.dismissed,
    required this.failedAttempts,
    this.lockedUntil,
    this.themeMode,
    this.font,
    this.textSize,
  });

  final List<ProductType> inventory;
  final List<Lot> lots;
  final List<Purchase> purchases;
  final Map<String, PurchaseUnitMemory> unitMemory;
  final List<Sale> sales;
  final List<Customer> customers;
  final List<CreditMovement> movements;
  final List<Encargo> encargos;
  final List<ShoppingItem> shoppingItems;
  final List<StockOut> stockOuts;
  final List<CashMove> cashMoves;
  final List<CashClose> cashCloses;
  final CashSettings cashSettings;

  /// Minutos fuera de la app antes de pedir el PIN (nulo: el sugerido).
  final int? autoLockMinutes;

  /// Última vez que se usó la app (nulo: nunca).
  final DateTime? lastUse;

  /// La lista en internet (nulo: nunca la usó).
  final ListaWeb? listaWeb;

  /// Secciones y precios de la lista del día (nulo: la sugerencia).
  final TodayListChoice? todayList;
  final Set<String> dismissed;
  final int failedAttempts;
  final DateTime? lockedUntil;
  final ThemeMode? themeMode;
  final CaseritoFont? font;
  final TextSize? textSize;
}

T _enum<T extends Enum>(List<T> values, String name, T fallback) =>
    values.where((v) => v.name == name).firstOrNull ?? fallback;

/// Lee todo de la base. Devuelve nulo si la base todavía no se inicializó.
Future<LoadedData?> loadAll(CaseritoDatabase db) async {
  if (await db.setting(SettingKeys.initialized) != '1') return null;

  // Inventario.
  final presRows = await (db.select(
    db.presentations,
  )..orderBy([(p) => OrderingTerm(expression: p.position)])).get();
  final presByType = <String, List<Presentation>>{};
  for (final r in presRows) {
    presByType
        .putIfAbsent(r.typeId, () => [])
        .add(
          Presentation(
            id: r.id,
            label: r.label,
            unit: _enum(SaleUnit.values, r.unit, SaleUnit.unidad),
            priceCents: r.priceCents,
            stock: r.stock,
            minStock: r.minStock,
            barcode: r.barcode,
            nearestExpiry: r.nearestExpiry,
          ),
        );
  }
  final typeRows = await (db.select(
    db.productTypes,
  )..orderBy([(t) => OrderingTerm(expression: t.position)])).get();
  final inventory = [
    for (final r in typeRows)
      ProductType(
        id: r.id,
        name: r.name,
        category: r.category,
        art: r.art == null
            ? null
            : _enum(ProductArt.values, r.art!, ProductArt.generico),
        imagePath: r.imagePath,
        isFictitious: r.fictitious,
        presentations: presByType[r.id] ?? const [],
        expiryKind: ExpiryKind.fromName(r.expiryKind),
        shelfLifeDays: r.shelfLifeDays,
        alertDays: r.alertDays,
      ),
  ];

  // Lotes.
  final lots = [
    for (final r in await db.select(db.lots).get())
      Lot(
        id: r.id,
        presentationId: r.presentationId,
        quantity: r.quantity,
        remaining: r.remaining,
        unitCostCents: r.unitCostCents,
        receivedAt: r.receivedAt,
        expiry: r.expiry,
        purchaseId: r.purchaseId,
        tolerance: r.tolerance,
      ),
  ];

  // Compras.
  final lineRows = await (db.select(
    db.purchaseLines,
  )..orderBy([(l) => OrderingTerm(expression: l.position)])).get();
  final linesByPurchase = <String, List<PurchaseLine>>{};
  for (final r in lineRows) {
    linesByPurchase
        .putIfAbsent(r.purchaseId, () => [])
        .add(
          PurchaseLine(
            presentationId: r.presentationId,
            productName: r.productName,
            purchaseUnit: r.purchaseUnit,
            factor: r.factor,
            purchaseQuantity: r.purchaseQuantity,
            totalCostCents: r.totalCostCents,
            saleUnitShort: r.saleUnitShort,
            expiry: r.expiry,
          ),
        );
  }
  final purchases = [
    for (final r in await (db.select(
      db.purchases,
    )..orderBy([(p) => OrderingTerm.desc(p.date)])).get())
      Purchase(
        id: r.id,
        date: r.date,
        supplier: r.supplier,
        lines: linesByPurchase[r.id] ?? const [],
      ),
  ];

  // Ventas.
  final saleLineRows = await (db.select(
    db.saleLines,
  )..orderBy([(l) => OrderingTerm(expression: l.position)])).get();
  final linesBySale = <String, List<CartLine>>{};
  for (final r in saleLineRows) {
    linesBySale
        .putIfAbsent(r.saleId, () => [])
        .add(
          CartLine(
            product: SaleProduct(
              id: r.productId,
              name: r.productName,
              unit: _enum(SaleUnit.values, r.unit, SaleUnit.unidad),
              priceCents: r.priceCents,
              stock: 0,
              category: r.category,
              typeId: r.typeId,
            ),
            quantity: r.quantity,
          ),
        );
  }
  final takeRows = await (db.select(
    db.saleLotTakes,
  )..orderBy([(l) => OrderingTerm(expression: l.position)])).get();
  final takesBySale = <String, Map<String, List<LotTake>>>{};
  for (final r in takeRows) {
    takesBySale
        .putIfAbsent(r.saleId, () => {})
        .putIfAbsent(r.presentationId, () => [])
        .add(LotTake(r.lotId, r.quantity, r.unitCostCents));
  }
  final sales = [
    for (final r in await (db.select(
      db.sales,
    )..orderBy([(s) => OrderingTerm(expression: s.createdAt)])).get())
      Sale(
        id: r.id,
        lines: linesBySale[r.id] ?? const [],
        totalCents: r.totalCents,
        createdAt: r.createdAt,
        receivedCents: r.receivedCents,
        fiadoCustomerId: r.fiadoCustomerId,
        costCents: r.costCents,
        uncostedLines: r.uncostedLines,
        lotTakes: takesBySale[r.id] ?? const {},
      ),
  ];

  // Fiados.
  final customers = [
    for (final r in await db.select(db.customers).get())
      Customer(
        id: r.id,
        name: r.name,
        phone: r.phone,
        note: r.note,
        creditLimitCents: r.creditLimitCents,
        isFictitious: r.fictitious,
        consentAt: r.consentAt,
      ),
  ];
  final movements = [
    for (final r in await (db.select(
      db.creditMovements,
    )..orderBy([(m) => OrderingTerm(expression: m.date)])).get())
      CreditMovement(
        id: r.id,
        customerId: r.customerId,
        kind: _enum(MovementKind.values, r.kind, MovementKind.fiado),
        amountCents: r.amountCents,
        date: r.date,
        detail: r.detail,
        saleId: r.saleId,
      ),
  ];

  // Encargos.
  final itemRows = await (db.select(
    db.encargoItems,
  )..orderBy([(i) => OrderingTerm(expression: i.position)])).get();
  final itemsByEncargo = <String, List<EncargoItem>>{};
  for (final r in itemRows) {
    itemsByEncargo
        .putIfAbsent(r.encargoId, () => [])
        .add(
          EncargoItem(
            name: r.name,
            quantity: r.quantity,
            unitShort: r.unitShort,
            presentationId: r.presentationId,
            typeId: r.typeId,
          ),
        );
  }
  final encargos = [
    for (final r in await db.select(db.encargos).get())
      Encargo(
        id: r.id,
        customerName: r.customerName,
        customerId: r.customerId,
        phone: r.phone,
        items: itemsByEncargo[r.id] ?? const [],
        createdAt: r.createdAt,
        due: r.due,
        note: r.note,
        status: _enum(EncargoStatus.values, r.status, EncargoStatus.pendiente),
        saleId: r.saleId,
        closedAt: r.closedAt,
        isFictitious: r.fictitious,
        consentAt: r.consentAt,
      ),
  ];

  // Salidas que no son ventas (consumo propio, mermas, diferencias).
  final stockOuts = [
    for (final r in await (db.select(
      db.stockOuts,
    )..orderBy([(o) => OrderingTerm.desc(o.date)])).get())
      StockOut(
        id: r.id,
        date: r.date,
        presentationId: r.presentationId,
        typeId: r.typeId,
        productName: r.productName,
        unitShort: r.unitShort,
        quantity: r.quantity,
        costCents: r.costCents,
        reason: OutReason.fromName(r.reason),
        note: r.note,
      ),
  ];

  // Caja: aperturas, plata que entra o sale, y cierres.
  final cashMoves = [
    for (final r in await (db.select(
      db.cashMoves,
    )..orderBy([(m) => OrderingTerm.desc(m.date)])).get())
      CashMove(
        id: r.id,
        date: r.date,
        kind: CashMoveKind.fromName(r.kind),
        amountCents: r.amountCents,
        note: r.note,
      ),
  ];
  final cashCloses = [
    for (final r in await (db.select(
      db.cashCloses,
    )..orderBy([(c) => OrderingTerm.desc(c.closedAt)])).get())
      CashClose(
        id: r.id,
        from: r.fromDate,
        closedAt: r.closedAt,
        openingCents: r.openingCents,
        cashSalesCents: r.cashSalesCents,
        abonosCents: r.abonosCents,
        purchasesCents: r.purchasesCents,
        inCents: r.inCents,
        outCents: r.outCents,
        countedCents: r.countedCents,
        leftCents: r.leftCents,
      ),
  ];
  final tolerance = int.tryParse(
    await db.setting(SettingKeys.cashTolerance) ?? '',
  );
  final cashSettings = CashSettings(
    toleranceCents: tolerance ?? CashSettings.defaultToleranceCents,
    includePurchases:
        await db.setting(SettingKeys.cashIncludesPurchases) != '0',
  );

  // Lista de compras.
  final shoppingItems = [
    for (final r in await (db.select(
      db.shoppingItems,
    )..orderBy([(i) => OrderingTerm(expression: i.position)])).get())
      ShoppingItem(
        id: r.id,
        name: r.name,
        quantity: r.quantity,
        unitShort: r.unitShort,
        presentationId: r.presentationId,
        typeId: r.typeId,
        suggested: r.suggested,
        checked: r.checked,
        note: r.note,
      ),
  ];

  // Ajustes.
  final unitMemoryJson = await db.setting(SettingKeys.unitMemory);
  final unitMemory = <String, PurchaseUnitMemory>{};
  if (unitMemoryJson != null) {
    final m = jsonDecode(unitMemoryJson) as Map<String, dynamic>;
    m.forEach((k, v) {
      final e = v as Map<String, dynamic>;
      unitMemory[k] = PurchaseUnitMemory(
        e['unidad'] as String,
        (e['factor'] as num).toDouble(),
      );
    });
  }
  final dismissedJson = await db.setting(SettingKeys.dismissed);
  final theme = await db.setting(SettingKeys.theme);
  final font = await db.setting(SettingKeys.font);
  final textSize = await db.setting(SettingKeys.textSize);
  final lockedUntil = await db.setting(SettingKeys.lockedUntil);

  return LoadedData(
    inventory: inventory,
    lots: lots,
    purchases: purchases,
    unitMemory: unitMemory,
    sales: sales,
    customers: customers,
    movements: movements,
    encargos: encargos,
    shoppingItems: shoppingItems,
    stockOuts: stockOuts,
    cashMoves: cashMoves,
    cashCloses: cashCloses,
    cashSettings: cashSettings,
    autoLockMinutes: int.tryParse(
      await db.setting(SettingKeys.autoLockMinutes) ?? '',
    ),
    todayList: TodayListChoice.fromJson(
      await db.setting(SettingKeys.todayList),
    ),
    listaWeb: ListaWeb.fromJson(await db.setting(SettingKeys.listaWeb)),
    lastUse: DateTime.tryParse(await db.setting(SettingKeys.lastUse) ?? ''),
    dismissed: dismissedJson == null
        ? const {}
        : {for (final s in jsonDecode(dismissedJson) as List) s as String},
    failedAttempts:
        int.tryParse(await db.setting(SettingKeys.failedAttempts) ?? '') ?? 0,
    lockedUntil: lockedUntil == null ? null : DateTime.tryParse(lockedUntil),
    themeMode: theme == null
        ? null
        : _enum(ThemeMode.values, theme, ThemeMode.light),
    font: font == null ? null : CaseritoFont.fromName(font),
    textSize: textSize == null
        ? null
        : _enum(TextSize.values, textSize, TextSize.normal),
  );
}
