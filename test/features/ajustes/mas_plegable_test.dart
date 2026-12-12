import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/theme/caserito_theme.dart';
import 'package:caserito/features/ajustes/presentation/appearance_controller.dart';
import 'package:caserito/features/ajustes/presentation/mas_page.dart';

void main() {
  Future<ProviderContainer> pump(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: CaseritoTheme.light(),
          home: const Scaffold(body: MasPage()),
        ),
      ),
    );
    await t.pumpAndSettle();
    return c;
  }

  Finder pregunta(String title) => find.bySemanticsLabel(RegExp('^$title: '));

  testWidgets('las opciones empiezan plegadas y se abre una a la vez', (
    t,
  ) async {
    await pump(t);
    // Cerradas: se ve lo elegido, no los controles.
    expect(find.text('Oscuro'), findsNothing);
    expect(find.byType(Slider), findsNothing);

    await t.tap(pregunta('Tema'));
    await t.pumpAndSettle();
    expect(find.text('Oscuro'), findsOneWidget);

    // Abrir otra cierra la anterior.
    await t.tap(pregunta('Tamaño de letra'));
    await t.pumpAndSettle();
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Oscuro'), findsNothing);

    // Tocar la abierta la cierra.
    await t.tap(pregunta('Tamaño de letra'));
    await t.pumpAndSettle();
    expect(find.byType(Slider), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('el deslizador elige el tamaño dentro del rango seguro', (
    t,
  ) async {
    final c = await pump(t);
    await t.tap(pregunta('Tamaño de letra'));
    await t.pumpAndSettle();
    final slider = find.byType(Slider);
    // Todo a la derecha: amplia (el máximo permitido).
    await t.drag(slider, const Offset(400, 0));
    await t.pumpAndSettle();
    expect(c.read(appearanceProvider).textSize, TextSize.amplia);
    // Todo a la izquierda: compacta (el mínimo permitido).
    await t.drag(slider, const Offset(-400, 0));
    await t.pumpAndSettle();
    expect(c.read(appearanceProvider).textSize, TextSize.compacta);
    expect(TextSize.compacta.factor, greaterThanOrEqualTo(0.9));
    expect(TextSize.amplia.factor, lessThanOrEqualTo(1.15));
  });
}
