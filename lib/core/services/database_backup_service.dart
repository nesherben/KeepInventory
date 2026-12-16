import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import 'app_version.dart';
import 'backup_validator.dart';
import 'local_backup_service.dart';
import 'restore_guard.dart';

/// Resultado de restaurar un backup.
enum BackupImportStatus {
  /// Restaurado (misma versión de la app).
  restored,

  /// El usuario no eligió archivo o falló la copia: no ha cambiado nada.
  failed,

  /// El backup es de una versión de la app más nueva: se ha deshecho, no ha
  /// cambiado nada.
  versionMismatch,

  /// El backup no lleva versión (anterior a 1.14.1): queda pendiente de
  /// [DatabaseBackupService.confirmPendingImport] o
  /// [DatabaseBackupService.rollbackPendingImport].
  unknownVersion,
}

class BackupImportResult {
  const BackupImportResult(
    this.status, {
    this.backupVersion,
    this.appVersion,
    this.rejectedFile,
  });

  final BackupImportStatus status;
  final String? backupVersion;
  final String? appVersion;

  /// Copia temporal (en la caché) del archivo rechazado por dañado, para
  /// intentar recuperarlo (BKP-019). Quien la recibe la borra.
  final File? rejectedFile;
}

class DatabaseBackupService {
  static const platform = MethodChannel('com.example.keepinventory/database');

  static Future<String> _getDatabasePath() async {
    final databasesPath = await getDatabasesPath();
    return join(databasesPath, 'keepinventory.db');
  }

  /// Si antes de restaurar no había datos, deshacer = borrar el archivo.
  static bool _hadOriginal = true;

  static Future<File> _failsafeFile() async =>
      File(join(await getDatabasesPath(), 'keepinventory_restore_failsafe.db'));

  /// IMPORTAR / RESTAURAR. Se guarda una copia de los datos actuales y, tras
  /// restaurar, se comprueba a fondo el backup (BKP-017) y su versión; si no
  /// pasa, se vuelve a la copia.
  static Future<BackupImportResult> importDatabase() async {
    final dbFile = File(await _getDatabasePath());
    final failsafe = await _failsafeFile();
    try {
      // 1. Cerramos la conexión y guardamos una copia de los datos actuales
      await DatabaseHelper.instance.resetDatabase();
      if (await failsafe.exists()) await failsafe.delete();
      _hadOriginal = await dbFile.exists();
      if (_hadOriginal) await dbFile.copy(failsafe.path);
      // Copia persistente: el failsafe se borra al terminar, esta no
      try {
        await LocalBackupService.saveBeforeRestore();
      } catch (e) {
        debugPrint('No se pudo guardar la copia previa: $e');
      }
      // Vigilancia del siguiente arranque (BKP-018); si falla, no se sigue
      await RestoreGuard.arm(database: dbFile);

      // 2. Android sustituye el archivo por el backup elegido
      final bool success = await platform.invokeMethod('restoreDatabase');
      if (!success) {
        await _discardFailsafe();
        await RestoreGuard.disarm(database: dbFile);
        return const BackupImportResult(BackupImportStatus.failed);
      }

      // 3. Comprobación a fondo (BKP-017) sobre una copia temporal, sea de
      //    la versión que sea: si no pasa, vuelven los datos de antes
      final mine = await AppVersion.current();
      final theirs = await DatabaseHelper.readAppVersionOf(dbFile.path);
      final check = File('${dbFile.path}.check');
      final BackupInfo info;
      try {
        if (await check.exists()) await check.delete();
        await dbFile.copy(check.path);
        info = await BackupValidator.verifyDeep(check);
      } finally {
        if (await check.exists()) await check.delete();
      }
      if (!info.isValid) {
        final rejected = info.problem == BackupProblem.corrupt
            ? await _keepRejected(dbFile)
            : null;
        await rollbackPendingImport();
        return BackupImportResult(
          rejectedFile: rejected,
          info.problem == BackupProblem.newer
              ? BackupImportStatus.versionMismatch
              : BackupImportStatus.failed,
          backupVersion: theirs,
          appVersion: mine,
        );
      }
      if (!info.isEmpty) await RestoreGuard.markExpectsData();

      // 4. ¿De qué versión es el backup?
      switch (AppVersion.compare(theirs, mine)) {
        case VersionMatch.same:
        case VersionMatch.different:
          // Una copia más antigua se acepta y se migra al abrirla
          await _discardFailsafe();
          return BackupImportResult(
            BackupImportStatus.restored,
            backupVersion: theirs,
            appVersion: mine,
          );
        case VersionMatch.unknown:
          return BackupImportResult(
            BackupImportStatus.unknownVersion,
            appVersion: mine,
          );
      }
    } catch (e) {
      debugPrint('Error al importar: $e');
      await rollbackPendingImport();
      return const BackupImportResult(BackupImportStatus.failed);
    }
  }

  /// El usuario acepta restaurar un backup sin versión.
  static Future<void> confirmPendingImport() => _discardFailsafe();

  /// Deshace la restauración: vuelven los datos que había antes.
  static Future<void> rollbackPendingImport() async {
    final failsafe = await _failsafeFile();
    final dbFile = File(await _getDatabasePath());
    await DatabaseHelper.instance.resetDatabase();
    if (await failsafe.exists()) {
      await failsafe.copy(dbFile.path);
      await failsafe.delete();
    } else if (!_hadOriginal && await dbFile.exists()) {
      await dbFile.delete();
    }
    await RestoreGuard.disarm(database: dbFile);
  }

  /// Guarda en la caché el archivo elegido que se ha rechazado por dañado.
  static Future<File?> _keepRejected(File dbFile) async {
    try {
      final dir = await getTemporaryDirectory();
      final copy = File(
        join(dir.path, 'rechazada_${DateTime.now().millisecondsSinceEpoch}.db'),
      );
      return await dbFile.copy(copy.path);
    } catch (e) {
      debugPrint('No se pudo guardar el archivo rechazado: $e');
      return null;
    }
  }

  static Future<void> _discardFailsafe() async {
    final failsafe = await _failsafeFile();
    if (await failsafe.exists()) await failsafe.delete();
  }
}
