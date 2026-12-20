import 'dart:async';
import 'dart:io';

import 'package:keepinventory/core/services/backup_summary.dart';

/// Copia guardada en Drive.
class DriveBackupInfo {
  const DriveBackupInfo({
    required this.id,
    required this.modified,
    required this.sizeBytes,
    this.summary,
  });

  final String id;
  final DateTime modified;
  final int sizeBytes;
  final BackupSummary? summary;
}

enum DriveFailure {
  /// Esta versión no incluye Google Drive.
  notConfigured,

  /// El usuario canceló el inicio de sesión o el permiso.
  cancelled,

  /// Sin conexión.
  offline,

  /// Cualquier otro fallo.
  failed,
}

class DriveException implements Exception {
  const DriveException(this.failure, [this.detail]);

  final DriveFailure failure;
  final String? detail;

  @override
  String toString() => 'DriveException($failure, $detail)';
}

/// La copia en Google Drive solo está en la versión de Google Play. En esta
/// versión no hay Drive: la sección no se muestra y cualquier llamada falla
/// con [DriveFailure.notConfigured].
class DriveBackupService {
  DriveBackupService();

  static const fileName = 'keepinventory_backup.db';

  static bool get isConfigured => false;

  static Future<String> signIn() async =>
      throw const DriveException(DriveFailure.notConfigured);

  static Future<void> signOut() async {}

  Future<DriveBackupInfo?> findBackup({bool promptIfNecessary = true}) async =>
      throw const DriveException(DriveFailure.notConfigured);

  Future<DriveBackupInfo> upload({
    void Function(double progress)? onProgress,
  }) async => throw const DriveException(DriveFailure.notConfigured);

  Future<File> download(
    DriveBackupInfo info, {
    void Function(double progress)? onProgress,
  }) async => throw const DriveException(DriveFailure.notConfigured);
}
