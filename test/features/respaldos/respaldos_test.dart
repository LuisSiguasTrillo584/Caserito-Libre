import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:caserito/core/database/caserito_database.dart';
import 'package:caserito/data/datos_cargados.dart';
import 'package:caserito/data/persistencia.dart';
import 'package:caserito/features/fiados/presentation/fiados_controller.dart';
import 'package:caserito/features/respaldos/data/respaldos_service.dart';
import 'package:caserito/features/respaldos/domain/formato_respaldo.dart';

void main() {
  group('Formato cifrado', () {
    final plain = Uint8List.fromList(List.generate(5000, (i) => i % 251));

    test('ida y vuelta con la clave correcta', () async {
      final enc = await encryptBackup(plain, 'clave-segura', iterations: 2000);
      expect(enc.sublist(0, 8), 'CASERBK1'.codeUnits);
      expect(enc.length, greaterThan(plain.length));
      expect(await decryptBackup(enc, 'clave-segura'), plain);
    });

    test('el contenido no se ve en el archivo', () async {
      final secret = Uint8List.fromList('Fiado de Rosa S/ 23.50'.codeUnits);
      final enc = await encryptBackup(secret, 'clave-segura', iterations: 2000);
      expect(String.fromCharCodes(enc).contains('Rosa'), isFalse);
    });

    test('clave incorrecta, archivo ajeno o alterado', () async {
      final enc = await encryptBackup(plain, 'clave-segura', iterations: 2000);
      expect(
        () => decryptBackup(enc, 'otra-clave'),
        throwsA(isA<BackupError>()),
      );
      expect(
        () => decryptBackup(Uint8List.fromList([1, 2, 3, 4]), 'x'),
        throwsA(isA<BackupError>()),
      );
      final tampered = Uint8List.fromList(enc)..[60] ^= 0xFF;
      expect(
        () => decryptBackup(tampered, 'clave-segura'),
        throwsA(isA<BackupError>()),
      );
    });

    test('claves débiles', () {
      expect(backupPasswordProblem('abc'), isNotNull);
      expect(backupPasswordProblem('aaaaaaa'), isNotNull);
      expect(backupPasswordProblem('123456'), isNotNull);
      expect(backupPasswordProblem('bodega-2026'), isNull);
    });
  });

  group('Servicio', () {
    late Directory dir;
    late String dbPath;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('caserito-respaldo-');
      dbPath = '${dir.path}${Platform.pathSeparator}caserito.sqlite';
    });
    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    CaseritoDatabase open() => CaseritoDatabase(NativeDatabase(File(dbPath)));

    /// Abre la app sobre la base y espera a que se guarde todo.
    Future<ProviderContainer> app(CaseritoDatabase db) async {
      final c = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          loadedDataProvider.overrideWithValue(await loadAll(db)),
        ],
      );
      c.read(persistenceProvider);
      await c.read(persistenceProvider)!.flush();
      return c;
    }

    test('respaldar, cambiar datos y restaurar devuelve lo de antes', () async {
      var db = open();
      var c = await app(db);
      final service = BackupService(db, baseDir: () async => dir);

      // Respaldo con Rosa en la lista de clientes.
      final backup = await service.createEncrypted(
        'bodega-2026',
        iterations: 2000,
      );
      expect(await service.lastBackup(), isNotNull);

      // Después se borra a Rosa.
      c.read(fiadosProvider.notifier).deleteCustomer('c-rosa');
      await c.read(persistenceProvider)!.flush();
      c.dispose();

      // Restaurar.
      final plain = await decryptBackup(backup.bytes, 'bodega-2026');
      await service.restore(plain);

      // Se guardó una copia "antes de restaurar".
      final safety = Directory(
        '${dir.path}${Platform.pathSeparator}respaldos_auto',
      ).listSync().where((f) => f.path.contains('antes-'));
      expect(safety, isNotEmpty);

      // Al volver a abrir, Rosa está de vuelta.
      db = open();
      c = await app(db);
      expect(c.read(fiadosProvider.notifier).customerById('c-rosa'), isNotNull);
      c.dispose();
      await db.close();
    });

    test('rechaza restaurar algo que no es una base de Caserito', () async {
      expect(
        () => BackupService.validate(Uint8List.fromList(List.filled(500, 7))),
        throwsA(isA<BackupError>()),
      );
    });

    test('copia automática: una por día, se guardan 7', () async {
      final db = open();
      final c = await app(db);
      final service = BackupService(db, baseDir: () async => dir);
      await service.autoBackupIfDue();
      await service.autoBackupIfDue();
      expect(await service.listAutoBackups(), hasLength(1));

      // Copias viejas ficticias: solo quedan las 7 más recientes.
      final auto = Directory(
        '${dir.path}${Platform.pathSeparator}respaldos_auto',
      );
      for (var d = 1; d <= 9; d++) {
        File(
          '${auto.path}${Platform.pathSeparator}auto-2026-11-${d.toString().padLeft(2, '0')}-0900.sqlite',
        ).writeAsBytesSync([0]);
      }
      // Se fuerza otro día borrando la de hoy y volviendo a crearla.
      for (final b in await service.listAutoBackups()) {
        if (b.date.month == 12 || b.date.year > 2026) b.file.deleteSync();
      }
      await service.autoBackupIfDue();
      expect(await service.listAutoBackups(), hasLength(7));
      c.dispose();
      await db.close();
    });
  });
}
