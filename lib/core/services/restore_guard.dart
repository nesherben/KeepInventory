import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import 'backup_validator.dart';
import 'local_backup_service.dart';

/// Arranque vigilado tras sustituir la BD por una de fuera (BKP-018).
///
/// Antes de sustituirla se guarda una copia propia de la BD actual (no es una
/// copia del usuario: no se lista ni se rota) y una marca en las preferencias
/// (nunca en la BD, que es lo que se sustituye). En el siguiente arranque, si
/// la BD nueva no abre o no se lee, se vuelve sola a esa copia.
class RestoreGuard {
  const RestoreGuard._();

  static const prefKey = 'restore_guard';
  static const armedValue = 'armed';

  /// No había datos válidos que guardar: la vuelta atrás deja la app sin BD.
  static const armedEmptyValue = 'armed_empty';
  static const fileName = 'keepinventory_guard.db';

  /// La copia que llega tiene datos: si tras arrancar la BD sale vacía (p. ej.
  /// Android borró el archivo al verlo dañado y creó uno nuevo), no arrancó.
  static const expectDataKey = 'restore_guard_expect_data';

  static Future<File> _databaseFile(File? database) async =>
      database ?? await LocalBackupService.databaseFile();

  static File _guardFileFor(File database) =>
      File(join(database.parent.path, fileName));

  /// Guarda la BD actual y deja la marca puesta. Se llama con la conexión ya
  /// cerrada, justo antes de sustituir el archivo. Si lanza, quien la llama
  /// debe abortar sin tocar la BD. [expectData]: la copia que llega tiene
  /// datos (ver [markExpectsData]).
  static Future<void> arm({File? database, bool expectData = false}) async {
    final db = await _databaseFile(database);
    final guard = _guardFileFor(db);
    if (await guard.exists()) await guard.delete();
    var value = armedEmptyValue;
    if (await db.exists() && (await BackupValidator.inspect(db)).isValid) {
      try {
        await db.copy(guard.path);
      } catch (_) {
        if (await guard.exists()) await guard.delete();
        rethrow;
      }
      value = armedValue;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(prefKey, value)) {
      if (await guard.exists()) await guard.delete();
      throw StateError('No se pudo guardar la marca de vigilancia');
    }
    if (expectData) await markExpectsData();
  }

  /// Anota que la copia instalada tiene datos (cuando se sabe después de
  /// armar, como al elegir un archivo).
  static Future<void> markExpectsData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(expectDataKey, true);
  }

  static Future<bool> expectsData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs.getBool(expectDataKey) ?? false;
  }

  static Future<bool> isArmed() async {
    final prefs = await SharedPreferences.getInstance();
    // Sin caché: la marca la puso otra ejecución de la app
    await prefs.reload();
    return prefs.getString(prefKey) != null;
  }

  /// Arranque correcto (o vuelta atrás hecha): se quita la marca y la copia.
  static Future<void> disarm({File? database}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefKey);
    await prefs.remove(expectDataKey);
    try {
      final guard = _guardFileFor(await _databaseFile(database));
      if (await guard.exists()) await guard.delete();
    } catch (e) {
      debugPrint('No se pudo borrar la copia de vigilancia: $e');
    }
  }

  /// Comprueba la BD ya abierta: todas las tablas y columnas y lectura entera.
  /// Solo lee, así que no cambia la firma de cambios (BKP-015).
  static Future<void> verifyLive(DatabaseExecutor db) async {
    final problem = await BackupValidator.checkSchemaAndRead(db);
    if (problem != null) throw StateError('BD restaurada no válida: $problem');
    if (await expectsData() && !await BackupValidator.hasData(db)) {
      throw StateError('La BD restaurada ha quedado vacía');
    }
  }

  /// Vuelve a los datos de antes de restaurar: cierra la conexión, borra la
  /// BD y sus restos y pone la copia guardada (o ninguna, si no había datos).
  /// Quita la marca.
  static Future<void> rollBack({File? database}) async {
    await DatabaseHelper.instance.resetDatabase();
    final db = await _databaseFile(database);
    final guard = _guardFileFor(db);
    for (final suffix in const ['', '-journal', '-wal', '-shm']) {
      final file = File('${db.path}$suffix');
      if (await file.exists()) await file.delete();
    }
    if (await guard.exists()) await guard.copy(db.path);
    await disarm(database: db);
  }
}
