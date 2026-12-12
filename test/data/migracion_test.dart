import 'dart:io';

import 'package:caserito/core/database/caserito_database.dart';
import 'package:caserito/data/datos_cargados.dart';
import 'package:caserito/data/persistencia.dart';
import 'package:caserito/features/caja/domain/caja.dart';
import 'package:caserito/features/caja/presentation/caja_controller.dart';
import 'package:caserito/features/inventario/domain/producto.dart';
import 'package:caserito/features/inventario/domain/salida.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/inventario/presentation/salidas_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Abre la app sobre [db] como lo haría main(): carga y activa el guardado.
Future<ProviderContainer> _open(CaseritoDatabase db) async {
  final loaded = await loadAll(db);
  final c = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      loadedDataProvider.overrideWithValue(loaded),
    ],
  );
  c.read(persistenceProvider);
  return c;
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('caserito'));
  tearDown(() async => dir.delete(recursive: true));

  test('una base de la versión 1 se actualiza sin perder datos', () async {
    final file = File('${dir.path}/caserito.sqlite');

    // 1. Una base como la de la versión 1 (sin las columnas nuevas).
    var db = CaseritoDatabase(NativeDatabase(file));
    var c = await _open(db);
    await c.read(persistenceProvider)!.flush();
    final before = c.read(inventoryProvider).length;
    c.dispose();
    for (final col in ['expiry_kind', 'shelf_life_days', 'alert_days']) {
      await db.customStatement('ALTER TABLE product_types DROP COLUMN $col');
    }
    await db.customStatement('ALTER TABLE lots DROP COLUMN tolerance');
    await db.customStatement('DROP TABLE stock_outs');
    await db.customStatement('DROP TABLE cash_moves');
    await db.customStatement('DROP TABLE cash_closes');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    // 2. La app nueva la abre: agrega las columnas y conserva todo.
    db = CaseritoDatabase(NativeDatabase(file));
    final loaded = await loadAll(db);
    expect(loaded, isNotNull);
    expect(loaded!.inventory.length, before);
    expect(
      loaded.inventory.every((t) => t.expiryKind == ExpiryKind.none),
      isTrue,
    );
    final version = (await db.customSelect('PRAGMA user_version').getSingle())
        .data
        .values
        .first;
    expect(version, db.schemaVersion);

    // 3. Y guarda los datos nuevos.
    c = await _open(db);
    final first = c.read(inventoryProvider).first;
    c
        .read(inventoryProvider.notifier)
        .upsert(
          first.copyWith(
            expiryKind: ExpiryKind.fresh,
            shelfLifeDays: 4,
            alertDays: 2,
          ),
        );
    await c.read(persistenceProvider)!.flush();
    c.dispose();
    final again = (await loadAll(db))!.inventory
        .firstWhere((t) => t.id == first.id);
    expect(again.expiryKind, ExpiryKind.fresh);
    expect(again.shelfLifeDays, 4);
    expect(again.alertDays, 2);

    // 4. La tabla nueva de salidas también guarda y carga.
    c = await _open(db);
    final p = c.read(inventoryProvider).first.presentations.first;
    final r = c
        .read(stockOutsProvider.notifier)
        .register(
          presentationId: p.id,
          quantity: 1,
          reason: OutReason.propio,
          note: 'almuerzo',
        );
    expect(r, isNotNull);
    await c.read(persistenceProvider)!.flush();
    c.dispose();
    final outs = (await loadAll(db))!.stockOuts;
    expect(outs, hasLength(1));
    expect(outs.single.reason, OutReason.propio);
    expect(outs.single.note, 'almuerzo');

    // 5. La caja (versión 4) también guarda y carga, con sus ajustes.
    c = await _open(db);
    final cash = c.read(cashProvider.notifier);
    cash.open(5000);
    cash.move(CashMoveKind.saque, 1200, note: 'luz');
    cash.close(countedCents: 3700, leftCents: 2000);
    cash.setTolerance(100);
    cash.setIncludePurchases(false);
    await c.read(persistenceProvider)!.flush();
    c.dispose();
    final data = (await loadAll(db))!;
    expect(data.cashMoves, hasLength(2));
    expect(
      data.cashMoves.firstWhere((m) => m.kind == CashMoveKind.saque).note,
      'luz',
    );
    expect(data.cashCloses.single.countedCents, 3700);
    expect(data.cashCloses.single.leftCents, 2000);
    expect(data.cashSettings.toleranceCents, 100);
    expect(data.cashSettings.includePurchases, isFalse);
    await db.close();
  });
}
