import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/core/database/database_helper.dart';
import 'package:keepinventory/core/database/database_schema_creator.dart';
import 'package:keepinventory/core/services/backup_repair_service.dart';
import 'package:keepinventory/core/services/backup_validator.dart';
import 'package:sqflite/sqflite.dart' show Sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// BKP-019: recuperar lo legible de una copia dañada
void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory dir;
  final results = <RepairResult>[];

  setUp(() {
    dir = Directory.systemTemp.createTempSync('backup_repair_test');
  });

  tearDown(() async {
    for (final r in results) {
      await r.dispose();
    }
    results.clear();
    dir.deleteSync(recursive: true);
  });

  Future<RepairResult> repair(File file) async {
    final result = await BackupRepairService.repair(file, workRoot: dir);
    results.add(result);
    return result;
  }

  /// Copia completa: [products] productos y [sales] ventas con una línea cada
  /// una. [tweak] cambia la BD antes de cerrarla.
  Future<File> makeDb(
    String name, {
    int products = 5,
    int sales = 2000,
    Future<void> Function(Database db)? tweak,
  }) async {
    final path = '${dir.path}/$name';
    final db = await databaseFactory.openDatabase(path);
    await DatabaseSchemaCreator.create(execute: (sql) => db.execute(sql));
    final batch = db.batch();
    for (var i = 1; i <= products; i++) {
      batch.insert('products', {
        'id': i,
        'name': 'Producto $i',
        'units': 10,
        'price': 2.5,
        'cost': 1.0,
      });
    }
    for (var i = 1; i <= sales; i++) {
      batch.insert('sales', {
        'id': i,
        'date': '2026-12-16T10:00:00',
        'total_amount': 2.5,
        'fair_name': 'Feria de prueba con un nombre bastante largo número $i',
      });
      batch.insert('sale_items', {
        'sale_id': i,
        'product_id': 1 + i % products,
        'quantity': 1,
        'historical_price': 2.5,
      });
    }
    await batch.commit(noResult: true);
    await tweak?.call(db);
    await db.close();
    return File(path);
  }

  Future<int> countRows(File file, String table) async {
    final db = await databaseFactory.openDatabase(file.path);
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM $table'),
    )!;
    await db.close();
    return count;
  }

  test('una copia sana se recupera entera', () async {
    final file = await makeDb('sana.db', sales: 50);

    final result = await repair(file);

    expect(result.hasData, isTrue);
    expect(result.products, 5);
    expect(result.sales, 50);
    expect(result.expectedProducts, 5);
    expect(result.expectedSales, 50);
    expect(result.discarded, 0);
    expect(await countRows(result.file!, 'sale_items'), 50);
  });

  test(
    'con páginas machacadas salva lo legible y el original no cambia',
    () async {
      final file = await makeDb('rota.db');
      final bytes = file.readAsBytesSync();
      // Machaca dos páginas del medio (las de ventas ocupan la mayor parte)
      final start = (bytes.length ~/ 4096 ~/ 2) * 4096;
      for (var i = start; i < start + 8192; i++) {
        bytes[i] = (i * 31) & 0xFF;
      }
      file.writeAsBytesSync(bytes);
      final original = file.readAsBytesSync();
      expect(
        (await BackupValidator.verifyDeep(
          await file.copy('${dir.path}/check.db'),
        )).isValid,
        isFalse,
      );

      final result = await repair(file);

      expect(file.readAsBytesSync(), original);
      expect(result.hasData, isTrue);
      expect(result.sales, lessThan(2000));
      expect(result.sales, greaterThan(0));
      expect((await BackupValidator.verifyDeep(result.file!)).isValid, isTrue);
    },
  );

  test('si falta una tabla se recupera todo lo demás', () async {
    final file = await makeDb(
      'sin_ferias.db',
      sales: 20,
      tweak: (db) => db.execute('DROP TABLE fairs'),
    );

    final result = await repair(file);

    expect(result.products, 5);
    expect(result.sales, 20);
    expect(await countRows(result.file!, 'fairs'), 0);
  });

  test('una columna que falta queda con su valor por defecto', () async {
    final file = await makeDb(
      'sin_oculto.db',
      sales: 20,
      tweak: (db) => db.execute('ALTER TABLE sales DROP COLUMN hidden'),
    );

    final result = await repair(file);

    expect(result.sales, 20);
    final db = await databaseFactory.openDatabase(result.file!.path);
    final hidden = await db.rawQuery('SELECT DISTINCT hidden FROM sales');
    await db.close();
    expect(hidden, [
      {'hidden': 0},
    ]);
  });

  test('descarta y cuenta las líneas de tickets que no existen', () async {
    final file = await makeDb(
      'sueltas.db',
      sales: 10,
      tweak: (db) async {
        await db.execute('PRAGMA foreign_keys = OFF');
        await db.delete('sales', where: 'id <= 3');
      },
    );

    final result = await repair(file);

    expect(result.sales, 7);
    expect(result.discarded, 3);
    expect(await countRows(result.file!, 'sale_items'), 7);
  });

  test('una copia con la cabecera borrada se recupera', () async {
    final file = await makeDb('sin_cabecera.db', sales: 30);
    final bytes = file.readAsBytesSync();
    bytes.fillRange(0, 100, 0);
    file.writeAsBytesSync(bytes);

    final result = await repair(file);

    expect(result.hasData, isTrue);
    expect(result.products, 5);
    expect(result.sales, 30);
  });

  test('un archivo vacío o de basura no recupera nada', () async {
    final empty = File('${dir.path}/vacia.db')..writeAsBytesSync([]);
    final junk = File('${dir.path}/basura.db')
      ..writeAsBytesSync(List.generate(20000, (i) => (i * 7) & 0xFF));

    expect((await repair(empty)).hasData, isFalse);
    expect((await repair(junk)).hasData, isFalse);
  });

  test('dispose borra los temporales', () async {
    final file = await makeDb('limpia.db', sales: 5);
    final result = await BackupRepairService.repair(file, workRoot: dir);
    final recovered = result.file!;

    await result.dispose();

    expect(recovered.existsSync(), isFalse);
    expect(file.existsSync(), isTrue);
  });

  test('la BD recuperada es del esquema actual', () async {
    final file = await makeDb('version.db', sales: 5);

    final result = await repair(file);

    final db = await databaseFactory.openDatabase(result.file!.path);
    final version = Sqflite.firstIntValue(
      await db.rawQuery('PRAGMA user_version'),
    );
    await db.close();
    expect(version, DatabaseHelper.schemaVersion);
  });
}
