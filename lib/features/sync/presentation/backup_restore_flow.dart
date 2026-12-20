import 'dart:io';

import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';
import 'package:restart_app/restart_app.dart';

import '../../../core/services/backup_repair_service.dart';
import '../../../core/services/backup_restore_service.dart';
import '../../../core/services/app_preferences.dart';
import '../../../core/services/backup_summary.dart';
import '../../../core/services/backup_validator.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/services/drive_backup_service.dart';
import '../../../core/services/local_backup_service.dart';
import '../../../core/shared_widgets/app_alerts.dart';
import 'widgets/restore_confirm_dialog.dart';

import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';

/// Ejecuta una operación de datos bloqueando navegación e interacción.
Future<T> runWithBlockingProgress<T>(
  BuildContext context, {
  required String title,
  required Future<T> Function(void Function(double) reportProgress) task,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final progress = ValueNotifier<double?>(null);
  final dialog = showAppDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(title),
        content: ValueListenableBuilder<double?>(
          valueListenable: progress,
          builder: (context, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: value),
              if (value != null) ...[
                const SizedBox(height: 12),
                Text('${(value * 100).round()}%'),
              ],
            ],
          ),
        ),
      ),
    ),
  );
  try {
    return await task((value) => progress.value = value.clamp(0.0, 1.0));
  } finally {
    if (navigator.mounted && navigator.canPop()) navigator.pop();
    await dialog;
    progress.dispose();
  }
}

/// Diálogo "datos restaurados": hay que reiniciar para abrir la BD nueva.
Future<void> showRestoredDialog(BuildContext context) {
  return showAppDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.databaseRestoredTitle),
      content: Text(context.l10n.databaseRestoredMessage),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
          onPressed: Restart.restartApp,
          child: Text(context.l10n.restartNow),
        ),
      ],
    ),
  );
}

/// Valida [file], pide confirmación (con fecha y resumen) y lo restaura.
/// Antes de sustituir los datos se guarda una copia de los actuales.
/// [date] es la fecha que se muestra (la de Drive; la del archivo si es null).
/// [deleteAfter] indica que es una descarga temporal de Drive: se borra al
/// terminar y la restauración cuenta como copia de Drive, no del móvil.
/// [confirmed] es lo que el usuario ya confirmó antes de descargar (BKP-020):
/// solo se vuelve a preguntar si la copia lleva otra cosa.
/// Devuelve true si se restauró (y queda el diálogo de reinicio abierto).
Future<bool> confirmAndRestore(
  BuildContext context,
  File file, {
  DateTime? date,
  bool deleteAfter = false,
  BackupSummary? confirmed,
}) async {
  try {
    return await _confirmAndRestore(
      context,
      file,
      date: date,
      fromDrive: deleteAfter,
      confirmed: confirmed,
    );
  } finally {
    // Descarga temporal de Drive: no se deja en el móvil
    if (deleteAfter) {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
  }
}

Future<bool> _confirmAndRestore(
  BuildContext context,
  File file, {
  DateTime? date,
  required bool fromDrive,
  BackupSummary? confirmed,
}) async {
  final info = await BackupValidator.inspect(file);
  if (!context.mounted) return false;
  if (!info.isValid) {
    // Dañada: se puede intentar salvar lo legible (BKP-019)
    if (info.problem == BackupProblem.corrupt) {
      return offerRepair(context, file);
    }
    final message = info.problem == BackupProblem.newer
        ? context.l10n.backupRestoreNewer
        : context.l10n.backupRestoreInvalid;
    AppAlerts.showError(context, message);
    return false;
  }

  if (confirmed == null || !confirmed.sameContent(info.summary)) {
    final accepted = await _confirmRestore(
      context,
      info.summary,
      date: date ?? info.modified,
    );
    if (!accepted || !context.mounted) return false;
  }

  final result = await runWithBlockingProgress(
    context,
    title: context.l10n.backupOperationRestoring,
    task: (_) async {
      final result = await BackupRestoreService.restoreFrom(file);
      if (result.status == RestoreStatus.restored) {
        await AppPreferences.markTutorialSeen();
        final signature = await LocalBackupService.currentSignature();
        if (signature != null) {
          final at = (date ?? info.modified).millisecondsSinceEpoch;
          if (fromDrive) {
            await AppPreferences.recordDriveBackup(at, signature);
          } else {
            await AppPreferences.recordLocalBackup(at, signature);
          }
        }
      }
      return result;
    },
  );
  if (!context.mounted) return false;
  switch (result.status) {
    case RestoreStatus.restored:
      await showRestoredDialog(context);
      return true;
    case RestoreStatus.invalid:
      // No pasó la comprobación a fondo (BKP-017): se ofrece recuperar
      if (result.info?.problem == BackupProblem.corrupt) {
        return offerRepair(context, file);
      }
      AppAlerts.showError(context, context.l10n.backupRestoreInvalid);
    case RestoreStatus.newer:
      AppAlerts.showError(context, context.l10n.backupRestoreNewer);
    case RestoreStatus.failed:
      AppAlerts.showError(context, context.l10n.restoreFailed);
  }
  return false;
}

/// Compara [backup] con los datos actuales y pide confirmación.
Future<bool> _confirmRestore(
  BuildContext context,
  BackupSummary backup, {
  required DateTime date,
  int? downloadBytes,
}) async {
  final current = await BackupValidator.currentSummary();
  if (!context.mounted) return false;
  return showRestoreConfirmDialog(
    context,
    comparison: BackupComparison(current: current, backup: backup),
    date: date,
    downloadBytes: downloadBytes,
  );
}

/// Copia dañada (BKP-019): ofrece salvar lo que se pueda leer en una BD nueva,
/// enseña lo recuperado y, si el usuario quiere, lo restaura. El archivo
/// original no se toca; con [deleteSourceAfter] (temporal de la caché) se
/// borra al terminar. Devuelve true si se restauró.
Future<bool> offerRepair(
  BuildContext context,
  File source, {
  bool deleteSourceAfter = false,
}) async {
  try {
    final wants = await showAppDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        return AlertDialog(
          icon: Icon(
            Icons.healing,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(l10n.repairDamagedTitle),
          content: Text(l10n.repairDamagedMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.close),
            ),
            FilledButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.repairTry),
            ),
          ],
        );
      },
    );
    if (wants != true || !context.mounted) return false;
    final result = await runWithBlockingProgress(
      context,
      title: context.l10n.repairProgress,
      task: (_) => BackupRepairService.repair(source),
    );
    // El origen ya no hace falta: se borra antes de que un reinicio lo impida
    if (deleteSourceAfter) await _deleteQuietly(source);
    try {
      if (!context.mounted) return false;
      if (!result.hasData) {
        AppAlerts.showError(context, context.l10n.repairNothing);
        return false;
      }
      if (!await showRepairSummary(context, result) || !context.mounted) {
        return false;
      }
      final status = await runWithBlockingProgress(
        context,
        title: context.l10n.backupOperationRestoring,
        task: (_) async {
          final restored = await BackupRestoreService.restoreFrom(result.file!);
          // Lo recuperado no está guardado en ninguna copia: no se anota
          if (restored.status == RestoreStatus.restored) {
            await AppPreferences.markTutorialSeen();
          }
          return restored.status;
        },
      );
      // restoreFrom ya copió la BD recuperada: los temporales sobran, y tras
      // el diálogo de reinicio no habría ocasión de borrarlos
      await result.dispose();
      if (!context.mounted) return false;
      switch (status) {
        case RestoreStatus.restored:
          await showRestoredDialog(context);
          return true;
        case RestoreStatus.invalid:
        case RestoreStatus.newer:
          AppAlerts.showError(context, context.l10n.backupRestoreInvalid);
        case RestoreStatus.failed:
          AppAlerts.showError(context, context.l10n.restoreFailed);
      }
      return false;
    } finally {
      await result.dispose();
    }
  } finally {
    if (deleteSourceAfter) await _deleteQuietly(source);
  }
}

Future<void> _deleteQuietly(File file) async {
  try {
    if (await file.exists()) await file.delete();
  } catch (_) {}
}

/// Resumen de lo recuperado; true si el usuario decide restaurarlo.
Future<bool> showRepairSummary(
  BuildContext context,
  RepairResult result,
) async {
  final confirmed = await showAppDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      final colors = Theme.of(context).colorScheme;
      final known =
          result.expectedProducts != null && result.expectedSales != null;
      return AlertDialog(
        icon: Icon(Icons.healing, color: colors.primary),
        title: Text(l10n.repairResultTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              known
                  ? l10n.repairSummary(
                      result.products,
                      result.expectedProducts!,
                      result.sales,
                      result.expectedSales!,
                    )
                  : l10n.repairSummaryKnownOnly(result.products, result.sales),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            if (result.discarded > 0) ...[
              const SizedBox(height: 12),
              Text(l10n.repairDiscarded(result.discarded)),
            ],
            const SizedBox(height: 12),
            Text(
              l10n.repairReplaceNote,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.repairRestore),
          ),
        ],
      );
    },
  );
  return confirmed == true;
}

/// Mensaje para un fallo de Drive (cancelado, sin conexión, sin configurar…).
void showDriveError(BuildContext context, Object error) {
  if (!context.mounted) return;
  final l10n = context.l10n;
  final failure = error is DriveException ? error.failure : DriveFailure.failed;
  switch (failure) {
    case DriveFailure.cancelled:
      AppAlerts.showInfo(context, l10n.driveSignInCancelled);
    case DriveFailure.offline:
      AppAlerts.showWarning(context, l10n.driveErrorOffline);
    case DriveFailure.notConfigured:
      AppAlerts.showInfo(context, l10n.driveNotConfiguredBody);
    case DriveFailure.failed:
      AppAlerts.showError(context, l10n.driveErrorGeneric);
  }
}

/// Restaura la copia de Drive: inicia sesión si hace falta, enseña lo que
/// lleva, pide confirmación, la baja y la restaura. Si se subió sin resumen,
/// la confirmación va después de bajarla (BKP-020). Devuelve true si se
/// restauró.
Future<bool> restoreFromDrive(
  BuildContext context, {
  DriveBackupService? service,
}) async {
  service ??= DriveBackupService();
  try {
    if (AppPreferences.driveEmail == null) await DriveBackupService.signIn();
    final info = await service.findBackup();
    if (!context.mounted) return false;
    if (info == null) {
      AppAlerts.showInfo(context, context.l10n.driveNoBackups);
      return false;
    }
    final summary = info.summary;
    if (summary != null) {
      if (summary.schemaVersion > DatabaseHelper.schemaVersion) {
        AppAlerts.showError(context, context.l10n.backupRestoreNewer);
        return false;
      }
      final accepted = await _confirmRestore(
        context,
        summary,
        date: info.modified,
        downloadBytes: info.sizeBytes,
      );
      if (!accepted || !context.mounted) return false;
    }
    final drive = service;
    final file = await runWithBlockingProgress(
      context,
      title: context.l10n.backupOperationDownloading,
      task: (reportProgress) =>
          drive.download(info, onProgress: reportProgress),
    );
    if (!context.mounted) return false;
    return await confirmAndRestore(
      context,
      file,
      date: info.modified,
      deleteAfter: true,
      confirmed: summary,
    );
  } catch (e) {
    if (context.mounted) showDriveError(context, e);
    return false;
  }
}
