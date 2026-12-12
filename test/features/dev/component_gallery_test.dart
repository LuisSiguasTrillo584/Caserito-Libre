import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/theme/caserito_theme.dart';
import 'package:caserito/features/dev/presentation/component_gallery_page.dart';

Future<void> _pumpGallery(WidgetTester t, Size size, ThemeData theme) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      child: MaterialApp(theme: theme, home: const ComponentGalleryPage()),
    ),
  );
  // La galería muestra un botón "Guardando" con indicador infinito, así que
  // no se usa pumpAndSettle: se avanzan unos cuadros fijos.
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  for (final (name, size) in [
    ('móvil', const Size(390, 844)),
    ('tablet', const Size(800, 1100)),
    ('escritorio', const Size(1440, 900)),
  ]) {
    for (final (themeName, theme) in [
      ('claro', CaseritoTheme.light()),
      ('oscuro', CaseritoTheme.dark()),
    ]) {
      testWidgets('galería sin desbordes en $name, tema $themeName', (t) async {
        await _pumpGallery(t, size, theme);
        expect(t.takeException(), isNull);
        expect(find.text('Galería de componentes'), findsOneWidget);
        expect(find.textContaining('ficticios'), findsOneWidget);
      });
    }
  }

  testWidgets('táctiles de 48 dp o más y contraste de texto (móvil)', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _pumpGallery(t, const Size(390, 844), CaseritoTheme.light());
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(t, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
