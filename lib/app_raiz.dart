import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/database/caserito_database.dart';
import 'core/theme/caserito_theme.dart';
import 'data/datos_cargados.dart';
import 'data/tiendas.dart';
import 'features/acceso/domain/pin_verifier.dart';
import 'features/acceso/presentation/session_controller.dart';

/// Raíz de la app con sus dos tiendas. Cada tienda abre su propia base y
/// su propio "mundo" de datos (un ProviderScope nuevo): así lo de la
/// práctica nunca se cruza con la tienda real.
///
/// El PIN, la apariencia y el bloqueo viven siempre en la base REAL.
class CaseritoRoot extends StatefulWidget {
  const CaseritoRoot({
    super.key,
    required this.realDb,
    required this.realLoaded,
    required this.pin,
    required this.chosen,
    this.practiceDb,
    this.practiceLoaded,
    this.openPracticeDb,
    this.deletePracticeFiles,
  });

  final CaseritoDatabase realDb;
  final LoadedData? realLoaded;
  final PinVerifier pin;
  final bool chosen;

  /// Si la app se cerró en la práctica, ya viene abierta.
  final CaseritoDatabase? practiceDb;
  final LoadedData? practiceLoaded;

  /// Solo para pruebas: abrir y borrar la práctica sin archivos reales.
  final CaseritoDatabase Function()? openPracticeDb;
  final Future<void> Function()? deletePracticeFiles;

  @override
  State<CaseritoRoot> createState() => _CaseritoRootState();
}

class _CaseritoRootState extends State<CaseritoRoot> implements StoreSwitcher {
  late StoreKind _kind = widget.practiceDb == null
      ? StoreKind.real
      : StoreKind.practica;
  late CaseritoDatabase? _practiceDb = widget.practiceDb;
  late LoadedData? _realLoaded = widget.realLoaded;
  late LoadedData? _loaded = widget.practiceDb == null
      ? widget.realLoaded
      : widget.practiceLoaded;
  late bool _chosen = widget.chosen;
  bool _unlocked = false;
  bool _busy = false;
  int _generation = 0;

  CaseritoDatabase _openPractice() => _practiceDb ??=
      widget.openPracticeDb?.call() ??
      CaseritoDatabase.open(name: practiceDbName);

  Future<void> _deletePracticeFiles() async {
    final custom = widget.deletePracticeFiles;
    if (custom != null) return custom();
    final dir = await getApplicationSupportDirectory();
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final f = File(
        '${dir.path}${Platform.pathSeparator}$practiceDbName.sqlite$suffix',
      );
      if (await f.exists()) await f.delete();
    }
  }

  @override
  Future<void> open(StoreKind kind, {bool unlocked = false}) async {
    setState(() => _busy = true);
    try {
      final real = await loadAll(widget.realDb);
      final LoadedData? data;
      if (kind == StoreKind.practica) {
        data = await loadAll(_openPractice());
        await widget.realDb.putSetting(StoreKeys.mode, 'practica');
      } else {
        data = real;
        await widget.realDb.deleteSetting(StoreKeys.mode);
      }
      if (!mounted) return;
      setState(() {
        _kind = kind;
        _realLoaded = real;
        _loaded = data;
        // Solo sigue abierta si ya lo estaba: nunca se salta el PIN.
        _unlocked = unlocked;
        _generation++;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Future<void> choose(StoreKind kind, {bool unlocked = false}) async {
    await widget.realDb.putSetting(StoreKeys.chosen, '1');
    _chosen = true;
    await open(kind, unlocked: unlocked);
  }

  @override
  Future<void> resetPractice({bool unlocked = false}) async {
    setState(() => _busy = true);
    final db = _practiceDb;
    _practiceDb = null;
    await db?.close();
    await _deletePracticeFiles();
    await open(StoreKind.practica, unlocked: unlocked);
  }

  @override
  Widget build(BuildContext context) {
    if (_busy) return const _Loading();
    final practice = _kind == StoreKind.practica;
    return ProviderScope(
      key: ValueKey(_generation),
      overrides: [
        databaseProvider.overrideWithValue(
          practice ? _openPractice() : widget.realDb,
        ),
        loadedDataProvider.overrideWithValue(_loaded),
        realDatabaseProvider.overrideWithValue(widget.realDb),
        realLoadedDataProvider.overrideWithValue(_realLoaded),
        pinVerifierProvider.overrideWithValue(widget.pin),
        isPracticeProvider.overrideWithValue(practice),
        storeChosenProvider.overrideWithValue(_chosen),
        startUnlockedProvider.overrideWithValue(_unlocked),
        storeSwitcherProvider.overrideWithValue(this),
      ],
      child: const CaseritoApp(),
    );
  }
}

/// Mientras se abre la otra tienda (un instante).
class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: CaseritoTheme.light(),
    home: Scaffold(
      body: Center(
        child: Semantics(
          label: 'Abriendo la tienda',
          child: CircularProgressIndicator(),
        ),
      ),
    ),
  );
}
