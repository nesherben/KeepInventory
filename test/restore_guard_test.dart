import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/database/database_schema_creator.dart';
import 'package:keepinventory/core/services/backup_restore_service.dart';
import 'package:keepinventory/core/services/restore_guard.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory dir;
  late File dbFile;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('restore_guard_test');
    // Carpeta de BD propia: la app real no se toca y no choca con otros tests
    await databaseFactory.setDatabasesPath(dir.path);
    dbFile = File('${dir.path}/keepinventory.db');
  });

  tearDown(() async {
    await DatabaseHelper.instance.resetDatabase();
    dir.deleteSync(recursive: true);
  });

  /// BD completa del esquema actual con [sales] ventas.
  Future<File> makeDb(String path, {int sales = 2, int? userVersion}) async {
    final db = await databaseFactory.openDatabase(path);
    await DatabaseSchemaCreator.create(execute: (sql) => db.execute(sql));
    for (var i = 1; i <= sales; i++) {
      await db.insert('sales', {
        'id': i,
        'date': '2026-12-16T10:00:00',
        'total_amount': i.toDouble(),
      });
    }
    await db.execute(
      'PRAGMA user_version = ${userVersion ?? DatabaseHelper.schemaVersion}',
    );
    await db.close();
    return File(path);
  }

  File guardFile() => File('${dir.path}/${RestoreGuard.fileName}');

  Future<String?> mark() async =>
      (await SharedPreferences.getInstance()).getString(RestoreGuard.prefKey);

  group('RestoreGuard (BKP-018)', () {
    test('arm guarda la BD actual y pone la marca', () async {
      await makeDb(dbFile.path);

      await RestoreGuard.arm(database: dbFile);

      expect(await mark(), RestoreGuard.armedValue);
      expect(await RestoreGuard.isArmed(), isTrue);
      expect(guardFile().readAsBytesSync(), dbFile.readAsBytesSync());
    });

    test('arm sin BD marca que no había datos y no guarda copia', () async {
      await RestoreGuard.arm(database: dbFile);

      expect(await mark(), RestoreGuard.armedEmptyValue);
      expect(guardFile().existsSync(), isFalse);
    });

    test('disarm quita la marca y la copia', () async {
      await makeDb(dbFile.path);
      await RestoreGuard.arm(database: dbFile);

      await RestoreGuard.disarm(database: dbFile);

      expect(await RestoreGuard.isArmed(), isFalse);
      expect(guardFile().existsSync(), isFalse);
    });

    test('rollBack deja la BD de antes byte a byte y sin restos', () async {
      await makeDb(dbFile.path, sales: 5);
      final before = dbFile.readAsBytesSync();
      await RestoreGuard.arm(database: dbFile);
      // Llega la BD restaurada (otra) con restos de SQLite
      dbFile.deleteSync();
      await makeDb(dbFile.path, sales: 1);
      File('${dbFile.path}-wal').writeAsStringSync('x');

      await RestoreGuard.rollBack(database: dbFile);

      expect(dbFile.readAsBytesSync(), before);
      expect(File('${dbFile.path}-wal').existsSync(), isFalse);
      expect(await RestoreGuard.isArmed(), isFalse);
      expect(guardFile().existsSync(), isFalse);
    });

    test('rollBack sin datos previos deja la app sin BD', () async {
      await RestoreGuard.arm(database: dbFile);
      await makeDb(dbFile.path);

      await RestoreGuard.rollBack(database: dbFile);

      expect(dbFile.existsSync(), isFalse);
      expect(await RestoreGuard.isArmed(), isFalse);
    });

    test('verifyLive acepta una BD completa sin escribir en ella', () async {
      await makeDb(dbFile.path);
      final before = dbFile.statSync();
      final db = await databaseFactory.openDatabase(dbFile.path);

      await RestoreGuard.verifyLive(db);
      await db.close();

      expect(dbFile.statSync().size, before.size);
      expect(dbFile.statSync().modified, before.modified);
    });

    test(
      'verifyLive falla si la copia tenía datos y la BD sale vacía',
      () async {
        await makeDb(dbFile.path, sales: 0);
        await RestoreGuard.arm(database: dbFile, expectData: true);
        final db = await databaseFactory.openDatabase(dbFile.path);

        await expectLater(RestoreGuard.verifyLive(db), throwsStateError);
        await db.close();
        await RestoreGuard.disarm(database: dbFile);
        expect(await RestoreGuard.expectsData(), isFalse);
      },
    );

    test('verifyLive falla si falta una tabla', () async {
      await makeDb(dbFile.path);
      final db = await databaseFactory.openDatabase(dbFile.path);
      await db.execute('DROP TABLE fairs');

      await expectLater(RestoreGuard.verifyLive(db), throwsStateError);
      await db.close();
    });
  });

  group('restoreFrom', () {
    test('una copia dañada se rechaza sin tocar la BD ni vigilar', () async {
      await makeDb(dbFile.path);
      final before = dbFile.readAsBytesSync();
      final broken = await makeDb('${dir.path}/rota.db');
      // Le falta una tabla del esquema actual
      final db = await databaseFactory.openDatabase(broken.path);
      await db.execute('DROP TABLE fairs');
      await db.close();

      final result = await BackupRestoreService.restoreFrom(broken);

      expect(result.status, RestoreStatus.invalid);
      expect(dbFile.readAsBytesSync(), before);
      expect(File('${dbFile.path}.restore').existsSync(), isFalse);
      expect(await RestoreGuard.isArmed(), isFalse);
    });

    test('una copia más nueva se rechaza sin tocar la BD', () async {
      await makeDb(dbFile.path);
      final before = dbFile.readAsBytesSync();
      final newer = await makeDb(
        '${dir.path}/nueva.db',
        userVersion: DatabaseHelper.schemaVersion + 1,
      );

      final result = await BackupRestoreService.restoreFrom(newer);

      expect(result.status, RestoreStatus.newer);
      expect(dbFile.readAsBytesSync(), before);
      expect(await RestoreGuard.isArmed(), isFalse);
    });
  });
}
