import 'dart:io';

import 'package:caserito/app.dart';
import 'package:caserito/core/router/app_router.dart';
import 'package:caserito/data/tiendas.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/encargos/presentation/encargos_controller.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _pedido =
    'Buenas seño, me manda 2 kilos de arroz, 10 panes, 1 leche y 1 aceite '
    'capri porfa, y un foco, va mi hijito';

String? _clip;

Future<ProviderContainer> _open(
  WidgetTester t, {
  String? copied,
  double text = 1,
  Size size = const Size(390, 844),
}) async {
  _clip = copied;
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'Clipboard.getData') {
        return _clip == null ? null : {'text': _clip};
      }
      if (call.method == 'Clipboard.setData') {
        _clip = (call.arguments as Map)['text'] as String;
      }
      return null;
    },
  );
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final c = ProviderContainer(
    overrides: [
      isPracticeProvider.overrideWithValue(true),
      startUnlockedProvider.overrideWithValue(true),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 25, 10)),
    ],
  );
  addTearDown(c.dispose);
  // En la práctica quedan 8 panes y 1 aceite Capri.
  c.read(inventoryProvider.notifier)
    ..adjustStock('ej-pan-u', 40)
    ..adjustStock('ej-aceite-capri-900', -1);
  await t.pumpWidget(
    UncontrolledProviderScope(container: c, child: const CaseritoApp()),
  );
  await t.pumpAndSettle();
  c.read(routerProvider).go('/encargos');
  await t.pumpAndSettle();
  return c;
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await Scrollable.ensureVisible(t.element(f.first), alignment: 0.3);
  await t.pumpAndSettle();
  await t.tap(f.first);
  await t.pumpAndSettle();
}

/// Nada se corta ni se monta.
void _noError(WidgetTester t) {
  final e = t.takeException();
  expect(e, isNull);
}

/// Con las letras de verdad: las de relleno son mucho más anchas.
Future<void> _loadFonts() async {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final families = <String, List<String>>{};
  String? current;
  for (final line in pubspec.split('\n')) {
    final f = RegExp(r'^\s*- family:\s*(\S+)').firstMatch(line);
    if (f != null) current = f.group(1);
    final a = RegExp(r'^\s*- asset:\s*(assets/fonts/\S+)').firstMatch(line);
    if (a != null && current != null) {
      (families[current] ??= []).add(a.group(1)!);
    }
  }
  for (final e in families.entries) {
    final loader = FontLoader(e.key);
    for (final path in e.value) {
      loader.addFont(
        Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
      );
    }
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final (name, text, size) in [
    ('celular', 1.0, const Size(390, 844)),
    ('letra grande', 1.5, const Size(360, 740)),
    ('computadora', 1.0, const Size(1280, 800)),
  ]) {
    testWidgets('del mensaje al pedido guardado ($name)', (t) async {
      final c = await _open(t, copied: _pedido, text: text, size: size);
      final before = c.read(encargosProvider).length;
      await _tap(t, find.text('Pegar un pedido'));
      _noError(t);

      // Ya entendió arroz y pan; faltan leche, aceite y foco.
      expect(find.text('Pedido nuevo'), findsOneWidget);
      expect(find.text('S/ 12.00'), findsOneWidget);
      expect(find.text('Decide los 3 que faltan'), findsOneWidget);
      await t.tap(find.text('Decide los 3 que faltan'));
      await t.pumpAndSettle();
      expect(find.text('Tu respuesta'), findsNothing);

      await _tap(t, find.text('Leche Gloria evaporada'));
      expect(find.text('No hay Aceite Capri. ¿Le ofreces otro?'), findsOne);
      await _tap(t, find.text('Aceite Cocinero'));
      await _tap(t, find.text('No va esta vez'));
      expect(find.text('S/ 25.70'), findsOneWidget);
      _noError(t);

      await t.tap(find.text('Preparar la respuesta'));
      await t.pumpAndSettle();
      // Sin nombre ni permiso no guarda, y lo explica.
      await t.tap(find.text('Enviar y guardar'));
      await t.pumpAndSettle();
      expect(find.textContaining('Escribe quién lo encarga.'), findsOneWidget);
      expect(c.read(encargosProvider), hasLength(before));

      await _tap(t, find.byType(TextField));
      await t.enterText(find.byType(TextField), 'Marta');
      await t.pumpAndSettle();
      await _tap(t, find.byType(Checkbox));
      _noError(t);
      await t.tap(find.text('Enviar y guardar'));
      await t.pumpAndSettle();

      final e = c.read(encargosProvider).last;
      expect(e.customerName, 'Marta');
      expect(e.items.map((i) => i.presentationId), [
        'ej-arroz-granel-kg',
        'ej-pan-u',
        'ej-leche-gloria-400',
        'ej-aceite-cocinero-1',
      ]);
      expect(e.note, 'Falta que confirme: Aceite Cocinero');
      expect(e.consentAt, isNotNull);
      expect(_clip, startsWith('Hola Marta, tu pedido suma *S/ 25.70*:'));
      expect(_clip, contains('Sin eso sería S/ 16.20.'));
      expect(_clip, contains('Hoy no tengo: un foco.'));

      // Se puede deshacer.
      await t.tap(find.text('Deshacer'));
      await t.pumpAndSettle();
      expect(c.read(encargosProvider), hasLength(before));
      _noError(t);
    });
  }

  testWidgets('cambiar la cantidad, sacar de la bolsa y volver atrás', (
    t,
  ) async {
    await _open(t, copied: '2 kg de arroz, 10 panes');
    await _tap(t, find.text('Pegar un pedido'));
    await _tap(t, find.textContaining('Pan francés'));
    await t.enterText(find.byType(TextField), '5');
    await t.pumpAndSettle();
    await t.tap(find.text('Listo'));
    await t.pumpAndSettle();
    expect(find.text('S/ 10.50'), findsOneWidget);

    await _tap(t, find.textContaining('Pan francés'));
    await t.tap(find.text('Sacar de la bolsa'));
    await t.pumpAndSettle();
    expect(find.text('No van esta vez'), findsOneWidget);
    await _tap(t, find.text('Deshacer'));
    expect(find.text('S/ 12.00'), findsOneWidget);

    // Atrás desde la respuesta vuelve a la bolsa, sin perder nada.
    await t.tap(find.text('Preparar la respuesta'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Pedido nuevo'), findsOneWidget);
    expect(find.text('S/ 12.00'), findsOneWidget);
  });

  testWidgets('sin nada copiado se puede escribir; si no entiende, avisa', (
    t,
  ) async {
    await _open(t);
    await _tap(t, find.text('Pegar un pedido'));
    await t.enterText(find.byType(TextField), 'hola buenas tardes');
    await t.tap(find.text('Leer el pedido'));
    await t.pumpAndSettle();
    expect(find.textContaining('No encontré productos'), findsOneWidget);
    await t.enterText(find.byType(TextField), '3 panes');
    await t.tap(find.text('Leer el pedido'));
    await t.pumpAndSettle();
    expect(find.text('Pedido nuevo'), findsOneWidget);
  });

  for (final text in [1.0, 2.0]) {
    testWidgets('comparte lo que hay hoy, sin lo agotado ($text)', (t) async {
      await _open(t, text: text);
      await _tap(t, find.text('Ver lo que hay hoy'));
      _noError(t);
      await t.tap(find.text('Compartir la lista'));
      await t.pumpAndSettle();
      expect(_clip, startsWith('*Hoy en la bodega*\nViernes 25 de diciembre'));
      expect(_clip, contains('• Arroz extra: S/ 4.50 el kg'));
      expect(_clip, isNot(contains('Capri')));
      expect(_clip, isNot(contains('Inca Kola')));

      await _tap(t, find.text('Bebidas'));
      await _tap(t, find.byType(Switch));
      await t.tap(find.text('Compartir la lista'));
      await t.pumpAndSettle();
      expect(_clip, contains('• Inca Kola 500 ml'));
      expect(_clip, isNot(contains('S/')));
      _noError(t);
    });
  }
}
