import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/caserito_database.dart';
import '../../../data/datos_cargados.dart';
import '../domain/formato_respaldo.dart';

const lastBackupKey = 'respaldo.ultimo';

/// Ajustes que pertenecen al EQUIPO y no a los datos de la tienda: al
/// restaurar se conservan los del equipo actual y se ignoran los del
/// respaldo. Por ahora no hay ninguno, pero se deja el
/// mecanismo por si hace falta más adelante.
const deviceBoundSettingKeys = <String>[];

String _sep = Platform.pathSeparator;

String _stamp(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'
    '-${d.hour.toString().padLeft(2, '0')}${d.minute.toString().padLeft(2, '0')}';

/// Copia automática guardada en el equipo.
class AutoBackup {
  const AutoBackup(this.file, this.date);
  final File file;
  final DateTime date;
}

/// Respaldos de la base de datos.
///
/// - Respaldo a archivo (.caserito): cifrado con una clave que elige la dueña;
///   para guardarlo fuera del equipo (USB, Drive, WhatsApp).
/// - Copias automáticas: una por día, en la carpeta privada de la app (las
///   7 más recientes). Protegen si algo se daña, no si se pierde el equipo.
class BackupService {
  BackupService(this.db, {Future<Directory> Function()? baseDir})
    : _baseDir = baseDir ?? getApplicationSupportDirectory;

  final CaseritoDatabase db;
  final Future<Directory> Function() _baseDir;

  static const keepAuto = 7;

  Future<String> dbFilePath() async =>
      '${(await _baseDir()).path}${_sep}caserito.sqlite';

  Future<Directory> _autoDir() async {
    final d = Directory('${(await _baseDir()).path}${_sep}respaldos_auto');
    await d.create(recursive: true);
    return d;
  }

  /// Copia exacta y consistente de la base en este momento.
  Future<Uint8List> snapshot() async {
    final tmp = await getTemporaryDirectory().catchError(
      (_) => Directory.systemTemp,
    );
    final file = File(
      '${tmp.path}${_sep}caserito-copia-${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
    try {
      await _vacuumInto(file.path);
      return await file.readAsBytes();
    } finally {
      if (await file.exists()) await file.delete();
    }
  }

  Future<void> _vacuumInto(String path) async {
    final escaped = path.replaceAll("'", "''");
    await db.customStatement("VACUUM INTO '$escaped'");
  }

  /// Respaldo cifrado listo para guardar o compartir.
  Future<({Uint8List bytes, String name})> createEncrypted(
    String password, {
    int iterations = backupIterations,
  }) async {
    final plain = await snapshot();
    final bytes = await encryptBackup(plain, password, iterations: iterations);
    final now = DateTime.now();
    await db.putSetting(lastBackupKey, now.toIso8601String());
    return (bytes: bytes, name: 'Caserito-respaldo-${_stamp(now)}.caserito');
  }

  Future<DateTime?> lastBackup() async {
    final s = await db.setting(lastBackupKey);
    return s == null ? null : DateTime.tryParse(s);
  }

  /// Crea la copia automática del día si falta y deja solo las 7 últimas.
  Future<void> autoBackupIfDue() async {
    try {
      if (await db.setting(SettingKeys.initialized) != '1') return;
      final dir = await _autoDir();
      final now = DateTime.now();
      final day =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final existing = await listAutoBackups();
      if (existing.any((b) => b.file.path.contains('auto-$day'))) return;
      await _vacuumInto('${dir.path}${_sep}auto-${_stamp(now)}.sqlite');
      final all = await listAutoBackups();
      for (final old in all.skip(keepAuto)) {
        await old.file.delete();
      }
    } catch (e) {
      debugPrint('Caserito: no se pudo crear la copia automática: $e');
    }
  }

  /// Copias automáticas, de la más reciente a la más antigua.
  Future<List<AutoBackup>> listAutoBackups() async {
    final dir = await _autoDir();
    final list = <AutoBackup>[];
    await for (final f in dir.list()) {
      if (f is! File || !f.path.endsWith('.sqlite')) continue;
      final m = RegExp(r'(auto|antes)-(\d{4})-(\d{2})-(\d{2})-(\d{2})(\d{2})')
          .firstMatch(f.path);
      if (m == null || m.group(1) != 'auto') continue;
      list.add(
        AutoBackup(
          f,
          DateTime(
            int.parse(m.group(2)!),
            int.parse(m.group(3)!),
            int.parse(m.group(4)!),
            int.parse(m.group(5)!),
            int.parse(m.group(6)!),
          ),
        ),
      );
    }
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Revisa que unos bytes sean una base de Caserito que se puede abrir.
  /// Devuelve la fecha de su último cambio conocido o lanza [BackupError].
  static Future<void> validate(Uint8List bytes) async {
    if (!looksLikeSqlite(bytes)) {
      throw const BackupError('El archivo no contiene datos de Caserito.');
    }
    final tmp = File(
      '${Directory.systemTemp.path}${_sep}caserito-validar-${DateTime.now().microsecondsSinceEpoch}.sqlite',
    );
    await tmp.writeAsBytes(bytes, flush: true);
    final check = CaseritoDatabase(NativeDatabase(tmp));
    try {
      final version =
          (await check.customSelect('PRAGMA user_version').getSingle())
                  .data
                  .values
                  .first
              as int;
      if (version > check.schemaVersion) {
        throw const BackupError(
          'Este respaldo es de una versión más nueva de Caserito. Actualiza la '
          'app antes de restaurarlo.',
        );
      }
      final ok =
          (await check.customSelect('PRAGMA integrity_check').getSingle())
              .data
              .values
              .first;
      if (ok != 'ok') throw const BackupError('El respaldo está dañado.');
      if (await loadAll(check) == null) {
        throw const BackupError('El respaldo está vacío.');
      }
    } on BackupError {
      rethrow;
    } catch (_) {
      throw const BackupError('El archivo no contiene datos de Caserito.');
    } finally {
      await check.close();
      if (await tmp.exists()) await tmp.delete();
    }
  }

  /// Reemplaza los datos actuales por los del respaldo. Antes guarda una
  /// copia de los datos actuales ("antes-de-restaurar"). Cierra la base:
  /// después hay que volver a abrir la app.
  Future<void> restore(Uint8List bytes) async {
    await validate(bytes);
    // Datos propios de este equipo, para devolverlos después.
    final keep = {
      for (final k in deviceBoundSettingKeys) k: await db.setting(k),
    };
    final dir = await _autoDir();
    final safety = '${dir.path}${_sep}antes-${_stamp(DateTime.now())}.sqlite';
    await _vacuumInto(safety);
    await db.close();
    final path = await dbFilePath();
    for (final extra in ['-wal', '-shm', '-journal']) {
      final f = File('$path$extra');
      if (await f.exists()) await f.delete();
    }
    final tmp = File('$path.restaurando');
    await tmp.writeAsBytes(bytes, flush: true);
    // Antes de ponerlo en su lugar, se cambian los datos del equipo del
    // respaldo por los de este equipo.
    final restored = CaseritoDatabase(NativeDatabase(tmp));
    try {
      for (final MapEntry(:key, :value) in keep.entries) {
        if (value == null) {
          await restored.deleteSetting(key);
        } else {
          await restored.putSetting(key, value);
        }
      }
    } finally {
      await restored.close();
    }
    for (final extra in ['-wal', '-shm', '-journal']) {
      final f = File('${tmp.path}$extra');
      if (await f.exists()) await f.delete();
    }
    await tmp.rename(path);
  }
}
