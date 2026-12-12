import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/theme/caserito_theme.dart';

void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();

  test('hay como máximo 10 tipografías', () {
    expect(CaseritoFont.values.length, lessThanOrEqualTo(10));
    final families = {
      for (final f in CaseritoFont.values) ...[f.body, f.display],
    };
    expect(families.length, lessThanOrEqualTo(10));
  });

  for (final f in CaseritoFont.values) {
    test('${f.label}: familias registradas en pubspec con su archivo', () {
      for (final family in {f.body, f.display}) {
        expect(
          pubspec.contains('family: $family'),
          isTrue,
          reason: '$family no está registrada en pubspec.yaml',
        );
      }
    });
  }

  test('cada fuente tiene su archivo de licencia OFL', () {
    final dir = Directory('assets/fonts/licencias');
    final licencias = dir.listSync().length;
    final archivos = Directory('assets/fonts')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.ttf'))
        .map((f) => f.uri.pathSegments.last.split('-').first)
        .toSet();
    expect(licencias, archivos.length);
  });

  test('fromName devuelve la recomendada si el nombre no existe', () {
    expect(CaseritoFont.fromName('inter'), CaseritoFont.inter);
    expect(CaseritoFont.fromName('no-existe'), CaseritoFont.caserito);
    expect(CaseritoFont.fromName(null), CaseritoFont.caserito);
  });

  test('el tema usa la tipografía elegida', () {
    final theme = CaseritoTheme.light(CaseritoFont.lexend);
    expect(theme.textTheme.bodyLarge?.fontFamily, 'Lexend');
    expect(theme.textTheme.headlineMedium?.fontFamily, 'Lexend');
    final def = CaseritoTheme.light();
    expect(def.textTheme.bodyLarge?.fontFamily, 'AtkinsonHyperlegible');
    expect(def.textTheme.headlineMedium?.fontFamily, 'PlusJakartaSans');
  });
}
