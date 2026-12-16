import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../database/database_migration_runner.dart';
import '../database/database_schema_creator.dart';
import 'backup_validator.dart';

/// Lo que se ha podido salvar de una copia dañada (BKP-019).
class RepairResult {
  RepairResult._(
    this._workDir, {
    this.file,
    this.products = 0,
    this.sales = 0,
    this.expectedProducts,
    this.expectedSales,
    this.discarded = 0,
  });

  /// Solo para tests de la interfaz.
  @visibleForTesting
  factory RepairResult.forTest({
    File? file,
    int products = 0,
    int sales = 0,
    int? expectedProducts,
    int? expectedSales,
    int discarded = 0,
  }) => RepairResult._(
    // Carpeta propia: dispose() la borra entera
    Directory.systemTemp.createTempSync('repair_test'),
    file: file,
    products: products,
    sales: sales,
    expectedProducts: expectedProducts,
    expectedSales: expectedSales,
    discarded: discarded,
  );

  final Directory _workDir;

  /// BD recuperada, ya comprobada a fondo; null si no se salvó nada.
  final File? file;
  final int products;
  final int sales;

  /// Lo que decía la copia; null si no se pudo contar.
  final int? expectedProducts;
  final int? expectedSales;

  /// Filas sueltas descartadas (apuntaban a otras que no se pudieron leer).
  final int discarded;

  bool get hasData => file != null;

  /// Borra los temporales (incluido [file]).
  Future<void> dispose() async {
    try {
      if (await _workDir.exists()) await _workDir.delete(recursive: true);
    } catch (e) {
      debugPrint('No se pudieron borrar los temporales de recuperación: $e');
    }
  }
}

/// Salva lo que se pueda leer de una copia dañada en una BD nueva con el
/// esquema actual. Nunca abre ni modifica el archivo original: trabaja sobre
/// una copia en la caché.
class BackupRepairService {
  const BackupRepairService._();

  static const _chunk = 200;
  static const _maxSkips = 64;

  static Future<RepairResult> repair(File source, {Directory? workRoot}) async {
    final root = workRoot ?? await getTemporaryDirectory();
    final dir = Directory(
      join(root.path, 'repair_${DateTime.now().microsecondsSinceEpoch}'),
    );
    await dir.create(recursive: true);
    RepairResult nothing({int? expectedProducts, int? expectedSales}) =>
        RepairResult._(
          dir,
          expectedProducts: expectedProducts,
          expectedSales: expectedSales,
        );

    final broken = File(join(dir.path, 'broken.db'));
    try {
      await source.copy(broken.path);
    } catch (e) {
      debugPrint('No se pudo copiar la copia dañada: $e');
      return nothing();
    }
    await _patchHeader(broken, dir);

    // Lo que decía la copia (si se puede contar)
    int? expectedProducts;
    int? expectedSales;
    await _withReadOnly(broken, (db) async {
      expectedProducts = await _tryCount(
        () => BackupValidator.countActiveProducts(db),
      );
      expectedSales = await _tryCount(
        () async =>
            Sqflite.firstIntValue(
              await db.rawQuery('SELECT COUNT(*) FROM sales'),
            ) ??
            0,
      );
    });

    final from = await _migratedOrBroken(broken, dir);
    final out = File(join(dir.path, 'recovered.db'));
    var discarded = 0;
    Database? dest;
    try {
      dest = await openDatabase(out.path, singleInstance: false);
      await DatabaseSchemaCreator.create(execute: (sql) => dest!.execute(sql));
      await dest.execute(
        'PRAGMA user_version = ${DatabaseHelper.schemaVersion}',
      );
      // Sin claves ajenas mientras se copia: las filas sueltas se quitan luego
      await dest.execute('PRAGMA foreign_keys = OFF');
      final reference = await BackupValidator.referenceSchema();
      await _withReadOnly(from, (src) async {
        Map<String, Set<String>> sourceSchema;
        try {
          sourceSchema = await BackupValidator.schemaOf(src);
        } catch (e) {
          debugPrint('No se pudo leer el esquema de la copia: $e');
          return;
        }
        for (final entry in reference.entries) {
          final columns = entry.value
              .intersection(sourceSchema[entry.key] ?? const {})
              .toList();
          if (columns.isEmpty) continue;
          await _copyTable(src, dest!, entry.key, columns);
        }
      });
      discarded = await _dropLooseRows(dest);
    } catch (e) {
      debugPrint('Falló la recuperación: $e');
      await dest?.close();
      return nothing(
        expectedProducts: expectedProducts,
        expectedSales: expectedSales,
      );
    }

    var products = 0;
    var sales = 0;
    var hasData = false;
    try {
      products = await BackupValidator.countActiveProducts(dest);
      sales =
          Sqflite.firstIntValue(
            await dest.rawQuery('SELECT COUNT(*) FROM sales'),
          ) ??
          0;
      hasData = await BackupValidator.hasData(dest);
    } finally {
      await dest.close();
    }
    if (!hasData || !(await BackupValidator.verifyDeep(out)).isValid) {
      return nothing(
        expectedProducts: expectedProducts,
        expectedSales: expectedSales,
      );
    }
    return RepairResult._(
      dir,
      file: out,
      products: products,
      sales: sales,
      expectedProducts: expectedProducts,
      expectedSales: expectedSales,
      discarded: discarded,
    );
  }

  static const _magic = 'SQLite format 3';

  /// Si la cabecera de 100 bytes está borrada (sin la firma de SQLite), pone
  /// en la copia de trabajo la de una BD nueva, con el número de páginas a 0
  /// para que SQLite lo calcule por el tamaño del archivo.
  static Future<void> _patchHeader(File broken, Directory dir) async {
    try {
      final bytes = await broken.readAsBytes();
      if (bytes.length < 4096 || bytes.length % 4096 != 0) return;
      if (String.fromCharCodes(bytes.sublist(0, _magic.length)) == _magic) {
        return;
      }
      final templatePath = join(dir.path, 'template.db');
      final template = await openDatabase(templatePath, singleInstance: false);
      await template.execute('CREATE TABLE t (x)');
      await template.close();
      final header = (await File(templatePath).readAsBytes()).sublist(0, 100);
      if (header[16] * 256 + header[17] != 4096) return;
      header.fillRange(28, 32, 0);
      bytes.setRange(0, 100, header);
      await broken.writeAsBytes(bytes, flush: true);
    } catch (e) {
      debugPrint('No se pudo rehacer la cabecera: $e');
    }
  }

  static Future<int?> _tryCount(Future<int> Function() count) async {
    try {
      return await count();
    } catch (_) {
      return null;
    }
  }

  static Future<void> _withReadOnly(
    File file,
    Future<void> Function(Database db) action,
  ) async {
    Database? db;
    try {
      db = await openDatabase(file.path, readOnly: true, singleInstance: false);
      await action(db);
    } catch (e) {
      debugPrint('No se pudo leer ${basename(file.path)}: $e');
    } finally {
      await db?.close();
    }
  }

  /// Una copia de [broken] migrada al esquema actual (columnas con los
  /// nombres de ahora); si la migración falla, [broken] tal cual.
  static Future<File> _migratedOrBroken(File broken, Directory dir) async {
    final migrated = File(join(dir.path, 'migrated.db'));
    Database? db;
    try {
      await broken.copy(migrated.path);
      db = await openDatabase(
        migrated.path,
        version: DatabaseHelper.schemaVersion,
        singleInstance: false,
        onUpgrade: (db, oldVersion, newVersion) =>
            DatabaseMigrationRunner.upgrade(
              oldVersion: oldVersion,
              execute: (sql) => db.execute(sql),
              query: (sql) => db.rawQuery(sql),
            ),
      );
      await db.close();
      return migrated;
    } catch (e) {
      debugPrint('No se pudo migrar la copia dañada: $e');
      await db?.close();
      return broken;
    }
  }

  /// Copia las filas legibles de [table] por tramos de `rowid`; ante un error
  /// sigue fila a fila y salta hacia delante las partes que no se leen.
  static Future<void> _copyTable(
    Database src,
    Database dest,
    String table,
    List<String> columns,
  ) async {
    final columnList = columns.map((c) => '"$c"').join(', ');
    final select =
        'SELECT rowid AS __rid, $columnList FROM "$table" '
        'WHERE rowid > ? ORDER BY rowid LIMIT';
    var last = -9007199254740991;
    while (true) {
      List<Map<String, Object?>> rows;
      try {
        rows = await src.rawQuery('$select $_chunk', [last]);
      } catch (_) {
        final next = await _nextReadable(src, select, last);
        if (next == null) break;
        rows = [next];
      }
      if (rows.isEmpty) break;
      final batch = dest.batch();
      for (final row in rows) {
        batch.insert(
          table,
          Map.of(row)..remove('__rid'),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      // Una fila que no cabe (p. ej. NOT NULL sin valor) se salta
      await batch.commit(noResult: true, continueOnError: true);
      last = rows.last['__rid'] as int;
    }
  }

  static Future<Map<String, Object?>?> _nextReadable(
    Database src,
    String select,
    int after,
  ) async {
    var from = after;
    var step = 1;
    for (var skips = 0; skips < _maxSkips; skips++) {
      try {
        final rows = await src.rawQuery('$select 1', [from]);
        return rows.isEmpty ? null : rows.first;
      } catch (_) {
        from += step;
        step = min(step * 2, 4096);
      }
    }
    return null;
  }

  /// Quita las filas que apuntan a otras que no existen, hasta que no quede
  /// ninguna (al quitar un ticket pueden quedar sueltas sus líneas).
  static Future<int> _dropLooseRows(Database db) async {
    var dropped = 0;
    for (var pass = 0; pass < 20; pass++) {
      final loose = await db.rawQuery('PRAGMA foreign_key_check');
      if (loose.isEmpty) break;
      final seen = <String>{};
      for (final row in loose) {
        final table = row['table'] as String;
        final rowid = row['rowid'];
        if (rowid == null || !seen.add('$table:$rowid')) continue;
        dropped += await db.rawDelete('DELETE FROM "$table" WHERE rowid = ?', [
          rowid,
        ]);
      }
    }
    return dropped;
  }
}
