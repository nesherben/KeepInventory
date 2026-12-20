import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/database/database_schema_creator.dart';
import 'package:keepinventory/core/services/backup_validator.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('backup_validator_test');
  });

  tearDown(() {
    dir.deleteSync(recursive: true);
  });

  /// Crea una BD en [name] con las tablas de la app y los datos pedidos.
  Future<File> makeDb(
    String name, {
    int products = 0,
    int sales = 0,
    int userVersion = DatabaseHelper.schemaVersion,
    String? appVersion = '1.17.3',
    bool withAppTables = true,
  }) async {
    final path = '${dir.path}/$name';
    final db = await databaseFactory.openDatabase(path);
    if (withAppTables) {
      await db.execute('CREATE TABLE products (id INTEGER PRIMARY KEY)');
      await db.execute('CREATE TABLE sales (id INTEGER PRIMARY KEY)');
      await db.execute(
        'CREATE TABLE app_meta (key TEXT PRIMARY KEY, value TEXT)',
      );
      for (var i = 0; i < products; i++) {
        await db.insert('products', {'id': i});
      }
      for (var i = 0; i < sales; i++) {
        await db.insert('sales', {'id': i});
      }
      if (appVersion != null) {
        await db.insert('app_meta', {
          'key': DatabaseHelper.appVersionKey,
          'value': appVersion,
        });
      }
    } else {
      await db.execute('CREATE TABLE other (id INTEGER PRIMARY KEY)');
    }
    await db.execute('PRAGMA user_version = $userVersion');
    await db.close();
    return File(path);
  }

  test('lee versión, productos y ventas de una copia válida', () async {
    final file = await makeDb('ok.db', products: 3, sales: 2);

    final info = await BackupValidator.inspect(file);

    expect(info.isValid, isTrue);
    expect(info.products, 3);
    expect(info.sales, 2);
    expect(info.appVersion, '1.17.3');
    expect(info.schemaVersion, DatabaseHelper.schemaVersion);
    expect(info.needsMigration, isFalse);
    expect(info.isEmpty, isFalse);
  });

  test('lee la última venta; sin ventas, o sin fecha, es null', () async {
    final file = await makeDb('sales.db', products: 1);
    expect((await BackupValidator.inspect(file)).lastSale, isNull);

    final db = await databaseFactory.openDatabase(file.path);
    await db.execute('ALTER TABLE sales ADD COLUMN date TEXT');
    expect((await BackupValidator.inspect(file)).lastSale, isNull);
    await db.insert('sales', {'id': 1, 'date': '2026-12-18T19:30:00.000'});
    await db.insert('sales', {'id': 2, 'date': '2026-11-02T10:00:00.000'});
    await db.close();

    final info = await BackupValidator.inspect(file);
    expect(info.isValid, isTrue);
    expect(info.lastSale, DateTime(2026, 12, 18, 19, 30));
    expect(info.summary.sales, 2);
  });

  test('los datos actuales se cuentan igual que los de una copia', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    PackageInfo.setMockInitialValues(
      appName: 'KeepInventory',
      packageName: 'test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    await databaseFactory.setDatabasesPath(dir.path);
    final db = await DatabaseHelper.instance.database;
    addTearDown(DatabaseHelper.instance.close);
    expect(await BackupValidator.currentSummary(), isNull);

    await db.insert('sales', {
      'date': '2026-12-18T19:30:00.000',
      'total_amount': 5.0,
      'hidden': 1,
    });
    final summary = await BackupValidator.currentSummary();
    expect(summary?.sales, 1);
    expect(summary?.lastSale, DateTime(2026, 12, 18, 19, 30));
    await DatabaseHelper.instance.close();
  });

  test('una copia sin productos ni ventas se detecta como vacía', () async {
    final info = await BackupValidator.inspect(await makeDb('empty.db'));

    expect(info.isValid, isTrue);
    expect(info.isEmpty, isTrue);
  });

  test('una copia solo con categorías u otros datos no está vacía', () async {
    final file = await makeDb('categories_only.db');
    final db = await databaseFactory.openDatabase(file.path);
    await db.execute('CREATE TABLE categories (id INTEGER PRIMARY KEY)');
    await db.insert('categories', {'id': 1});
    await db.close();

    final info = await BackupValidator.inspect(file);

    expect(info.products, 0);
    expect(info.sales, 0);
    expect(info.otherRows, 1);
    expect(info.isEmpty, isFalse);
  });

  test('una copia de un esquema anterior pide migración', () async {
    final info = await BackupValidator.inspect(
      await makeDb('old.db', products: 1, userVersion: 12),
    );

    expect(info.isValid, isTrue);
    expect(info.needsMigration, isTrue);
  });

  test('una copia sin versión de app sigue siendo válida', () async {
    final info = await BackupValidator.inspect(
      await makeDb('noversion.db', products: 1, appVersion: null),
    );

    expect(info.isValid, isTrue);
    expect(info.appVersion, isNull);
  });

  test('rechaza una copia de un esquema más nuevo', () async {
    final info = await BackupValidator.inspect(
      await makeDb(
        'newer.db',
        products: 1,
        userVersion: DatabaseHelper.schemaVersion + 1,
      ),
    );

    expect(info.isValid, isFalse);
    expect(info.problem, BackupProblem.newer);
  });

  test('rechaza una base de datos que no es de KeepInventory', () async {
    final info = await BackupValidator.inspect(
      await makeDb('other.db', withAppTables: false),
    );

    expect(info.problem, BackupProblem.notABackup);
  });

  test('rechaza un archivo dañado', () async {
    final file = File('${dir.path}/corrupt.db')
      ..writeAsBytesSync(List.filled(4096, 7));

    final info = await BackupValidator.inspect(file);

    expect(info.problem, BackupProblem.corrupt);
  });

  group('verifyDeep (BKP-017)', () {
    /// BD completa del esquema actual, con datos para ocupar varias páginas.
    Future<File> makeFullDb(
      String name, {
      Future<void> Function(Database db)? tweak,
    }) async {
      final path = '${dir.path}/$name';
      final db = await databaseFactory.openDatabase(path);
      await DatabaseSchemaCreator.create(execute: (sql) => db.execute(sql));
      for (var i = 1; i <= 300; i++) {
        await db.insert('sales', {
          'id': i,
          'date': '2026-12-16T10:00:00',
          'total_amount': i * 1.5,
          'fair_name': 'Feria de prueba con un nombre largo $i',
        });
      }
      await tweak?.call(db);
      final version =
          (await db.rawQuery('PRAGMA user_version')).first.values.first as int;
      if (version == 0) {
        await db.execute(
          'PRAGMA user_version = ${DatabaseHelper.schemaVersion}',
        );
      }
      await db.close();
      return File(path);
    }

    Future<Set<String>> columnsOf(File file, String table) async {
      final db = await databaseFactory.openDatabase(file.path);
      final rows = await db.rawQuery('PRAGMA table_info($table)');
      await db.close();
      return rows.map((r) => r['name'] as String).toSet();
    }

    test('acepta una copia sana del esquema actual', () async {
      final file = await makeFullDb('sana.db');

      final info = await BackupValidator.verifyDeep(file);

      expect(info.problem, isNull);
      expect(info.sales, 300);
    });

    test('migra en el sitio una copia sana de la v21', () async {
      final file = await makeFullDb(
        'v21.db',
        tweak: (db) async {
          await db.execute('ALTER TABLE sales DROP COLUMN hidden');
          await db.execute('PRAGMA user_version = 21');
        },
      );

      final info = await BackupValidator.verifyDeep(file);

      expect(info.problem, isNull);
      expect(info.needsMigration, isTrue);
      expect(await columnsOf(file, 'sales'), contains('hidden'));
    });

    test('rechaza una copia con páginas dañadas', () async {
      final file = await makeFullDb('rota.db');
      final bytes = file.readAsBytesSync();
      // Se machaca el contenido de una página del medio, dejando la cabecera
      for (var i = bytes.length ~/ 2; i < bytes.length ~/ 2 + 2048; i++) {
        bytes[i] = 0x5A;
      }
      file.writeAsBytesSync(bytes);

      final info = await BackupValidator.verifyDeep(file);

      expect(info.problem, BackupProblem.corrupt);
    });

    test('rechaza una copia a la que le falta una tabla', () async {
      final file = await makeFullDb(
        'sin_ferias.db',
        tweak: (db) => db.execute('DROP TABLE fairs'),
      );

      final info = await BackupValidator.verifyDeep(file);

      expect(info.problem, BackupProblem.corrupt);
    });

    test(
      'rechaza una copia del esquema actual a la que le falta una columna',
      () async {
        final file = await makeFullDb(
          'sin_oculto.db',
          tweak: (db) => db.execute('ALTER TABLE sales DROP COLUMN hidden'),
        );

        final info = await BackupValidator.verifyDeep(file);

        expect(info.problem, BackupProblem.corrupt);
      },
    );

    test('no rechaza una copia con referencias huérfanas', () async {
      final file = await makeFullDb(
        'huerfanos.db',
        tweak: (db) async {
          await db.execute('PRAGMA foreign_keys = OFF');
          await db.insert('sale_refunds', {
            'sale_id': 9999,
            'date': '2026-12-16',
            'amount': 1.0,
            'summary': 'x',
          });
        },
      );

      final info = await BackupValidator.verifyDeep(file);

      expect(info.problem, isNull);
    });

    test('checkSchemaAndRead no escribe en la BD', () async {
      final file = await makeFullDb('lectura.db');
      final before = file.statSync();
      final db = await databaseFactory.openDatabase(file.path);

      final problem = await BackupValidator.checkSchemaAndRead(db);
      await db.close();

      expect(problem, isNull);
      expect(file.statSync().size, before.size);
      expect(file.statSync().modified, before.modified);
    });
  });
}
