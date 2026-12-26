import 'dart:io';

import 'package:caserito/core/theme/caserito_theme.dart';
import 'package:caserito/features/acceso/domain/pin_verifier.dart';
import 'package:caserito/features/acceso/presentation/acceso_page.dart';
import 'package:caserito/features/acceso/presentation/session_controller.dart';
import 'package:caserito/features/legal/textos_legales.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Primer uso, sin PIN: se puede crear uno.
class _FirstUse extends PinVerifier {
  String? saved;

  @override
  bool get isConfigured => saved != null;

  @override
  int get length => 4;

  @override
  bool get canChange => true;

  @override
  Future<bool> verify(String pin) async => pin == saved;

  @override
  Future<void> setPin(String pin) async => saved = pin;

  @override
  Future<String> createRescueCode() async => 'KD7M-R4PX';
}

Future<void> _type(WidgetTester t, String pin) async {
  for (final d in pin.split('')) {
    await t.ensureVisible(find.text(d).last);
    await t.tap(find.text(d).last, warnIfMissed: false);
    await t.pump();
  }
  await t.pumpAndSettle();
}

void main() {
  late _FirstUse verifier;

  Future<void> pumpAccess(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    verifier = _FirstUse();
    await t.pumpWidget(
      ProviderScope(
        overrides: [pinVerifierProvider.overrideWithValue(verifier)],
        child: MaterialApp(
          theme: CaseritoTheme.light(),
          home: const AccesoPage(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('sin aceptar los términos no se puede crear el PIN', (t) async {
    await pumpAccess(t);
    expect(find.text('Crea tu PIN'), findsOneWidget);
    await _type(t, '2580');
    // El teclado no respondió: sigue pidiendo crear el PIN.
    expect(find.text('Repite tu PIN'), findsNothing);
    expect(verifier.saved, isNull);
  });

  testWidgets('al aceptar se crea el PIN normalmente', (t) async {
    await pumpAccess(t);
    await t.tap(find.byType(Checkbox));
    await t.pumpAndSettle();
    await _type(t, '2580');
    expect(find.text('Repite tu PIN'), findsOneWidget);
    await _type(t, '2580');
    expect(verifier.saved, '2580');
    // Luego se muestra el código de rescate para anotarlo.
    expect(find.text('KD7M-R4PX'), findsOneWidget);
  });

  testWidgets('los términos y la privacidad se pueden leer antes', (t) async {
    await pumpAccess(t);
    await t.tap(find.text('Leer términos'));
    await t.pumpAndSettle();
    expect(find.text(termsOfUse.title), findsOneWidget);
    await t.tap(find.byTooltip('Cerrar'));
    await t.pumpAndSettle();
    await t.tap(find.text('Leer privacidad'));
    await t.pumpAndSettle();
    expect(find.text(privacyNotice.title), findsOneWidget);
  });

  // Celular muy angosto, celular común y escritorio: nada se sale del borde.
  for (final size in const [Size(300, 600), Size(412, 915), Size(1440, 900)]) {
    testWidgets('primer uso sin desbordes en $size', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        ProviderScope(
          overrides: [pinVerifierProvider.overrideWithValue(_FirstUse())],
          child: MaterialApp(
            theme: CaseritoTheme.light(),
            home: const AccesoPage(),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });
  }

  // El aviso dice que la app no envía datos por internet. Si alguien agrega
  // el permiso de internet a la versión final, este test obliga a revisar
  // el aviso de privacidad antes de publicar.
  test('la versión final no pide permiso de internet', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, isNot(contains('android.permission.INTERNET')));
    final notice = [
      privacyNotice.intro,
      for (final s in privacyNotice.sections) ...s.paragraphs,
    ].join(' ');
    expect(notice, contains('no se conecta a internet'));
    // Lo único que se puede publicar, dicho con claridad.
    expect(notice, contains('Tu lista en internet (opcional)'));
    expect(notice, contains('Tus clientes, ventas, fiados y caja nunca se'));
  });
}
