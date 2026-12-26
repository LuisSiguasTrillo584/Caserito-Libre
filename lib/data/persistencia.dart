import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../core/database/caserito_database.dart';
import '../features/acceso/presentation/bloqueo_automatico.dart';
import '../features/acceso/presentation/session_controller.dart';
import '../features/ajustes/presentation/appearance_controller.dart';
import '../features/caja/domain/caja.dart';
import '../features/caja/presentation/caja_controller.dart';
import '../features/compras/domain/compra.dart';
import '../features/compras/presentation/compras_controller.dart';
import '../features/compras/presentation/lista_compras_controller.dart';
import '../features/encargos/domain/encargo.dart';
import '../features/encargos/presentation/encargos_controller.dart';
import '../features/encargos/presentation/lista_hoy_prefs.dart';
import '../features/encargos/presentation/lista_web_controller.dart';
import '../features/fiados/domain/fiado.dart';
import '../features/fiados/presentation/fiados_controller.dart';
import '../features/inventario/domain/producto.dart';
import '../features/inventario/domain/salida.dart';
import '../features/inventario/presentation/inventario_controller.dart';
import '../features/inventario/presentation/salidas_controller.dart';
import '../features/ventas/domain/venta.dart';
import '../features/ventas/presentation/historial_ventas.dart';
import 'datos_cargados.dart';

/// Guarda en la base cada cambio de los módulos.
///
/// Escucha a cada módulo y, cuando cambia, compara con lo anterior y
/// escribe solo lo nuevo, lo modificado y lo borrado, en una transacción.
/// Las escrituras van en fila, en el mismo orden en que ocurrieron.
class PersistenceCoordinator {
  PersistenceCoordinator(this.db);

  final CaseritoDatabase db;
  Future<void> _chain = Future.value();

  /// Último error al guardar (para mostrar un aviso si algo falla).
  Object? lastError;

  /// Espera a que se terminen de escribir los cambios pendientes.
  Future<void> flush() => _chain;

  void _enqueue(Future<void> Function() write) {
    _chain = _chain.then((_) => db.transaction(write)).catchError((
      Object e,
      StackTrace st,
    ) {
      lastError = e;
      debugPrint('Caserito: no se pudo guardar un cambio: $e\n$st');
    });
  }

  /// Empieza a escuchar. Si la base es nueva, primero guarda todo lo que
  /// tienen los módulos (datos ficticios en desarrollo, nada en lanzamiento).
  void attach(Ref ref, {required bool firstRun}) {
    void watch<T>(
      ProviderListenable<T> provider,
      Future<void> Function(T? prev, T next) write,
    ) {
      if (firstRun) {
        final current = ref.read(provider);
        _enqueue(() => write(null, current));
      }
      ref.listen<T>(
        provider,
        (prev, next) => _enqueue(() => write(prev, next)),
      );
    }

    watch(inventoryProvider, (p, n) => _inventory(p ?? const [], n));
    watch(lotsProvider, (p, n) => _lots(p ?? const [], n));
    watch(purchasesProvider, (p, n) => _purchases(p, n));
    watch(salesHistoryProvider, (p, n) => _sales(p ?? const [], n));
    watch(fiadosProvider, (p, n) => _fiados(p, n));
    watch(encargosProvider, (p, n) => _encargos(p ?? const [], n));
    watch(shoppingListProvider, (p, n) => _shopping(n));
    watch(stockOutsProvider, (p, n) => _stockOuts(p ?? const [], n));
    watch(cashProvider, (p, n) => _cash(p ?? const CashState(), n));
    watch(
      todayListPrefsProvider,
      (p, n) => db.putSetting(SettingKeys.todayList, n.toJson()),
    );
    watch(listaWebProvider, (p, n) async {
      if (n == null) return;
      await db.putSetting(SettingKeys.listaWeb, n.toJson());
    });
    // Apariencia, intentos de PIN y bloqueo: siempre en la tienda real.
    final settings = ref.read(realDatabaseProvider) ?? db;
    watch(appearanceProvider, (p, n) async {
      await settings.putSetting(SettingKeys.theme, n.themeMode.name);
      await settings.putSetting(SettingKeys.font, n.font.name);
      await settings.putSetting(SettingKeys.textSize, n.textSize.name);
    });
    watch(sessionProvider, (p, n) => _session(settings, n));
    watch(
      autoLockProvider,
      (p, n) => settings.putSetting(SettingKeys.autoLockMinutes, '$n'),
    );
    watch(lastUseProvider, (p, n) async {
      if (n == null) return;
      await settings.putSetting(SettingKeys.lastUse, n.toIso8601String());
    });

    if (firstRun) {
      _enqueue(() => db.putSetting(SettingKeys.initialized, '1'));
    }
  }

  /// Compara dos listas por id: guarda lo nuevo o cambiado y borra lo que
  /// ya no está. Los objetos son inmutables, así que "sin cambios" es "el
  /// mismo objeto".
  static Future<void> _diff<T>(
    List<T> prev,
    List<T> next,
    String Function(T) id,
    Future<void> Function(T item, int index) upsert,
    Future<void> Function(String id) remove,
  ) async {
    final before = {for (final p in prev) id(p): p};
    final now = <String>{};
    for (final (i, item) in next.indexed) {
      final key = id(item);
      now.add(key);
      if (!identical(before[key], item)) await upsert(item, i);
    }
    for (final key in before.keys) {
      if (!now.contains(key)) await remove(key);
    }
  }

  Future<void> _inventory(List<ProductType> prev, List<ProductType> next) =>
      _diff(
        prev,
        next,
        (t) => t.id,
        (t, i) async {
          await db
              .into(db.productTypes)
              .insertOnConflictUpdate(
                ProductTypesCompanion.insert(
                  id: t.id,
                  name: t.name,
                  category: t.category,
                  art: Value(t.art?.name),
                  imagePath: Value(t.imagePath),
                  fictitious: Value(t.isFictitious),
                  position: Value(i),
                  expiryKind: Value(t.expiryKind.name),
                  shelfLifeDays: Value(t.shelfLifeDays),
                  alertDays: Value(t.alertDays),
                ),
              );
          await (db.delete(
            db.presentations,
          )..where((p) => p.typeId.equals(t.id))).go();
          for (final (j, p) in t.presentations.indexed) {
            await db
                .into(db.presentations)
                .insert(
                  PresentationsCompanion.insert(
                    id: p.id,
                    typeId: t.id,
                    label: p.label,
                    unit: p.unit.name,
                    priceCents: p.priceCents,
                    stock: p.stock,
                    minStock: p.minStock,
                    barcode: Value(p.barcode),
                    nearestExpiry: Value(p.nearestExpiry),
                    position: Value(j),
                  ),
                );
          }
        },
        (id) =>
            (db.delete(db.productTypes)..where((t) => t.id.equals(id))).go(),
      );

  Future<void> _lots(List<Lot> prev, List<Lot> next) => _diff(
    prev,
    next,
    (l) => l.id,
    (l, _) => db
        .into(db.lots)
        .insertOnConflictUpdate(
          LotsCompanion.insert(
            id: l.id,
            presentationId: l.presentationId,
            quantity: l.quantity,
            remaining: l.remaining,
            unitCostCents: l.unitCostCents,
            receivedAt: l.receivedAt,
            expiry: Value(l.expiry),
            purchaseId: Value(l.purchaseId),
            tolerance: Value(l.tolerance),
          ),
        ),
    (id) => (db.delete(db.lots)..where((l) => l.id.equals(id))).go(),
  );

  Future<void> _purchases(PurchasesState? prev, PurchasesState next) async {
    await _diff<Purchase>(
      prev?.purchases ?? const [],
      next.purchases,
      (p) => p.id,
      (p, _) async {
        await db
            .into(db.purchases)
            .insertOnConflictUpdate(
              PurchasesCompanion.insert(
                id: p.id,
                date: p.date,
                supplier: Value(p.supplier),
              ),
            );
        await (db.delete(
          db.purchaseLines,
        )..where((l) => l.purchaseId.equals(p.id))).go();
        for (final (i, l) in p.lines.indexed) {
          await db
              .into(db.purchaseLines)
              .insert(
                PurchaseLinesCompanion.insert(
                  purchaseId: p.id,
                  position: i,
                  presentationId: l.presentationId,
                  productName: l.productName,
                  purchaseUnit: l.purchaseUnit,
                  factor: l.factor,
                  purchaseQuantity: l.purchaseQuantity,
                  totalCostCents: l.totalCostCents,
                  saleUnitShort: l.saleUnitShort,
                  expiry: Value(l.expiry),
                ),
              );
        }
      },
      (id) => (db.delete(db.purchases)..where((p) => p.id.equals(id))).go(),
    );
    if (!identical(prev?.unitMemory, next.unitMemory)) {
      await db.putSetting(
        SettingKeys.unitMemory,
        jsonEncode({
          for (final e in next.unitMemory.entries)
            e.key: {'unidad': e.value.unit, 'factor': e.value.factor},
        }),
      );
    }
  }

  Future<void> _sales(List<Sale> prev, List<Sale> next) => _diff(
    prev,
    next,
    (s) => s.id,
    (s, _) async {
      await db
          .into(db.sales)
          .insertOnConflictUpdate(
            SalesCompanion.insert(
              id: s.id,
              createdAt: s.createdAt,
              totalCents: s.totalCents,
              receivedCents: Value(s.receivedCents),
              fiadoCustomerId: Value(s.fiadoCustomerId),
              costCents: Value(s.costCents),
              uncostedLines: Value(s.uncostedLines),
            ),
          );
      await (db.delete(db.saleLines)..where((l) => l.saleId.equals(s.id))).go();
      await (db.delete(
        db.saleLotTakes,
      )..where((l) => l.saleId.equals(s.id))).go();
      for (final (i, l) in s.lines.indexed) {
        await db
            .into(db.saleLines)
            .insert(
              SaleLinesCompanion.insert(
                saleId: s.id,
                position: i,
                productId: l.product.id,
                productName: l.product.name,
                unit: l.product.unit.name,
                priceCents: l.product.priceCents,
                quantity: l.quantity,
                category: Value(l.product.category),
                typeId: Value(l.product.typeId),
              ),
            );
      }
      var k = 0;
      for (final e in s.lotTakes.entries) {
        for (final t in e.value) {
          await db
              .into(db.saleLotTakes)
              .insert(
                SaleLotTakesCompanion.insert(
                  saleId: s.id,
                  position: k++,
                  presentationId: e.key,
                  lotId: t.lotId,
                  quantity: t.quantity,
                  unitCostCents: t.unitCostCents,
                ),
              );
        }
      }
    },
    (id) => (db.delete(db.sales)..where((s) => s.id.equals(id))).go(),
  );

  Future<void> _fiados(FiadosState? prev, FiadosState next) async {
    await _diff<Customer>(
      prev?.customers ?? const [],
      next.customers,
      (c) => c.id,
      (c, _) => db
          .into(db.customers)
          .insertOnConflictUpdate(
            CustomersCompanion.insert(
              id: c.id,
              name: c.name,
              phone: Value(c.phone),
              note: Value(c.note),
              creditLimitCents: Value(c.creditLimitCents),
              fictitious: Value(c.isFictitious),
              consentAt: Value(c.consentAt),
            ),
          ),
      (id) => (db.delete(db.customers)..where((c) => c.id.equals(id))).go(),
    );
    await _diff<CreditMovement>(
      prev?.movements ?? const [],
      next.movements,
      (m) => m.id,
      (m, _) => db
          .into(db.creditMovements)
          .insertOnConflictUpdate(
            CreditMovementsCompanion.insert(
              id: m.id,
              customerId: m.customerId,
              kind: m.kind.name,
              amountCents: m.amountCents,
              date: m.date,
              detail: Value(m.detail),
              saleId: Value(m.saleId),
            ),
          ),
      (id) =>
          (db.delete(db.creditMovements)..where((m) => m.id.equals(id))).go(),
    );
  }

  Future<void> _encargos(List<Encargo> prev, List<Encargo> next) =>
      _diff(prev, next, (e) => e.id, (e, _) async {
        await db
            .into(db.encargos)
            .insertOnConflictUpdate(
              EncargosCompanion.insert(
                id: e.id,
                customerName: e.customerName,
                customerId: Value(e.customerId),
                phone: Value(e.phone),
                createdAt: e.createdAt,
                due: Value(e.due),
                note: Value(e.note),
                status: e.status.name,
                saleId: Value(e.saleId),
                closedAt: Value(e.closedAt),
                fictitious: Value(e.isFictitious),
                consentAt: Value(e.consentAt),
              ),
            );
        await (db.delete(
          db.encargoItems,
        )..where((i) => i.encargoId.equals(e.id))).go();
        for (final (i, item) in e.items.indexed) {
          await db
              .into(db.encargoItems)
              .insert(
                EncargoItemsCompanion.insert(
                  encargoId: e.id,
                  position: i,
                  name: item.name,
                  quantity: item.quantity,
                  unitShort: item.unitShort,
                  presentationId: Value(item.presentationId),
                  typeId: Value(item.typeId),
                ),
              );
        }
      }, (id) => (db.delete(db.encargos)..where((e) => e.id.equals(id))).go());

  Future<void> _stockOuts(List<StockOut> prev, List<StockOut> next) => _diff(
    prev,
    next,
    (o) => o.id,
    (o, _) => db
        .into(db.stockOuts)
        .insertOnConflictUpdate(
          StockOutsCompanion.insert(
            id: o.id,
            date: o.date,
            presentationId: o.presentationId,
            typeId: Value(o.typeId),
            productName: o.productName,
            unitShort: o.unitShort,
            quantity: o.quantity,
            costCents: o.costCents,
            reason: o.reason.name,
            note: Value(o.note),
          ),
        ),
    (id) => (db.delete(db.stockOuts)..where((o) => o.id.equals(id))).go(),
  );

  Future<void> _cash(CashState prev, CashState next) async {
    await _diff<CashMove>(
      prev.moves,
      next.moves,
      (m) => m.id,
      (m, _) => db
          .into(db.cashMoves)
          .insertOnConflictUpdate(
            CashMovesCompanion.insert(
              id: m.id,
              date: m.date,
              kind: m.kind.name,
              amountCents: m.amountCents,
              note: Value(m.note),
            ),
          ),
      (id) => (db.delete(db.cashMoves)..where((m) => m.id.equals(id))).go(),
    );
    await _diff<CashClose>(
      prev.closes,
      next.closes,
      (c) => c.id,
      (c, _) => db
          .into(db.cashCloses)
          .insertOnConflictUpdate(
            CashClosesCompanion.insert(
              id: c.id,
              fromDate: c.from,
              closedAt: c.closedAt,
              openingCents: c.openingCents,
              cashSalesCents: c.cashSalesCents,
              abonosCents: c.abonosCents,
              purchasesCents: c.purchasesCents,
              inCents: c.inCents,
              outCents: c.outCents,
              countedCents: c.countedCents,
              leftCents: c.leftCents,
            ),
          ),
      (id) => (db.delete(db.cashCloses)..where((c) => c.id.equals(id))).go(),
    );
    if (!identical(prev.settings, next.settings)) {
      await db.putSetting(
        SettingKeys.cashTolerance,
        '${next.settings.toleranceCents}',
      );
      await db.putSetting(
        SettingKeys.cashIncludesPurchases,
        next.settings.includePurchases ? '1' : '0',
      );
    }
  }

  /// La lista de compras es corta: se reescribe completa.
  Future<void> _shopping(ShoppingState s) async {
    await db.delete(db.shoppingItems).go();
    for (final (i, item) in s.items.indexed) {
      await db
          .into(db.shoppingItems)
          .insert(
            ShoppingItemsCompanion.insert(
              id: item.id,
              position: i,
              name: item.name,
              quantity: item.quantity,
              unitShort: item.unitShort,
              presentationId: Value(item.presentationId),
              typeId: Value(item.typeId),
              suggested: item.suggested,
              checked: item.checked,
              note: Value(item.note),
            ),
          );
    }
    await db.putSetting(
      SettingKeys.dismissed,
      jsonEncode(s.dismissed.toList()),
    );
  }

  /// El bloqueo por intentos se guarda: cerrar la app no lo salta.
  Future<void> _session(CaseritoDatabase to, SessionState s) async {
    await to.putSetting(SettingKeys.failedAttempts, '${s.failedAttempts}');
    final until = s.lockedUntil;
    if (until == null) {
      await to.deleteSetting(SettingKeys.lockedUntil);
    } else {
      await to.putSetting(SettingKeys.lockedUntil, until.toIso8601String());
    }
  }
}

/// Activa el guardado automático (nulo si no hay base, como en pruebas).
final persistenceProvider = Provider<PersistenceCoordinator?>((ref) {
  final db = ref.watch(databaseProvider);
  if (db == null) return null;
  final c = PersistenceCoordinator(db);
  c.attach(ref, firstRun: ref.read(loadedDataProvider) == null);
  return c;
});
