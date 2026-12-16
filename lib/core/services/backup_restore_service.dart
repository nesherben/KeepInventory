import 'dart:io';

import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import 'backup_validator.dart';
import 'local_backup_service.dart';
import 'restore_guard.dart';
import 'sync_service.dart';

enum RestoreStatus {
  /// Datos sustituidos: hay que reiniciar la app.
  restored,

  /// El archivo está dañado o no es una copia de KeepInventory.
  invalid,

  /// La copia es de una versión de la app más nueva que esta.
  newer,

  /// Falló al copiar: los datos actuales siguen como estaban.
  failed,
}

class RestoreResult {
  const RestoreResult(this.status, {this.info, this.savedBefore});

  final RestoreStatus status;
  final BackupInfo? info;

  /// Copia de los datos que había antes de restaurar (null si estaba vacía).
  final File? savedBefore;
}

/// Sustituye la base de datos por una copia (local o bajada de Drive).
///
/// Antes valida la copia, y guarda una copia persistente de los datos actuales
/// para poder deshacer una restauración equivocada.
class BackupRestoreService {
  const BackupRestoreService._();

  static Future<RestoreResult> restoreFrom(File source) async {
    final dbFile = await LocalBackupService.databaseFile();
    final temp = File('${dbFile.path}.restore');
    BackupInfo info;
    try {
      // Se comprueba a fondo (BKP-017) y se migra un temporal: si algo falla,
      // la BD actual ni se ha cerrado
      if (await temp.exists()) await temp.delete();
      await source.copy(temp.path);
      info = await BackupValidator.verifyDeep(temp);
    } catch (e) {
      debugPrint('No se pudo preparar la copia: $e');
      await _deleteTemp(temp);
      return const RestoreResult(RestoreStatus.failed);
    }
    if (!info.isValid) {
      await _deleteTemp(temp);
      return RestoreResult(
        info.problem == BackupProblem.newer
            ? RestoreStatus.newer
            : RestoreStatus.invalid,
        info: info,
      );
    }

    File? saved;
    var armed = false;
    try {
      // Una restauración no puede cruzarse con un envío por sincronización
      await SyncService.stopServer();
      await DatabaseHelper.instance.resetDatabase();
      // Vigilancia del siguiente arranque (BKP-018); si falla, no se sigue
      await RestoreGuard.arm(database: dbFile, expectData: !info.isEmpty);
      armed = true;
      try {
        saved = await LocalBackupService.saveBeforeRestore();
      } catch (e) {
        // Si la BD actual ni se puede leer (p. ej. al rescatar desde la
        // pantalla de error), no hay nada que guardar: se sigue sin copia
        if (await dbFile.exists() &&
            (await BackupValidator.inspect(dbFile)).isValid) {
          rethrow;
        }
        debugPrint('BD actual ilegible, se restaura sin copia previa: $e');
      }

      // Restos de la BD anterior que SQLite mezclaría con la nueva
      for (final suffix in const ['-journal', '-wal', '-shm']) {
        final leftover = File('${dbFile.path}$suffix');
        if (await leftover.exists()) await leftover.delete();
      }
      if (await dbFile.exists()) await dbFile.delete();
      await temp.rename(dbFile.path);
      return RestoreResult(
        RestoreStatus.restored,
        info: info,
        savedBefore: saved,
      );
    } catch (e) {
      debugPrint('Error al restaurar la copia: $e');
      await _deleteTemp(temp);
      await _putBack(saved);
      if (armed) await RestoreGuard.disarm(database: dbFile);
      return RestoreResult(RestoreStatus.failed, info: info);
    }
  }

  static Future<void> _deleteTemp(File temp) async {
    try {
      if (await temp.exists()) await temp.delete();
    } catch (_) {}
  }

  /// Si la restauración falla a medias, vuelven los datos de antes.
  static Future<void> _putBack(File? saved) async {
    try {
      final dbFile = await LocalBackupService.databaseFile();
      final temp = File('${dbFile.path}.restore');
      if (await temp.exists()) await temp.delete();
      if (saved != null && !await dbFile.exists()) {
        await saved.copy(dbFile.path);
      }
    } catch (e) {
      debugPrint('No se pudo devolver la BD anterior: $e');
    }
  }
}
