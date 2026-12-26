import 'package:caserito/app.dart';
import 'package:caserito/app_raiz.dart';
import 'package:caserito/core/router/app_router.dart';
import 'package:caserito/features/ventas/presentation/venta_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:caserito/core/database/caserito_database.dart';
import 'package:caserito/core/theme/caserito_theme_extensions.dart';
import 'package:caserito/data/datos_cargados.dart';
import 'package:caserito/data/datos_practica.dart';
import 'package:caserito/data/tiendas.dart';
import 'package:caserito/features/acceso/domain/pin_verifier.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/inventario/data/productos_ejemplo.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Pin extends PinVerifier {
  @override
  bool get isConfigured => true;
  @override
  int get length => 4;
  @override
  bool get canChange => true;
  @override
  Future<bool> verify(String pin) async => pin == '2580';
}

/// Ids de productos guardados en una base.
Future<Set<String>> _productIds(CaseritoDatabase db) async => {
  for (final r in await db.select(db.productTypes).get()) r.id,
};

Future<void> _settle(WidgetTester t) async {
  // La base trabaja con futuros reales: se le da tiempo de verdad.
  for (var i = 0; i < 30; i++) {
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  test('la práctica trae casos para aprender', () {
    final now = DateTime(2026, 12, 11, 10);
    final items = buildPracticeInventory(now);
    expect(items.every(isExampleProduct), isTrue);
    final statuses = [
      for (final t in items)
        for (final p in t.presentations) p.statusAt(now),
    ];
    expect(statuses, contains(StockStatus.out));
    expect(statuses, contains(StockStatus.low));
    expect(statuses, contains(StockStatus.expiring));
    expect(buildPracticeEncargos(now), hasLength(3));
    expect(buildPracticePurchases(now), hasLength(2));
  });

  testWidgets('la práctica y la tienda real nunca se mezclan', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final real = CaseritoDatabase(NativeDatabase.memory());
    var practice = CaseritoDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await real.close();
      await practice.close();
    });

    await t.pumpWidget(
      CaseritoRoot(
        realDb: real,
        realLoaded: null,
        pin: _Pin(),
        chosen: false,
        openPracticeDb: () => practice,
        deletePracticeFiles: () async {
          practice = CaseritoDatabase(NativeDatabase.memory());
        },
      ),
    );
    await _settle(t);

    // Termina la entrada lenta de la tiendita.
    await t.pump(const Duration(seconds: 3));
    // PIN y luego la bienvenida.
    for (final d in '2580'.split('')) {
      await t.tap(find.bySemanticsLabel(d).first);
      await t.pump(const Duration(milliseconds: 50));
    }
    await _settle(t);
    expect(find.text('¿Cómo quieres empezar?'), findsOneWidget);
    // Se recuerda cuándo se usó, aunque Android cierre la app.
    expect(
      await t.runAsync(() => real.setting(SettingKeys.lastUse)),
      isNotNull,
    );

    await t.tap(find.text('Abrir la tienda de práctica'));
    await _settle(t);
    expect(find.text('Tienda de práctica'), findsOneWidget);
    expect(await t.runAsync(() => real.setting(StoreKeys.chosen)), '1');
    expect(await t.runAsync(() => real.setting(StoreKeys.mode)), 'practica');

    // Lo de la práctica está solo en su base.
    final inPractice = (await t.runAsync(() => _productIds(practice)))!;
    expect(inPractice, isNotEmpty);
    expect(inPractice.every((id) => id.startsWith(exampleIdPrefix)), isTrue);
    final salesInPractice = await t.runAsync(
      () => practice.select(practice.sales).get(),
    );
    expect(salesInPractice, isNotEmpty);
    final inReal = (await t.runAsync(() => _productIds(real)))!;
    expect(inReal.any((id) => id.startsWith(exampleIdPrefix)), isFalse);

    // Volver a la tienda real: sin franja y sin ejemplos.
    await t.tap(find.text('Ir a mi tienda'));
    await _settle(t);
    expect(find.text('Tienda de práctica'), findsNothing);
    expect(await t.runAsync(() => real.setting(StoreKeys.mode)), isNull);
    final afterBack = (await t.runAsync(() => _productIds(real)))!;
    expect(afterBack.any((id) => id.startsWith(exampleIdPrefix)), isFalse);
    // La sesión siguió abierta al cambiar (no pidió el PIN otra vez).
    expect(find.text('Ingresa tu PIN'), findsNothing);
    expect(
      (await t.runAsync(() => loadAll(real)))?.sales.any(
        (s) => s.lines.any((l) => l.product.id.startsWith(exampleIdPrefix)),
      ),
      isNot(true),
    );
  });

  testWidgets('en la práctica, la barra para cobrar se ve y se puede tocar', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = ProviderContainer(
      overrides: [
        isPracticeProvider.overrideWithValue(true),
        startUnlockedProvider.overrideWithValue(true),
      ],
    );
    addTearDown(c.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(container: c, child: const CaseritoApp()),
    );
    await t.pumpAndSettle();
    final catalog = c.read(saleCatalogProvider);
    c
        .read(saleControllerProvider.notifier)
        .add(catalog.firstWhere((p) => p.id == 'ej-pan-u'), 2);
    c.read(routerProvider).go('/vender');
    await t.pumpAndSettle();
    // La franja está arriba y la barra no queda tapada por la de abajo.
    expect(find.text('Tienda de práctica'), findsOneWidget);
    expect(find.text('Cobrar').hitTestable(), findsOneWidget);
    expect(find.textContaining('Modo desarrollo'), findsNothing);
  });

  testWidgets('bloqueada en la práctica, no se puede pasar a la tienda real', (
    t,
  ) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final real = CaseritoDatabase(NativeDatabase.memory());
    final practice = CaseritoDatabase(NativeDatabase.memory());
    addTearDown(() async {
      await real.close();
      await practice.close();
    });
    await t.pumpWidget(
      CaseritoRoot(
        realDb: real,
        realLoaded: null,
        pin: _Pin(),
        chosen: true,
        openPracticeDb: () => practice,
        deletePracticeFiles: () async {},
      ),
    );
    await _settle(t);
    for (final d in '2580'.split('')) {
      await t.tap(find.bySemanticsLabel(d).first);
      await t.pump(const Duration(milliseconds: 50));
    }
    await _settle(t);
    ProviderContainer container() =>
        ProviderScope.containerOf(t.element(find.byType(CaseritoApp)));

    // A la práctica, con la sesión abierta.
    await container()
        .read(storeSwitcherProvider)!
        .open(StoreKind.practica, unlocked: true);
    await _settle(t);
    expect(find.text('Ir a mi tienda'), findsOneWidget);

    // Se bloquea: la franja (y su botón) ya no están sobre el PIN.
    container().read(sessionProvider.notifier).lock();
    await _settle(t);
    expect(find.text('Ingresa tu PIN'), findsOneWidget);
    expect(find.text('Ir a mi tienda'), findsNothing);

    // Aunque algo intente cambiar de tienda estando bloqueada, la tienda
    // real abre BLOQUEADA y pide el PIN.
    await container().read(storeSwitcherProvider)!.open(StoreKind.real);
    await _settle(t);
    expect(container().read(isPracticeProvider), isFalse);
    expect(container().read(sessionProvider).unlocked, isFalse);
    expect(find.text('Ingresa tu PIN'), findsOneWidget);
  });
}
