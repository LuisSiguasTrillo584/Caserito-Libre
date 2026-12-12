import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_raiz.dart';
import 'core/database/caserito_database.dart';
import 'core/theme/caserito_theme.dart';
import 'data/datos_cargados.dart';
import 'data/tiendas.dart';
import 'features/acceso/data/pin_seguro.dart';
import 'features/ajustes/presentation/acerca_page.dart' show creatorEmail;
import 'features/respaldos/data/respaldos_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Hay dos bases a propósito (tienda real y de práctica), cada una en su
  // propio archivo: no comparten conexión, así que el aviso no aplica.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  _registerFontLicenses();

  // Abre la tienda real (y la de práctica si se cerró ahí) y carga todo
  // antes de mostrar la app.
  final CaseritoDatabase db;
  final LoadedData? loaded;
  final DbPinVerifier pin;
  final bool chosen;
  CaseritoDatabase? practiceDb;
  LoadedData? practiceLoaded;
  try {
    db = CaseritoDatabase.open();
    loaded = await loadAll(db);
    pin = await DbPinVerifier.load(db);
    // Quien ya usaba la app antes de la bienvenida no la vuelve a ver.
    chosen =
        await db.setting(StoreKeys.chosen) == '1' ||
        (loaded != null && pin.isConfigured);
    if (await db.setting(StoreKeys.mode) == 'practica') {
      practiceDb = CaseritoDatabase.open(name: practiceDbName);
      practiceLoaded = await loadAll(practiceDb);
    }
  } catch (e, st) {
    debugPrint('Caserito: no se pudo abrir la base de datos: $e\n$st');
    runApp(const _DatabaseErrorApp());
    return;
  }

  // Copia automática del día de la tienda REAL (en segundo plano).
  if (loaded != null) unawaited(BackupService(db).autoBackupIfDue());

  runApp(
    CaseritoRoot(
      realDb: db,
      realLoaded: loaded,
      pin: pin,
      chosen: chosen,
      practiceDb: practiceDb,
      practiceLoaded: practiceLoaded,
    ),
  );
}

/// Si la base no abre, no se arranca con datos vacíos (podría hacer creer
/// que se perdió todo): se avisa y no se toca nada.
class _DatabaseErrorApp extends StatelessWidget {
  const _DatabaseErrorApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: CaseritoTheme.light(),
    home: const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Caserito no pudo abrir sus datos.\n\nTus datos no se borraron. '
            'Cierra la app y vuelve a abrirla. Si sigue igual, escribe a '
            '$creatorEmail.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20),
          ),
        ),
      ),
    ),
  );
}

/// Fuentes incluidas (todas SIL OFL 1.1) y su archivo de licencia.
const _fontLicenses = {
  'Atkinson Hyperlegible': 'OFL-AtkinsonHyperlegible.txt',
  'Plus Jakarta Sans': 'OFL-PlusJakartaSans.txt',
  'Inter': 'OFL-Inter.txt',
  'Manrope': 'OFL-Manrope.txt',
  'DM Sans': 'OFL-DMSans.txt',
  'Lexend': 'OFL-Lexend.txt',
  'Figtree': 'OFL-Figtree.txt',
  'Nunito Sans': 'OFL-NunitoSans.txt',
  'Source Sans 3': 'OFL-SourceSans3.txt',
  'IBM Plex Sans': 'OFL-IBMPlexSans.txt',
  'Playfair Display': 'OFL-PlayfairDisplay.txt',
};

/// Registra las licencias para que aparezcan en "Licencias de software".
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: file) in _fontLicenses.entries) {
      final text = await rootBundle.loadString('assets/fonts/licencias/$file');
      yield LicenseEntryWithLineBreaks([name], text);
    }
  });
}
