import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import 'backup_summary.dart';
import '../database/database_migration_runner.dart';
import '../database/database_schema_creator.dart';

/// Por qué una copia no se puede restaurar.
enum BackupProblem {
  /// No se puede abrir o falla la comprobación de integridad.
  corrupt,

  /// No tiene las tablas de la app: no es una copia de KeepInventory.
  notABackup,

  /// Es de una versión de la app más nueva que esta: no se puede migrar hacia
  /// atrás.
  newer,
}

/// Datos de una copia: se leen abriéndola en solo lectura, sin tocarla.
class BackupInfo {
  const BackupInfo({
    required this.path,
    required this.modified,
    required this.sizeBytes,
    this.problem,
    this.appVersion,
    this.schemaVersion = 0,
    this.products = 0,
    this.sales = 0,
    this.lastSale,
    this.otherRows = 0,
  });

  final String path;
  final DateTime modified;
  final int sizeBytes;
  final BackupProblem? problem;

  /// Versión de la app que guardó la copia (null en las anteriores a 1.14.1).
  final String? appVersion;

  /// `PRAGMA user_version` de la copia.
  final int schemaVersion;
  final int products;
  final int sales;
  final DateTime? lastSale;

  /// Filas en categorías, ferias, promociones, packs, combos y devoluciones:
  /// una BD solo con esto tampoco está vacía.
  final int otherRows;

  bool get isValid => problem == null;

  BackupSummary get summary => BackupSummary(
    products: products,
    sales: sales,
    lastSale: lastSale,
    schemaVersion: schemaVersion,
    appVersion: appVersion,
  );

  /// La copia es de un esquema más antiguo: se migrará al abrirla.
  bool get needsMigration =>
      isValid && schemaVersion < DatabaseHelper.schemaVersion;

  /// Sin ningún dato del usuario: no hay nada que merezca restaurarse.
  bool get isEmpty => products == 0 && sales == 0 && otherRows == 0;
}

class BackupValidator {
  const BackupValidator._();

  /// Tablas con datos del usuario, además de productos y ventas.
  static const _otherDataTables = [
    'categories',
    'fairs',
    'promotions',
    'packs',
    'combos',
    'sale_refunds',
  ];

  /// Cuenta las filas de [tables] que existan en la BD.
  static Future<int> _countRows(
    DatabaseExecutor db,
    Iterable<String> tables,
  ) async {
    var total = 0;
    for (final table in tables) {
      total +=
          Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM $table'),
          ) ??
          0;
    }
    return total;
  }

  /// Productos que se ven en el inventario (los borrados son lógicos). Las
  /// copias muy antiguas no tienen `is_active`: ahí cuentan todos.
  static Future<int> countActiveProducts(DatabaseExecutor db) async {
    final columns = await db.rawQuery('PRAGMA table_info(products)');
    final hasActive = columns.any((c) => c['name'] == 'is_active');
    return Sqflite.firstIntValue(
          await db.rawQuery(
            hasActive
                ? 'SELECT COUNT(*) FROM products WHERE is_active = 1'
                : 'SELECT COUNT(*) FROM products',
          ),
        ) ??
        0;
  }

  /// Fecha de la última venta (null si no hay ninguna o no se entiende).
  static Future<DateTime?> _lastSale(DatabaseExecutor db) async {
    final columns = await db.rawQuery('PRAGMA table_info(sales)');
    if (!columns.any((c) => c['name'] == 'date')) return null;
    final rows = await db.rawQuery('SELECT MAX(date) AS last FROM sales');
    return DateTime.tryParse('${rows.first['last']}');
  }

  /// Los datos actuales, para compararlos con una copia. Usa la conexión de la
  /// app y solo lee. null si no hay datos o no se pueden leer.
  static Future<BackupSummary?> currentSummary() async {
    try {
      final db = await DatabaseHelper.instance.database;
      if (!await hasData(db)) return null;
      return BackupSummary(
        products: await countActiveProducts(db),
        sales: await _countRows(db, ['sales']),
        lastSale: await _lastSale(db),
        schemaVersion: DatabaseHelper.schemaVersion,
      );
    } catch (e) {
      debugPrint('No se pudieron contar los datos actuales: $e');
      return null;
    }
  }

  /// Abre [file] en solo lectura y comprueba que se pueda restaurar.
  static Future<BackupInfo> inspect(File file) async {
    final stat = await file.stat();
    BackupInfo failed(BackupProblem problem, {int schema = 0}) => BackupInfo(
      path: file.path,
      modified: stat.modified,
      sizeBytes: stat.size,
      problem: problem,
      schemaVersion: schema,
    );

    Database? db;
    try {
      db = await openDatabase(file.path, readOnly: true, singleInstance: false);
      final check = await db.rawQuery('PRAGMA quick_check');
      if (check.isEmpty || check.first.values.first != 'ok') {
        return failed(BackupProblem.corrupt);
      }
      final schema =
          Sqflite.firstIntValue(await db.rawQuery('PRAGMA user_version')) ?? 0;
      final tables = (await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      )).map((row) => row['name']).toSet();
      if (!tables.containsAll(const ['products', 'sales'])) {
        return failed(BackupProblem.notABackup, schema: schema);
      }
      if (schema > DatabaseHelper.schemaVersion) {
        return failed(BackupProblem.newer, schema: schema);
      }
      String? appVersion;
      if (tables.contains('app_meta')) {
        final rows = await db.query(
          'app_meta',
          columns: ['value'],
          where: 'key = ?',
          whereArgs: [DatabaseHelper.appVersionKey],
        );
        appVersion = rows.isEmpty ? null : rows.first['value'] as String?;
      }
      return BackupInfo(
        path: file.path,
        modified: stat.modified,
        sizeBytes: stat.size,
        appVersion: appVersion,
        schemaVersion: schema,
        products: await countActiveProducts(db),
        sales: await _countRows(db, ['sales']),
        lastSale: await _lastSale(db),
        otherRows: await _countRows(
          db,
          _otherDataTables.where(tables.contains),
        ),
      );
    } catch (e) {
      debugPrint('No se pudo leer la copia ${file.path}: $e');
      return failed(BackupProblem.corrupt);
    } finally {
      await db?.close();
    }
  }

  /// Comprobación a fondo (BKP-017) de una copia antes de instalarla.
  ///
  /// [file] tiene que ser un temporal propio: se MIGRA en el sitio al esquema
  /// actual, así que tras un resultado válido se puede instalar tal cual.
  /// Pasos: [inspect], integridad completa, migración, todas las tablas y
  /// columnas del esquema actual y lectura entera de cada tabla. Las
  /// referencias huérfanas solo se registran en el log.
  static Future<BackupInfo> verifyDeep(File file) async {
    final info = await inspect(file);
    if (!info.isValid) return info;
    final stat = await file.stat();
    final damaged = BackupInfo(
      path: file.path,
      modified: stat.modified,
      sizeBytes: stat.size,
      problem: BackupProblem.corrupt,
      appVersion: info.appVersion,
      schemaVersion: info.schemaVersion,
    );

    // 1. Integridad completa: quick_check no revisa índices ni el contenido
    //    de todas las páginas
    Database? db;
    try {
      db = await openDatabase(file.path, readOnly: true, singleInstance: false);
      final check = await db.rawQuery('PRAGMA integrity_check');
      if (check.length != 1 || check.first.values.first != 'ok') {
        debugPrint('Copia dañada (integrity_check): ${check.take(3).toList()}');
        return damaged;
      }
    } catch (e) {
      debugPrint('Copia dañada (integrity_check): $e');
      return damaged;
    } finally {
      await db?.close();
    }

    // 2. Migrar al esquema actual (con la misma versión no ejecuta nada)
    db = null;
    try {
      db = await openDatabase(
        file.path,
        version: DatabaseHelper.schemaVersion,
        singleInstance: false,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onUpgrade: (db, oldVersion, newVersion) =>
            DatabaseMigrationRunner.upgrade(
              oldVersion: oldVersion,
              execute: (sql) => db.execute(sql),
              query: (sql) => db.rawQuery(sql),
            ),
      );
      // 3. Esquema completo y lectura entera de cada tabla
      final problem = await checkSchemaAndRead(db);
      if (problem != null) {
        debugPrint('Copia dañada: $problem');
        return damaged;
      }
      // 4. Huérfanos: copias reales antiguas pueden tenerlos y funcionar
      final orphans = await db.rawQuery('PRAGMA foreign_key_check');
      if (orphans.isNotEmpty) {
        debugPrint('La copia tiene ${orphans.length} referencias huérfanas');
      }
      return info;
    } catch (e) {
      debugPrint('La copia no se pudo migrar o leer: $e');
      return damaged;
    } finally {
      await db?.close();
    }
  }

  /// Tablas y columnas del esquema actual, sacadas de una BD de referencia en
  /// memoria creada como en una instalación nueva.
  static Future<Map<String, Set<String>>> referenceSchema() async {
    final ref = await openDatabase(inMemoryDatabasePath, singleInstance: false);
    try {
      await DatabaseSchemaCreator.create(execute: (sql) => ref.execute(sql));
      return await schemaOf(ref);
    } finally {
      await ref.close();
    }
  }

  static Future<Map<String, Set<String>>> schemaOf(DatabaseExecutor db) async {
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%' AND name != 'android_metadata'",
    );
    final schema = <String, Set<String>>{};
    for (final row in tables) {
      final name = row['name'] as String;
      final columns = await db.rawQuery('PRAGMA table_info("$name")');
      schema[name] = columns.map((c) => c['name'] as String).toSet();
    }
    return schema;
  }

  /// Solo lecturas: comprueba que [db] tenga todas las tablas y columnas del
  /// esquema actual y que cada tabla se lea entera. Devuelve el problema, o
  /// null si está bien. No escribe nada (no cambia la firma de cambios).
  static Future<String?> checkSchemaAndRead(DatabaseExecutor db) async {
    final reference = await referenceSchema();
    final actual = await schemaOf(db);
    for (final entry in reference.entries) {
      final columns = actual[entry.key];
      if (columns == null) return 'falta la tabla ${entry.key}';
      final missing = entry.value.difference(columns);
      if (missing.isNotEmpty) {
        return 'faltan columnas en ${entry.key}: ${missing.join(', ')}';
      }
    }
    for (final table in reference.keys) {
      // Se recorre cada fila y cada valor: un registro que SQLite no puede
      // descodificar lanza aquí
      final rows = await db.rawQuery('SELECT * FROM "$table"');
      for (final row in rows) {
        for (final _ in row.values) {}
      }
    }
    return null;
  }

  /// ¿La BD actual tiene algún dato? (decide si es "instalación nueva")
  static Future<bool> currentDatabaseHasData() async =>
      hasData(await DatabaseHelper.instance.database);

  /// ¿[db] tiene algún dato del usuario?
  static Future<bool> hasData(DatabaseExecutor db) async =>
      await _countRows(db, ['products', 'sales', ..._otherDataTables]) > 0;
}
