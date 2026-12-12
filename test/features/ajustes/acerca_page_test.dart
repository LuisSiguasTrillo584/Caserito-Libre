import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:caserito/core/theme/caserito_theme.dart';
import 'package:caserito/features/ajustes/data/autoria.dart';
import 'package:caserito/features/ajustes/presentation/acerca_page.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Caserito',
      packageName: 'pe.caserito.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: CaseritoTheme.light(), home: const AcercaPage()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('muestra versión, creador, correo y licencias', (tester) async {
    await pump(tester, const Size(360, 800));
    expect(find.text('Caserito'), findsOneWidget);
    expect(find.text('Versión 1.0.0 (1)'), findsOneWidget);
    expect(find.text('Desarrollado por'), findsOneWidget);
    expect(find.text(creatorName), findsOneWidget);
    expect(find.text(creatorTitle), findsOneWidget);
    expect(find.text(creatorEmail), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Licencias'), 100);
    expect(find.text('Licencias'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no se desborda en pantallas grandes ni pequeñas', (
    tester,
  ) async {
    await pump(tester, const Size(1440, 900));
    expect(tester.takeException(), isNull);
    // Contenido limitado a 440 px de ancho.
    // (el correo se achica si no cabe: se mide su botón, no el texto).
    final emailBox = find
        .ancestor(of: find.text(creatorEmail), matching: find.byType(Material))
        .first;
    expect(tester.getSize(emailBox).width, lessThan(441));
    await pump(tester, const Size(320, 568));
    final e = tester.takeException();
    expect(e, isNull);
  });

  testWidgets('muestra los derechos de autor y, oculta, la huella', (
    tester,
  ) async {
    await pump(tester, const Size(360, 800));
    await tester.scrollUntilVisible(find.text(copyrightNotice), 100);
    expect(find.text(copyrightNotice), findsOneWidget);
    // La huella no se ve a simple vista…
    expect(find.textContaining('Huella'), findsNothing);
    // …pero aparece al mantener presionada la versión.
    await tester.scrollUntilVisible(find.text('Versión 1.0.0 (1)'), -100);
    await tester.longPress(find.text('Versión 1.0.0 (1)'));
    await tester.pump();
    expect(find.text('Huella de autoría: 7A29-9195-666A-3CEA'), findsOneWidget);
  });

  test('la huella de autoría no cambia', () {
    expect(
      authorshipFingerprint,
      'CASERITO-AUTORIA|Luis Enrique Siguas Trillo|2026-12-03|7A299195666A3CEA',
    );
  });
}
