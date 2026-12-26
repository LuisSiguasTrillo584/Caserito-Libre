import 'dart:convert';
import 'dart:io';

import 'package:caserito/app.dart';
import 'package:caserito/core/router/app_router.dart';
import 'package:caserito/data/datos_practica.dart';
import 'package:caserito/data/tiendas.dart';
import 'package:caserito/features/encargos/domain/cambios_lista.dart';
import 'package:caserito/features/encargos/domain/lista_hoy_choice.dart';
import 'package:caserito/features/encargos/domain/lista_web.dart';
import 'package:caserito/features/encargos/domain/mensajes_pedido.dart';
import 'package:caserito/features/encargos/presentation/lista_web_controller.dart';
import 'package:caserito/features/encargos/presentation/widgets/cartel_qr.dart';
import 'package:caserito/features/encargos/presentation/widgets/lista_hoy_card.dart';
import 'package:caserito/features/inventario/presentation/inventario_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _base = 'https://lista.test';

/// Llave de prueba (32 veces el 7): no se usa en ningún lado.
final _seed = base64Encode(List.filled(32, 7));

Map<String, dynamic> _body(Uri uri) {
  final d = uri.fragment.split('.')[1];
  return jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(d))))
      as Map<String, dynamic>;
}

void main() {
  test('números de WhatsApp', () {
    expect(whatsappNumber('987 654 321'), '51987654321');
    expect(whatsappNumber('+51 987-654-321'), '51987654321');
    expect(whatsappNumber(''), '');
    expect(whatsappNumber('98765'), isNull);
    expect(whatsappNumber('hola'), isNull);
  });

  test('cada firma es más nueva que la anterior', () {
    final now = DateTime(2026, 12, 25);
    final ms = now.millisecondsSinceEpoch;
    ListaWeb w(int at) => ListaWeb(seed: _seed, name: 'x', signedAt: at);
    expect(nextSignedAt(w(0), now), ms);
    expect(nextSignedAt(w(ms), now), ms + 1);
    expect(nextSignedAt(w(ms + 5000), now), ms + 5001);
    // El reloj estuvo muy adelantado: no se queda trabado.
    expect(nextSignedAt(w(ms + 9 * 86400000), now), ms);
  });

  test('se guarda y se lee igual; lo dañado no rompe la app', () {
    final w = ListaWeb(seed: _seed, name: 'Rosa', phone: '51', signedAt: 3);
    expect(ListaWeb.fromJson(w.toJson())!.toJson(), w.toJson());
    for (final bad in [null, '', '{}', '[]', '{"llave":"AA==","nombre":"x"}']) {
      expect(ListaWeb.fromJson(bad), isNull);
    }
    expect(ListaWeb.newSeed(), isNot(ListaWeb.newSeed()));
  });

  test('lleva solo lo que se publica, nunca la llave', () async {
    final sections = todaySections(buildPracticeInventory(DateTime(2026)));
    final w = ListaWeb(seed: _seed, name: 'Bodega\nde Rosa');
    final uri = await publishUri(
      _base,
      w,
      sections: sections,
      withPrices: false,
      signedAt: 5,
    );
    final d = _body(uri);
    expect(d.keys, ['v', 't', 'n', 'w', 'p']);
    expect(d['n'], 'Bodega de Rosa');
    expect((d['p'] as List).every((p) => (p as List)[4] == null), isTrue);
    expect(uri.toString(), isNot(contains(_seed.replaceAll('=', ''))));
    expect(redirectPage(uri), contains(uri.toString()));
    // Para la prueba cruzada con el servidor (lista_web/prueba).
    final out = Platform.environment['CASERITO_MUESTRA'];
    if (out != null) {
      final full = await publishUri(
        _base,
        w,
        sections: sections,
        withPrices: true,
        signedAt: DateTime.now().millisecondsSinceEpoch,
      );
      File(out).writeAsStringSync(
        jsonEncode({'id': await listaWebId(w), 'uri': full.toString()}),
      );
    }
  });

  Future<(ProviderContainer, List<Uri>)> open(
    WidgetTester t, {
    bool practice = false,
    double text = 1,
    String server = _base,
  }) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final opened = <Uri>[];
    final c = ProviderContainer(
      overrides: [
        startUnlockedProvider.overrideWithValue(true),
        isPracticeProvider.overrideWithValue(practice),
        defaultServerProvider.overrideWithValue(server),
        openInBrowserProvider.overrideWithValue((u) async {
          opened.add(u);
          return true;
        }),
      ],
    );
    addTearDown(c.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(container: c, child: const CaseritoApp()),
    );
    await t.pumpAndSettle();
    c.read(routerProvider).go('/encargos/lista-hoy');
    await t.pumpAndSettle();
    return (c, opened);
  }

  testWidgets('publicar, ver el enlace y quitarla', (t) async {
    final (c, opened) = await open(t);
    await t.tap(find.text('Actualizar mi lista'));
    await t.pumpAndSettle();
    await t.tap(find.text('Publicar mi lista'));
    await t.pumpAndSettle();
    expect(find.text('Escribe el nombre de tu bodega.'), findsOneWidget);
    expect(opened, isEmpty);

    await t.enterText(find.byType(TextField).first, 'La bodega de Rosa');
    await t.enterText(find.byType(TextField).last, '123');
    await t.tap(find.text('Publicar mi lista'));
    await t.pumpAndSettle();
    expect(find.textContaining('Revisa el número'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, '987 654 321');
    await t.tap(find.text('Publicar mi lista'));
    await t.pumpAndSettle();
    expect(opened, hasLength(1));
    expect(_body(opened.single)['w'], '51987654321');
    expect(find.text('Tu enlace'), findsOneWidget);
    final link = await c.read(listaWebLinkProvider.future);
    expect(link, matches(RegExp(r'^https://lista\.test/b/[0-9a-z]{12}$')));

    // La segunda vez va directo.
    await t.tap(find.text('Actualizar mi lista'));
    await t.pumpAndSettle();
    expect(opened, hasLength(2));

    await Scrollable.ensureVisible(
      t.element(find.text('Quitar de internet')),
      alignment: 0.3,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Quitar de internet'));
    await t.pumpAndSettle();
    await t.tap(find.text('Quitar'));
    await t.pumpAndSettle();
    expect(_body(opened.last)['quitar'], isTrue);
    expect(find.text('Tu enlace'), findsNothing);
    // El enlace será el mismo si vuelve a publicar.
    expect(await c.read(listaWebLinkProvider.future), link);
    expect(t.takeException(), isNull);
  });

  testWidgets('en la práctica no se publica nada', (t) async {
    await open(t, practice: true);
    expect(find.text('Actualizar mi lista'), findsNothing);
    expect(find.text('Tener mi propio enlace'), findsNothing);
    expect(find.text('Compartir la lista'), findsOneWidget);
  });

  test('direcciones de servidor', () {
    const ok = 'https://caserito-lista.rosa.workers.dev';
    for (final t in [
      ok,
      ' $ok/ ',
      'caserito-lista.rosa.workers.dev',
      '$ok/b/abc?x=1#y',
      'HTTPS://Caserito-Lista.rosa.workers.dev',
    ]) {
      expect(serverAddress(t), ok, reason: t);
    }
    for (final t in [
      '',
      'hola',
      'http://a.pe',
      'https://u:c@a.pe',
      'https://a.pe:8443',
      'javascript:alert(1)',
      'https://a b.pe',
    ]) {
      expect(serverAddress(t), isNull, reason: t);
    }
  });

  testWidgets('mudarse a su propia página conserva el código del enlace', (
    t,
  ) async {
    final (c, opened) = await open(t, text: 1.5);
    final web = c.read(listaWebProvider.notifier);
    web.configure(name: 'Rosa', phone: '');
    await t.pumpAndSettle();
    await t.tap(find.text('Actualizar mi lista'));
    await t.pumpAndSettle();
    final before = await c.read(listaWebLinkProvider.future);

    Future<void> tap(String text) async {
      await Scrollable.ensureVisible(
        t.element(find.text(text)),
        alignment: 0.3,
      );
      await t.pumpAndSettle();
      await t.tap(find.text(text));
      await t.pumpAndSettle();
    }

    await tap('Usar mi propia página');
    expect(find.text('Tu propia página'), findsOneWidget);
    expect(find.text(before!.split('/').last), findsOneWidget);
    await tap('Instalar mi página');
    expect(opened.last.host, 'deploy.workers.cloudflare.com');

    await t.enterText(find.byType(TextField), 'no es');
    await tap('Usar esta dirección');
    expect(find.textContaining('termina en workers.dev'), findsWidgets);
    await t.enterText(find.byType(TextField), 'lista.rosa.workers.dev/');
    await tap('Usar esta dirección');

    // De vuelta en la lista: publicar en la nueva y avisar en la anterior.
    await t.tap(find.text('Actualizar mi lista'));
    await t.pumpAndSettle();
    expect(opened.last.host, 'lista.rosa.workers.dev');
    expect(
      await c.read(listaWebLinkProvider.future),
      before.replaceFirst(_base, 'https://lista.rosa.workers.dev'),
    );
    await tap('Avisar mi cambio');
    expect(opened.last.toString(), startsWith(_base));
    expect(_body(opened.last)['mudada'], 'https://lista.rosa.workers.dev');
    expect(find.text('Avisar mi cambio'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('la versión pública no trae servidor y ofrece la guía', (
    t,
  ) async {
    await open(t, server: '');
    expect(find.text('Actualizar mi lista'), findsNothing);
    expect(find.text('Compartir la lista'), findsOneWidget);
    await t.tap(find.text('Tener mi propio enlace'));
    await t.pumpAndSettle();
    expect(find.text('Tu propia página'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'lista.rosa.workers.dev');
    await Scrollable.ensureVisible(
      t.element(find.text('Usar esta dirección')),
      alignment: 0.3,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Usar esta dirección'));
    await t.pumpAndSettle();
    expect(find.text('Actualizar mi lista'), findsOneWidget);
  });

  test('la última vez, con palabras', () {
    final now = DateTime(2026, 12, 26, 9);
    expect(
      lastUpdateText(DateTime(2026, 12, 26, 8, 5), now),
      'hoy, 8:05\u00A0a.\u00A0m.',
    );
    expect(
      lastUpdateText(DateTime(2026, 12, 25, 23, 50), now),
      'ayer, 11:50\u00A0p.\u00A0m.',
    );
    expect(
      lastUpdateText(DateTime(2026, 12, 21, 10), now),
      'el lunes 21 de diciembre',
    );
  });

  test('recuerda las secciones elegidas; lo dañado no rompe', () {
    const c = TodayListChoice(hidden: {'Bebidas'}, prices: false);
    final back = TodayListChoice.fromJson(c.toJson())!;
    expect(back.hidden, {'Bebidas'});
    expect(back.prices, isFalse);
    expect(
      TodayListChoice.fromJson(const TodayListChoice().toJson())!.hidden,
      isNull,
    );
    for (final bad in [null, '', '[]', '{"ocultas":3}']) {
      expect(TodayListChoice.fromJson(bad), isNull);
    }
  });

  for (final text in [1.0, 1.5]) {
    testWidgets('en Más, arriba, siempre se encuentra ($text)', (t) async {
      final (c, _) = await open(t, text: text);
      c.read(routerProvider).go('/mas');
      await t.pumpAndSettle();
      // Se ve sin deslizar.
      final button = find.text('Compartir lo que hay hoy');
      expect(button.hitTestable(), findsOneWidget);

      final web = c.read(listaWebProvider.notifier)
        ..configure(name: 'Rosa', phone: '');
      await web.publish(
        todaySections(buildPracticeInventory(DateTime.now())),
        withPrices: true,
      );
      await t.pumpAndSettle();
      expect(find.textContaining('Última vez: hoy'), findsOneWidget);
      await t.tap(find.text('Actualizar mi lista'));
      await t.pumpAndSettle();
      expect(find.text('Compartir como texto'), findsOneWidget);
      // Al volver, sigue en Más.
      await t.tap(find.byTooltip('Volver'));
      await t.pumpAndSettle();
      expect(find.textContaining('Última vez: hoy'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  test('cuenta lo que cambió desde la última lista', () {
    final all = todaySections(buildPracticeInventory(DateTime(2026)));
    final list = chosenSections(all, null);
    final sent = <String, int?>{
      for (final (_, items) in list)
        for (final (_, p) in items) p.id: p.priceCents,
    };
    expect(ListChanges.between(sent, list).isEmpty, isTrue);

    final ids = sent.keys.toList();
    sent[ids[0]] = sent[ids[0]]! + 10;
    sent[ids[1]] = sent[ids[1]]! + 10;
    sent.remove(ids[2]);
    sent['ya-no-esta'] = 100;
    final c = ListChanges.between(sent, list);
    expect((c.prices, c.gone, c.added), (2, 1, 1));
    expect(c.text, 'Cambiaron 2 precios, ya no va 1 producto y hay 1 nuevo.');
    // Publicada sin precios: cambiar un precio no la vuelve vieja.
    expect(
      ListChanges.between({for (final id in ids) id: null}, list).isEmpty,
      isTrue,
    );
    expect(const ListChanges(gone: 2).text, 'Ya no van 2 productos.');
  });

  testWidgets('avisa si un precio cambió y el aviso se va al actualizar', (
    t,
  ) async {
    final (c, opened) = await open(t);
    c.read(listaWebProvider.notifier).configure(name: 'Rosa', phone: '');
    await t.pumpAndSettle();
    await t.tap(find.text('Actualizar mi lista'));
    await t.pumpAndSettle();
    c.read(routerProvider).go('/mas');
    await t.pumpAndSettle();
    expect(find.textContaining('precio'), findsNothing);

    final type = c
        .read(inventoryProvider)
        .firstWhere((x) => x.category == 'Panadería');
    final p = type.presentations.first;
    c
        .read(inventoryProvider.notifier)
        .upsert(
          type.copyWith(
            presentations: [
              p.copyWith(priceCents: p.priceCents + 5),
              ...type.presentations.skip(1),
            ],
          ),
        );
    await t.pumpAndSettle();
    expect(find.textContaining('Cambió 1 precio.'), findsOneWidget);
    await t.tap(find.text('Actualizar mi lista'));
    await t.pumpAndSettle();
    await t.tap(find.text('Actualizar mi lista'));
    await t.pumpAndSettle();
    expect(opened, hasLength(2));
    await t.tap(find.byTooltip('Volver'));
    await t.pumpAndSettle();
    expect(find.textContaining('Cambió'), findsNothing);
  });

  testWidgets('el cartel se arma con el enlace, y solo si está publicada', (
    t,
  ) async {
    final (c, _) = await open(t, text: 1.5);
    c.read(routerProvider).go('/encargos/cartel');
    await t.pumpAndSettle();
    expect(find.text('Primero publica tu lista'), findsOneWidget);
    final web = c.read(listaWebProvider.notifier)
      ..configure(
        name: 'Minimarket y Bodega Santísima Virgen de la Candelaria',
        phone: '',
      );
    await web.publish(
      todaySections(buildPracticeInventory(DateTime(2026))),
      withPrices: true,
    );
    await t.pumpAndSettle();
    final painter = t
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<CartelPainter>()
        .single;
    expect(painter.link, await c.read(listaWebLinkProvider.future));
    expect(t.takeException(), isNull);
  });
}
