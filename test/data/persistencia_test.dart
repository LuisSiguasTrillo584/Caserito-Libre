import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/features/acceso/domain/codigo_rescate.dart';
import 'package:caserito/core/database/caserito_database.dart';
import 'package:caserito/core/theme/caserito_typography.dart';
import 'package:caserito/data/datos_cargados.dart';
import 'package:caserito/data/persistencia.dart';
import 'package:caserito/features/acceso/data/pin_seguro.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/ajustes/presentation/appearance_controller.dart';
import 'package:caserito/features/compras/domain/compra.dart';
import 'package:caserito/features/compras/presentation/compras_controller.dart';
import 'package:caserito/features/compras/presentation/lista_compras_controller.dart';
import 'package:caserito/features/encargos/presentation/encargos_controller.dart';
import 'package:caserito/features/fiados/presentation/fiados_controller.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:caserito/features/ventas/presentation/historial_ventas.dart';
import 'package:caserito/features/ventas/presentation/venta_controller.dart';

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

Future<void> _flush(ProviderContainer c) =>
    c.read(persistenceProvider)!.flush();

void main() {
  late CaseritoDatabase db;

  setUp(() => db = CaseritoDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('primera vez: guarda los datos iniciales y marca la base', () async {
    expect(await loadAll(db), isNull);
    final c = await _open(db);
    await _flush(c);
    final loaded = await loadAll(db);
    expect(loaded, isNotNull);
    expect(loaded!.inventory.length, c.read(inventoryProvider).length);
    expect(loaded.sales.length, c.read(salesHistoryProvider).length);
    expect(loaded.customers.length, c.read(fiadosProvider).customers.length);
    c.dispose();
  });

  test('todo lo que se hace sobrevive a cerrar y abrir la app', () async {
    var c = await _open(db);
    // Venta fiada a Rosa.
    final pan = c.read(saleCatalogProvider).firstWhere((p) => p.id == 'f-pan');
    final sale = c.read(saleControllerProvider.notifier);
    sale.add(pan, 5);
    final s = await sale.checkout(fiadoCustomerId: 'c-rosa');
    // Compra de arroz con vencimiento.
    c
        .read(purchasesProvider.notifier)
        .register(
          supplier: 'Mayorista',
          lines: [
            PurchaseLine(
              presentationId: 'f-arroz',
              productName: 'Arroz extra a granel',
              purchaseUnit: 'Saco',
              factor: 50,
              purchaseQuantity: 1,
              totalCostCents: 19000,
              saleUnitShort: 'kg',
              expiry: DateTime(2027, 6, 1),
            ),
          ],
        );
    // Cliente nuevo, abono, encargo listo, algo en la lista y apariencia.
    final ana = c.read(fiadosProvider.notifier).addCustomer(name: 'Ana');
    c.read(fiadosProvider.notifier).addFiado(ana, 700);
    c.read(fiadosProvider.notifier).addAbono(ana, 200);
    c.read(encargosProvider.notifier).markReady('e-demo-1');
    c.read(shoppingListProvider.notifier).addFreeText('Bolsas', quantity: 3);
    c.read(appearanceProvider.notifier).setThemeMode(ThemeMode.dark);
    c.read(appearanceProvider.notifier).setFont(CaseritoFont.lexend);
    final panStock = c
        .read(inventoryProvider)
        .firstWhere((t) => t.id == 't-pan')
        .presentations
        .first
        .stock;
    final arrozStock = c
        .read(inventoryProvider)
        .firstWhere((t) => t.id == 't-arroz')
        .presentations
        .first
        .stock;
    await _flush(c);
    c.dispose();

    // "Reabre" la app.
    c = await _open(db);
    final inv = c.read(inventoryProvider);
    expect(
      inv.firstWhere((t) => t.id == 't-pan').presentations.first.stock,
      panStock,
    );
    expect(
      inv.firstWhere((t) => t.id == 't-arroz').presentations.first.stock,
      arrozStock,
    );
    final saved = c.read(salesHistoryProvider).firstWhere((x) => x.id == s!.id);
    expect(saved.totalCents, 150);
    expect(saved.costCents, s!.costCents);
    expect(saved.lines.single.product.name, 'Pan francés (ficticio)');
    expect(saved.lotTakes, isNotEmpty);
    expect(
      c
          .read(fiadosProvider.notifier)
          .accountOf('c-rosa')!
          .movements
          .last
          .saleId,
      s.id,
    );
    expect(c.read(fiadosProvider.notifier).accountOf(ana)!.balanceCents, 500);
    expect(c.read(purchasesProvider).purchases.first.supplier, 'Mayorista');
    expect(c.read(purchasesProvider).unitMemory['f-arroz']!.factor, 50);
    expect(
      c.read(lotsProvider).any((l) => l.expiry == DateTime(2027, 6, 1)),
      isTrue,
    );
    expect(
      c.read(encargosProvider.notifier).byId('e-demo-1')!.status.name,
      'listo',
    );
    expect(
      c.read(shoppingListProvider).items.any((i) => i.name == 'Bolsas'),
      isTrue,
    );
    expect(c.read(appearanceProvider).themeMode, ThemeMode.dark);
    expect(c.read(appearanceProvider).font, CaseritoFont.lexend);

    // Deshacer después de reabrir: la venta se borra también de la base.
    await c.read(saleControllerProvider.notifier).reverseSale(saved);
    await _flush(c);
    c.dispose();
    c = await _open(db);
    expect(c.read(salesHistoryProvider).any((x) => x.id == s.id), isFalse);
    c.dispose();
  });

  test('borrar un cliente borra también su historial de la base', () async {
    var c = await _open(db);
    c.read(fiadosProvider.notifier).deleteCustomer('c-julio');
    await _flush(c);
    c.dispose();
    final rows = await db.select(db.creditMovements).get();
    expect(rows.any((r) => r.customerId == 'c-julio'), isFalse);
    c = await _open(db);
    expect(c.read(fiadosProvider.notifier).customerById('c-julio'), isNull);
    c.dispose();
  });

  test('el bloqueo por intentos no se salta cerrando la app', () async {
    var c = await _open(db);
    c.read(sessionProvider.notifier).state = SessionState(
      failedAttempts: 5,
      lockedUntil: DateTime.now().add(const Duration(seconds: 30)),
    );
    await _flush(c);
    c.dispose();
    c = await _open(db);
    expect(c.read(sessionProvider).failedAttempts, 5);
    expect(
      c.read(sessionProvider.notifier).remainingLockout(),
      isNot(Duration.zero),
    );
    c.dispose();
  });

  group('PIN', () {
    test('se guarda solo el hash con sal y se verifica', () async {
      final pin = await DbPinVerifier.load(db, iterations: 1000);
      expect(pin.isConfigured, isFalse);
      await pin.setPin('2580');
      expect(await pin.verify('2580'), isTrue);
      expect(await pin.verify('2581'), isFalse);

      // Al reabrir sigue funcionando.
      final again = await DbPinVerifier.load(db);
      expect(again.isConfigured, isTrue);
      expect(await again.verify('2580'), isTrue);

      // El PIN no aparece en ninguna parte de los ajustes.
      final all = await db.select(db.settings).get();
      expect(all.any((r) => r.value.contains('2580')), isFalse);
      final hash = base64Decode((await db.setting(SettingKeys.pinHash))!);
      expect(hash, hasLength(32));
    });

    test('código de rescate: solo hash, se verifica y se reemplaza', () async {
      final pin = await DbPinVerifier.load(db, iterations: 1000);
      expect(pin.hasRescue, isFalse);
      expect(await pin.verifyRescue('KD7M-R4PX'), isFalse);
      final code = await pin.createRescueCode();
      expect(isRescueCodeShape(code), isTrue);
      expect(pin.hasRescue, isTrue);
      expect(await pin.verifyRescue(code), isTrue);
      // Se acepta en minúsculas, sin guion o con espacios.
      expect(
        await pin.verifyRescue(normalizeRescueCode(code).toLowerCase()),
        isTrue,
      );
      expect(await pin.verifyRescue('KD7M-R4PA'), isFalse);

      // Al reabrir sigue funcionando y el código no está escrito en claro.
      final again = await DbPinVerifier.load(db);
      expect(again.hasRescue, isTrue);
      expect(await again.verifyRescue(code), isTrue);
      final all = await db.select(db.settings).get();
      expect(
        all.any((r) => r.value.contains(normalizeRescueCode(code))),
        isFalse,
      );

      // Uno nuevo invalida el anterior.
      final other = await again.createRescueCode();
      expect(await again.verifyRescue(other), isTrue);
      if (other != code) expect(await again.verifyRescue(code), isFalse);
    });

    test('la misma clave con otra sal da otro hash', () async {
      final a = await derivePinHash('2580', randomSalt(), 1000);
      final b = await derivePinHash('2580', randomSalt(), 1000);
      expect(constantTimeEquals(a, b), isFalse);
    });

    test('rechaza PIN inválidos y detecta los fáciles', () async {
      final pin = await DbPinVerifier.load(db, iterations: 1000);
      expect(() => pin.setPin('12a4'), throwsArgumentError);
      expect(() => pin.setPin('123'), throwsArgumentError);
      expect(isWeakPin('1111'), isTrue);
      expect(isWeakPin('1234'), isTrue);
      expect(isWeakPin('4321'), isTrue);
      expect(isWeakPin('2580'), isFalse);
    });

    test('cuánto tarda el hash real en este equipo', () async {
      final sw = Stopwatch()..start();
      await derivePinHash('2580', randomSalt(), pinIterations);
      sw.stop();
      // ignore: avoid_print
      print('PBKDF2 $pinIterations vueltas: ${sw.elapsedMilliseconds} ms');
      expect(sw.elapsed, lessThan(const Duration(seconds: 10)));
    });
  });
}
