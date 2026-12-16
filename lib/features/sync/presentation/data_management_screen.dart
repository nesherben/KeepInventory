import '../../../core/shared_widgets/app_side_rail.dart';
import '../../../core/shared_widgets/coach_marks.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'widgets/slide_to_trash_sheet.dart';

import '../../../core/shared_widgets/app_ui.dart';
import '../../../core/shared_widgets/equal_height_row.dart';

import 'package:restart_app/restart_app.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/shared_widgets/app_alerts.dart';
import '../../../core/services/backup_coordinator.dart';
import '../../../core/services/database_backup_service.dart';
import '../../../core/services/drive_backup_service.dart';
import '../../../core/services/local_backup_service.dart';
import 'backup_restore_flow.dart';
import 'sync_screen.dart';
import '../../export/presentation/export_screen.dart';
import 'widgets/settings_group.dart';
import 'widgets/auto_backup_section.dart';
import 'widgets/drive_backup_section.dart';

import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';

class DataManagementScreen extends StatefulWidget {
  const DataManagementScreen({super.key});

  @override
  State<DataManagementScreen> createState() => _DataManagementScreenState();
}

class _DataManagementScreenState extends State<DataManagementScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  double? _startX;
  double? _startY;

  bool _isImporting = false;
  bool _isDeleting = false;

  // Guía de la pantalla (mini tutorial): elementos que se iluminan
  final _syncKey = GlobalKey();
  final _backupKey = GlobalKey();

  List<CoachStep> _guideSteps() => [
    CoachStep(target: _syncKey, text: context.l10n.coachDataSync),
    CoachStep(
      target: _backupKey,
      text: DriveBackupService.isConfigured
          ? context.l10n.coachDataBackup
          : context.l10n.coachDataBackupNoDrive,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) CoachGuide.showOnce(context, 'data', _guideSteps);
    });
  }

  /// "Hacer una copia antes" de borrar: copia en la carpeta de siempre.
  Future<void> _copyBeforeDelete() async {
    final result = await LocalBackupService.createBackup(force: true);
    await BackupCoordinator.refresh();
    if (!mounted) return;
    final l10n = context.l10n;
    switch (result.status) {
      case LocalBackupStatus.created:
        AppAlerts.showSuccess(context, l10n.backupNowDone);
      case LocalBackupStatus.empty:
      case LocalBackupStatus.unchanged:
        AppAlerts.showInfo(context, l10n.backupNowEmpty);
      case LocalBackupStatus.failed:
        AppAlerts.showError(context, l10n.backupNowFailed);
    }
  }

  Future<void> _handleImport() async {
    if (_isImporting) return;
    setState(() => _isImporting = true);

    AppAlerts.showWarning(context, context.l10n.restorePrompt);

    final result = await DatabaseBackupService.importDatabase();
    if (!mounted) {
      // Pantalla cerrada a mitad: no se deja un backup sin versión a medias
      if (result.status == BackupImportStatus.unknownVersion) {
        await DatabaseBackupService.rollbackPendingImport();
      }
      return;
    }
    setState(() => _isImporting = false);
    final l10n = context.l10n;

    switch (result.status) {
      case BackupImportStatus.restored:
        // Copia de otra versión (anterior): se actualiza al abrirla
        if (result.backupVersion != result.appVersion &&
            result.backupVersion != null) {
          AppAlerts.showInfo(
            context,
            l10n.backupRestoreOlderVersion(result.backupVersion!),
          );
        }
        _showRestartDialog();
      case BackupImportStatus.failed:
        // Dañado: se puede intentar salvar lo legible (BKP-019)
        final rejected = result.rejectedFile;
        if (rejected != null) {
          await offerRepair(context, rejected, deleteSourceAfter: true);
        } else {
          AppAlerts.showWarning(context, l10n.restoreFailed);
        }
      case BackupImportStatus.versionMismatch:
        await _showVersionDialog(
          l10n.versionMismatchTitle,
          l10n.backupVersionMismatch(
            result.backupVersion ?? '?',
            result.appVersion ?? '?',
          ),
        );
      case BackupImportStatus.unknownVersion:
        // Backup sin versión (anterior a 1.14.1): se deja elegir
        final restore = await _showVersionDialog(
          l10n.backupVersionUnknownTitle,
          l10n.backupVersionUnknown(result.appVersion ?? '?'),
          confirmLabel: l10n.backupRestoreAnyway,
        );
        if (restore) {
          await DatabaseBackupService.confirmPendingImport();
          if (mounted) _showRestartDialog();
        } else {
          await DatabaseBackupService.rollbackPendingImport();
          if (mounted) AppAlerts.showInfo(context, l10n.backupNotRestored);
        }
    }
  }

  /// Aviso de versión. Con [confirmLabel] pregunta (true = confirmar);
  /// sin él es solo informativo.
  Future<bool> _showVersionDialog(
    String title,
    String message, {
    String? confirmLabel,
  }) async {
    final result = await showAppDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.system_update_outlined,
          color: Theme.of(context).colorScheme.error,
        ),
        title: Text(title),
        content: Text(message),
        actions: [
          if (confirmLabel != null)
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.l10n.cancel),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context, confirmLabel != null),
            child: Text(confirmLabel ?? context.l10n.understood),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _confirmDatabaseDeletion() async {
    if (_isImporting || _isDeleting) return;

    final firstConfirmation = await showAppDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(
          Icons.warning_amber_rounded,
          color: Theme.of(context).colorScheme.error,
        ),
        title: Text(context.l10n.databaseDeleteTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.databaseDeleteWarning),
            const SizedBox(height: 8),
            Text(
              DriveBackupService.isConfigured
                  ? context.l10n.databaseDeleteKeepsBackups
                  : context.l10n.databaseDeleteKeepsBackupsNoDrive,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            // Antes de borrar todo, la opción de guardar una copia
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, 'export'),
              icon: const Icon(Icons.save_alt, size: 18),
              label: Text(context.l10n.databaseExportFirst),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, 'continue'),
            child: Text(context.l10n.databaseDeleteContinue),
          ),
        ],
      ),
    );

    if (!mounted) return;
    if (firstConfirmation == 'export') {
      // "Hacer una copia antes": se copia y no se borra nada
      await _copyBeforeDelete();
      return;
    }
    if (firstConfirmation != 'continue') return;

    final finalConfirmation = await showAppDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const DeleteWarningIcon(icon: Icons.delete_forever),
        title: Text(context.l10n.databaseDeleteFinalTitle),
        content: Text(context.l10n.databaseDeleteFinalWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.databaseDeleteConfirm),
          ),
        ],
      ),
    );

    if (finalConfirmation != true || !mounted) return;

    // Tercer paso: arrastrar la base de datos a la papelera
    final thrownAway = await showSlideToTrashSheet(context);
    if (!thrownAway || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await DatabaseHelper.instance.deleteDatabaseFile();
      if (!mounted) return;
      setState(() => _isDeleting = false);
      _showDatabaseDeletedDialog();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      AppAlerts.showError(context, context.l10n.databaseDeleteFailure);
    }
  }

  void _showDatabaseDeletedDialog() {
    showAppDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.databaseDeletedTitle),
        content: Text(context.l10n.databaseDeletedMessage),
        actions: [
          FilledButton(
            onPressed: Restart.restartApp,
            child: Text(context.l10n.restartNow),
          ),
        ],
      ),
    );
  }

  void _showRestartDialog() => showRestoredDialog(context);

  /// Una fila de la rejilla de tablet: dos columnas con la misma altura.
  /// Si una sobra, el hueco se reparte entre sus bloques para que el último
  /// acabe a ras del de la otra columna.
  Widget _gridRow({required List<Widget> left, required List<Widget> right}) =>
      EqualHeightRow(
        gap: AppSpacing.xl,
        children: [
          StretchColumn(children: left),
          StretchColumn(children: right),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final busy = _isImporting || _isDeleting;
    final width = MediaQuery.sizeOf(context).width;
    final page = AppSpacing.page(context);
    // Tablet: dos columnas desde arriba. Izquierda, la copia (estado y copia
    // diaria); derecha, QR, Drive, exportar y restaurar. Borrar, al final.
    final twoColumns = width >= 840;
    final side = math.max(page, (width - (twoColumns ? 1100 : 720)) / 2);
    final bottom = page + MediaQuery.paddingOf(context).bottom;

    final syncSection = KeyedSubtree(
      key: _syncKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DataSectionLabel(context.l10n.dataSyncSection, first: true),
          _SyncCard(
            onTap: busy
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SyncScreen()),
                  ),
          ),
        ],
      ),
    );
    final backupSection = AutoBackupSection(
      enabled: !busy,
      onPickFile: _handleImport,
    );
    final backupStatusSection = AutoBackupSection(
      key: const ValueKey('backup-status'),
      enabled: !busy,
      onPickFile: _handleImport,
      showLocalBackups: false,
      firstLabel: true,
    );
    final localBackupSection = AutoBackupSection(
      key: const ValueKey('local-backups'),
      enabled: !busy,
      onPickFile: _handleImport,
      showStatusCard: false,
      showRestore: false,
    );
    final restoreSection = AutoBackupSection(
      key: const ValueKey('restore'),
      enabled: !busy,
      onPickFile: _handleImport,
      showStatusCard: false,
      showAutoCopy: false,
    );
    // Exportar a Excel, PDF o CSV para leer (EXP-001)
    final exportSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DataSectionLabel(context.l10n.dataExportSection),
        SettingsGroup(
          children: [
            SettingsRow(
              icon: Icons.ios_share,
              title: context.l10n.exportTitle,
              subtitle: context.l10n.dataExportRowHint,
              onTap: busy ? null : () => ExportScreen.open(context),
            ),
          ],
        ),
      ],
    );
    final dangerSection = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DataSectionLabel(context.l10n.dataDangerSection),
        SettingsGroup(
          borderColor: Theme.of(context).colorScheme.error
              .withValues(alpha: 0.35),
          children: [
            SettingsRow(
              icon: Icons.delete_forever_outlined,
              title: context.l10n.databaseDeleteTitle,
              subtitle: context.l10n.databaseDeleteDescription,
              loading: _isDeleting,
              danger: true,
              onTap: busy ? null : _confirmDatabaseDeletion,
            ),
          ],
        ),
      ],
    );

    final Widget body = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, page, side, bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Rejilla por filas: cada fila empieza a la misma altura en las dos
          // columnas y, en la primera, «Exportar» acaba al pie del estado.
          if (twoColumns) ...[
            _gridRow(
              left: [KeyedSubtree(key: _backupKey, child: backupStatusSection)],
              right: [syncSection, exportSection],
            ),
            _gridRow(left: [localBackupSection], right: [restoreSection]),
            // Con Drive (play) la última fila es Drive | borrar; sin él, el
            // borrado va solo a ancho completo.
            if (DriveBackupService.isConfigured)
              _gridRow(
                left: [DriveBackupSection(enabled: !busy)],
                right: [dangerSection],
              )
            else
              dangerSection,
          ],
          if (!twoColumns) ...[
            syncSection,
            KeyedSubtree(key: _backupKey, child: backupSection),
            if (DriveBackupService.isConfigured)
              DriveBackupSection(enabled: !busy),
            exportSection,
            dangerSection,
          ],
        ],
      ),
    );

    return Listener(
      onPointerDown: (event) {
        _startX = event.position.dx;
        _startY = event.position.dy;
      },
      onPointerMove: (event) {
        if (_startX == null || _startY == null) return;
        final dx = event.position.dx - _startX!;
        final dy = event.position.dy - _startY!;

        if (!CoachMarks.isShowing && dx > 50 && dy.abs() < 30) {
          _startX = null;
          _startY = null;
          _scaffoldKey.currentState?.openDrawer();
        }
      },
      onPointerUp: (_) {
        _startX = null;
        _startY = null;
      },
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(context.l10n.dataManagementTitle),
          actions: [
            HelpButton(
              onPressed: () => CoachGuide.replay(context, 'data', _guideSteps),
            ),
          ],
        ),
        drawer: appDrawer(context),
        body: body,
      ),
    );
  }
}

/// Tarjeta destacada de la sincronización por QR: lo más usado en ferias.
class _SyncCard extends StatelessWidget {
  const _SyncCard({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Función clave: fila destacada (más grande) y teñida
    return SettingsGroup(
      borderColor: colors.primary.withValues(alpha: 0.4),
      color: Color.alphaBlend(
        colors.primary.withValues(alpha: 0.06),
        Theme.of(context).cardColor,
      ),
      children: [
        SettingsRow(
          icon: Icons.qr_code_2,
          title: context.l10n.syncByQrTitle,
          subtitle: context.l10n.syncByQrRowHint,
          prominent: true,
          onTap: onTap,
        ),
      ],
    );
  }
}
