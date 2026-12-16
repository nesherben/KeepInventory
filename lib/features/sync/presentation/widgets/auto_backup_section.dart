import 'dart:async';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/config/app_flavor.dart';
import '../../../../core/services/app_preferences.dart';
import '../../../../core/services/background_limits_service.dart';
import '../../../../core/services/backup_coordinator.dart';
import '../../../../core/services/backup_scheduler.dart';
import '../../../../core/services/backup_validator.dart';
import '../../../../core/services/drive_backup_service.dart';
import '../../../../core/services/local_backup_service.dart';
import '../../../../core/shared_widgets/app_alerts.dart';
import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/backup_formatters.dart';
import '../backup_permission_flow.dart';
import '../backup_restore_flow.dart';
import 'settings_group.dart';
import '../../../../core/services/feedback_service.dart';

import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';

/// Estado y acciones de copias locales, junto con la selección de restauración.
class AutoBackupSection extends StatefulWidget {
  const AutoBackupSection({
    super.key,
    this.enabled = true,
    this.onPickFile,
    this.showStatusCard = true,
    this.showLocalBackups = true,
    this.firstLabel = false,
    this.showAutoCopy = true,
    this.showRestore = true,
  });

  /// Se desactivan las acciones mientras otra operación de datos está en curso.
  final bool enabled;

  /// Restaurar un archivo elegido a mano (selector del sistema).
  final Future<void> Function()? onPickFile;

  /// Permite colocar la tarjeta de estado en una columna distinta.
  final bool showStatusCard;

  /// Permite colocar las acciones locales en una columna distinta.
  final bool showLocalBackups;

  /// Su primer título va pegado arriba (arranca una columna en tablet).
  final bool firstLabel;

  /// Dentro de [showLocalBackups]: copia diaria y fila de restaurar, por
  /// separado para repartirlas en tablet.
  final bool showAutoCopy;
  final bool showRestore;

  @override
  State<AutoBackupSection> createState() => _AutoBackupSectionState();
}

class _AutoBackupSectionState extends State<AutoBackupSection>
    with WidgetsBindingObserver {
  bool _busy = false;
  bool? _hasPermission;
  bool _unsaved = false;

  /// Android tiene la app restringida en segundo plano (BKP-016).
  bool _restricted = false;
  List<LocalBackupFile> _backups = const [];
  int _refreshGeneration = 0;
  int _driveRefreshGeneration = 0;
  bool _driveChecking = false;
  bool _driveSigningIn = false;

  /// Tocar el recuadro «En Drive» sin cuenta conectada abre el inicio de
  /// sesión de Google (el mismo que la fila de la sección Google Drive).
  Future<void> _signInDrive() async {
    if (_driveSigningIn) return;
    FeedbackService.tap();
    setState(() => _driveSigningIn = true);
    try {
      await DriveBackupService.signIn();
    } catch (error) {
      if (mounted) showDriveError(context, error);
    } finally {
      if (mounted) setState(() => _driveSigningIn = false);
    }
  }

  bool _driveUnavailable = false;
  DateTime? _driveBackupModified;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    BackupCoordinator.revision.addListener(_refresh);
    AppPreferences.driveEmailNotifier.addListener(_refreshDrive);
    if (AppPreferences.hasCachedDriveStatus) {
      final backupAt = AppPreferences.driveStatusBackupAt;
      _driveBackupModified = backupAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(backupAt);
    }
    _refresh();
    unawaited(_refreshDrive());
  }

  @override
  void dispose() {
    BackupCoordinator.revision.removeListener(_refresh);
    AppPreferences.driveEmailNotifier.removeListener(_refreshDrive);
    _driveRefreshGeneration++;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Al volver de Ajustes puede haberse concedido el permiso
    if (state == AppLifecycleState.resumed) {
      _refresh();
      unawaited(_refreshDrive());
    }
  }

  Future<void> _refresh() async {
    final generation = ++_refreshGeneration;
    try {
      final permission = await LocalBackupService.hasFilesAccess();
      final unsaved = await LocalBackupService.hasUnsavedChanges();
      final backups = await LocalBackupService.listBackups();
      final restricted = await BackgroundLimitsService.isRestricted();
      if (!mounted || generation != _refreshGeneration) return;
      setState(() {
        _hasPermission = permission;
        _unsaved = unsaved;
        _backups = backups;
        _restricted = restricted;
      });
    } catch (e) {
      if (generation == _refreshGeneration) {
        debugPrint('No se pudo leer el estado de las copias: $e');
      }
    }
  }

  Future<void> _refreshDrive() async {
    if (!widget.showStatusCard) return;
    if (!DriveBackupService.isConfigured || AppPreferences.driveEmail == null) {
      _driveRefreshGeneration++;
      if (!mounted) return;
      setState(() {
        _driveBackupModified = null;
        _driveChecking = false;
        _driveUnavailable = false;
      });
      return;
    }
    if (_driveChecking) return;
    final generation = ++_driveRefreshGeneration;
    final account = AppPreferences.driveEmail!;

    if (mounted) {
      setState(() {
        _driveChecking = true;
        _driveUnavailable = false;
      });
    }
    try {
      final backup = await DriveBackupService().findBackup(
        promptIfNecessary: false,
      );
      if (!mounted ||
          generation != _driveRefreshGeneration ||
          AppPreferences.driveEmail != account) {
        return;
      }
      await AppPreferences.recordDriveStatus(
        account: account,
        backupAt: backup?.modified.millisecondsSinceEpoch,
      );
      if (!mounted) return;
      setState(() {
        _driveBackupModified = backup?.modified;
        _driveChecking = false;
        _driveUnavailable = false;
      });
    } catch (error) {
      if (!mounted || generation != _driveRefreshGeneration) return;
      debugPrint('No se pudo consultar la copia de Drive: $error');
      setState(() {
        _driveBackupModified = null;
        _driveChecking = false;
        _driveUnavailable = true;
      });
    }
  }

  Future<void> _toggle(bool enable) async {
    if (_busy) return;
    FeedbackService.toggle();
    if (!enable) {
      await AppPreferences.setAutoBackupEnabled(false);
      await BackupScheduler.cancel();
      if (mounted) setState(() {});
      return;
    }
    final result = await BackupPermissionFlow.ensure(context);
    if (!mounted) return;
    if (result == BackupPermissionResult.declined) {
      await _refresh();
      return;
    }
    await AppPreferences.setAutoBackupEnabled(true);
    await BackupScheduler.schedule();
    await _backupNow(quiet: true);
  }

  Future<void> _backupNow({
    bool quiet = false,
    bool includeDrive = false,
  }) async {
    if (_busy || !mounted) return;
    final l10n = context.l10n;
    setState(() => _busy = true);
    final result = await LocalBackupService.createBackup(force: !quiet);
    if (!mounted) return;
    var driveUploaded = false;
    DriveException? driveError;
    DriveBackupInfo? uploadedDriveBackup;
    // Sin Drive en esta versión (GitHub): solo la copia del móvil
    final withDrive = includeDrive && DriveBackupService.isConfigured;
    final driveNotConnected =
        withDrive &&
        (!DriveBackupService.isConfigured || AppPreferences.driveEmail == null);
    if (result.status == LocalBackupStatus.created &&
        withDrive &&
        !driveNotConnected) {
      try {
        uploadedDriveBackup = await runWithBlockingProgress(
          context,
          title: l10n.backupOperationUploading,
          task: (reportProgress) =>
              DriveBackupService().upload(onProgress: reportProgress),
        );
        driveUploaded = true;
      } on DriveException catch (error) {
        driveError = error;
      } catch (error) {
        debugPrint('No se pudo subir la copia a Drive: $error');
        driveError = const DriveException(DriveFailure.failed);
      }
    }
    final completedUpload = uploadedDriveBackup;
    if (completedUpload != null) {
      final driveEmail = AppPreferences.driveEmail;
      if (driveEmail != null) {
        await AppPreferences.recordDriveStatus(
          account: driveEmail,
          backupAt: completedUpload.modified.millisecondsSinceEpoch,
        );
      }
      _driveRefreshGeneration++;
      if (mounted) {
        setState(() {
          _driveBackupModified = completedUpload.modified;
          _driveChecking = false;
          _driveUnavailable = false;
        });
      }
    }
    await BackupCoordinator.refresh();
    await _refresh();
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result.status) {
      case LocalBackupStatus.created:
        if (quiet) return;
        if (!withDrive) {
          AppAlerts.showSuccess(context, l10n.backupNowDone);
        } else if (driveUploaded) {
          AppAlerts.showSuccess(context, l10n.backupLocalAndDriveDone);
        } else if (driveNotConnected) {
          AppAlerts.showWarning(context, l10n.backupLocalOnlyNotConnected);
        } else if (driveError?.failure == DriveFailure.offline) {
          AppAlerts.showWarning(context, l10n.backupLocalOnlyOffline);
        } else {
          AppAlerts.showWarning(context, l10n.backupLocalDriveFailed);
        }
      case LocalBackupStatus.unchanged:
        if (!quiet) AppAlerts.showInfo(context, l10n.backupNowUnchanged);
      case LocalBackupStatus.empty:
        if (!quiet) AppAlerts.showInfo(context, l10n.backupNowEmpty);
      case LocalBackupStatus.failed:
        AppAlerts.showError(context, l10n.backupNowFailed);
    }
  }

  Future<void> _completeSteps() async {
    final result = await BackupPermissionFlow.ensure(context);
    if (!mounted) return;
    if (result != BackupPermissionResult.declined &&
        !AppPreferences.autoBackupEnabled) {
      await AppPreferences.setAutoBackupEnabled(true);
      await BackupScheduler.schedule();
    }
    await _refresh();
  }

  /// Hoja "Restaurar copia": copias del móvil, Drive y otro archivo, todo en
  /// un mismo sitio.
  Future<void> _openRestoreSheet() async {
    final choice = await showAppSheet<_RestoreChoice>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RestoreSheet(
        backups: _backups,
        showDrive:
            DriveBackupService.isConfigured &&
            AppPreferences.driveEmail != null,
        showFile: widget.onPickFile != null,
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case _LocalChoice(:final backup):
        await confirmAndRestore(context, backup.file, date: backup.modified);
      case _DriveChoice():
        await restoreFromDrive(context);
      case _FileChoice():
        await widget.onPickFile?.call();
    }
    if (mounted) await _refresh();
  }

  /// «Última revisión: hoy a las 00:03, sin cambios»: la de las 00:00 con la
  /// app cerrada, aunque no hiciera falta copiar (BKP-016).
  String? _nightCheckText(BuildContext context) {
    final at = AppPreferences.lastNightCheckAt;
    if (at == null) return null;
    final l10n = context.l10n;
    final date = DateTime.fromMillisecondsSinceEpoch(at);
    final now = DateTime.now();
    final days = DateTime.utc(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    final time = formatBackupTime(date);
    final when = switch (days) {
      0 => l10n.backupCheckToday(time),
      1 => l10n.backupCheckYesterday(time),
      _ => formatBackupDate(context, date),
    };
    final result = AppPreferences.lastNightCheckResult;
    if (result == LocalBackupStatus.created.name) {
      return l10n.backupCheckCreated(when);
    }
    if (result == LocalBackupStatus.failed.name) {
      return l10n.backupCheckFailed(when);
    }
    return l10n.backupCheckUnchanged(when);
  }

  Future<void> _openBatterySettings() async {
    FeedbackService.tap();
    final l10n = context.l10n;
    final opened = await BackgroundLimitsService.openAppSettings();
    if (!opened && mounted) {
      AppAlerts.showError(context, l10n.backupBatteryOpenFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enabled = AppPreferences.autoBackupEnabled;
    final nightCheck = enabled ? _nightCheckText(context) : null;
    final overdue =
        enabled &&
        BackgroundLimitsService.isOverdue(
          since:
              AppPreferences.lastNightCheckAt ?? AppPreferences.autoBackupSince,
          now: DateTime.now(),
        );
    final needsPermissionSteps =
        enabled &&
        AppFlavor.usesSharedFolder &&
        _hasPermission == false &&
        !AppPreferences.backupRiskAccepted;
    final failures = AppPreferences.backupFailures;
    final canAct = widget.enabled && !_busy;
    final driveStatus =
        !DriveBackupService.isConfigured || AppPreferences.driveEmail == null
        ? l10n.backupDriveNotConnected
        : _driveChecking
        ? l10n.backupDriveChecking
        : _driveUnavailable
        ? l10n.backupDriveStatusUnavailable
        : _driveBackupModified == null
        ? l10n.backupDriveNoBackup
        : formatBackupDate(context, _driveBackupModified!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showStatusCard) ...[
          DataSectionLabel(l10n.dataBackupSection, first: widget.firstLabel),
          _StatusCard(
            unsaved: _unsaved,
            busy: _busy,
            driveStatus: driveStatus,
            driveChecking: _driveChecking || _driveSigningIn,
            onConnectDrive:
                DriveBackupService.isConfigured &&
                    AppPreferences.driveEmail == null &&
                    canAct &&
                    !_driveSigningIn
                ? () => unawaited(_signInDrive())
                : null,
            onRefreshDrive:
                AppPreferences.driveEmail == null ||
                    !DriveBackupService.isConfigured
                ? null
                : () => unawaited(_refreshDrive()),
            onBackup: canAct ? () => _backupNow(includeDrive: true) : null,
          ),
        ],
        if (widget.showLocalBackups && widget.showAutoCopy) ...[
          DataSectionLabel(l10n.backupAutoSectionTitle),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.schedule,
                title: l10n.backupAutoTitle,
                subtitle: !enabled
                    ? l10n.backupAutoOffSubtitle
                    : AppFlavor.usesSharedFolder
                    ? l10n.backupAutoSubtitleShort
                    : l10n.backupAutoSubtitleShortInApp,
                trailing: Switch(
                  value: enabled,
                  onChanged: canAct ? _toggle : null,
                ),
                onTap: canAct ? () => _toggle(!enabled) : null,
              ),
              if (nightCheck != null)
                SettingsRow(
                  icon: Icons.history,
                  title: l10n.backupCheckTitle,
                  subtitle: nightCheck,
                  // Solo informa: sin acción, pero no está desactivada
                  trailing: const SizedBox.shrink(),
                ),
              if (enabled && (_restricted || overdue))
                SettingsRow(
                  icon: Icons.battery_alert,
                  iconColor: AppColors.warning,
                  subtitleColor: AppColors.warningFor(
                    Theme.of(context).brightness,
                  ),
                  title: _restricted
                      ? l10n.backupBatteryRestrictedTitle
                      : l10n.backupBatteryOverdueTitle,
                  subtitle: l10n.backupBatteryHelp,
                  trailing: TextButton(
                    onPressed: _openBatterySettings,
                    child: Text(l10n.backupBatteryAction),
                  ),
                ),
              if (needsPermissionSteps)
                SettingsRow(
                  icon: Icons.warning_amber_rounded,
                  iconColor: AppColors.warning,
                  subtitleColor: AppColors.warningFor(
                    Theme.of(context).brightness,
                  ),
                  title: l10n.backupPermissionDeniedTitle,
                  subtitle: l10n.backupStepsWarning,
                  trailing: TextButton(
                    onPressed: canAct ? _completeSteps : null,
                    child: Text(l10n.backupCompleteSteps),
                  ),
                ),
              if (failures >= 2)
                SettingsRow(
                  icon: Icons.error_outline,
                  iconColor: AppColors.warning,
                  title: l10n.backupFailuresWarning(failures),
                ),
            ],
          ),
        ],
        if (widget.showLocalBackups && widget.showRestore) ...[
          DataSectionLabel(l10n.backupRestoreTitle),
          SettingsGroup(
            children: [
              SettingsRow(
                icon: Icons.restore,
                title: l10n.backupRestoreChooseAction,
                subtitle: DriveBackupService.isConfigured
                    ? l10n.backupRestoreSources
                    : l10n.backupRestoreSourcesNoDrive,
                onTap: canAct ? _openRestoreSheet : null,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Estado de las copias con las fechas locales y de Drive.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.unsaved,
    required this.busy,
    required this.driveStatus,
    required this.driveChecking,
    required this.onConnectDrive,
    required this.onRefreshDrive,
    required this.onBackup,
  });

  final bool unsaved;
  final bool busy;
  final String driveStatus;
  final bool driveChecking;
  final VoidCallback? onConnectDrive;
  final VoidCallback? onRefreshDrive;
  final VoidCallback? onBackup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final lastLocal = AppPreferences.lastLocalBackupAt;

    final (
      IconData icon,
      Color accent,
      String title,
      String body,
    ) = lastLocal == null
        ? (
            Icons.shield_outlined,
            AppColors.warning,
            l10n.backupStatusNoneTitle,
            l10n.backupStatusNoneBody,
          )
        : unsaved
        ? (
            Icons.sync_problem_outlined,
            AppColors.warning,
            l10n.backupStatusPendingTitle,
            l10n.backupStatusPendingBody,
          )
        : (
            Icons.verified_user_outlined,
            AppColors.success,
            l10n.backupStatusSafeTitle,
            l10n.backupStatusSafeBody,
          );

    String when(int? at) => at == null
        ? l10n.backupStatusNever
        : formatBackupDate(context, DateTime.fromMillisecondsSinceEpoch(at));

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(icon, color: accent, size: 26),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 13,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          // Los dos recuadros (móvil y Drive) siempre a la misma altura
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _LastCopy(
                    icon: Icons.smartphone,
                    label: l10n.backupStatusPhone,
                    value: when(lastLocal),
                  ),
                ),
                if (AppFlavor.hasDrive) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _LastCopy(
                      icon: Icons.cloud_outlined,
                      label: l10n.backupStatusDrive,
                      value: driveStatus,
                      onTap: onConnectDrive,
                      onRefresh: onRefreshDrive,
                      refreshing: driveChecking,
                      refreshTooltip: l10n.update,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 48,
            child: FilledButton.icon(
              onPressed: onBackup,
              icon: busy
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.onPrimary,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(l10n.backupNowTitle),
            ),
          ),
        ],
      ),
    );
  }
}

/// Última copia en un sitio (móvil o Drive): etiqueta pequeña y fecha.
class _LastCopy extends StatelessWidget {
  const _LastCopy({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
    this.onRefresh,
    this.refreshing = false,
    this.refreshTooltip,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Si no es nulo, el recuadro entero se puede tocar (p. ej. conectar
  /// Drive) y muestra una flecha junto a la etiqueta.
  final VoidCallback? onTap;
  final VoidCallback? onRefresh;
  final bool refreshing;
  final String? refreshTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _content(colors),
        ),
      ),
    );
  }

  Widget _content(ColorScheme colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Altura fija (la de la flecha o el botón de refrescar) para que la
        // etiqueta y la fecha queden a la misma altura en ambos recuadros
        SizedBox(
          height: 20,
          child: Row(
            children: [
              Icon(icon, size: 14, color: colors.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  label.toUpperCase(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (refreshing || onRefresh != null || onTap != null) ...[
                const SizedBox(width: AppSpacing.xs),
                SizedBox(
                  width: 20,
                  height: 20,
                  child: refreshing
                      ? const CircularProgressIndicator(strokeWidth: 1.5)
                      : onRefresh == null
                      ? Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: colors.onSurfaceVariant,
                        )
                      : IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 20,
                            height: 20,
                          ),
                          tooltip: refreshTooltip,
                          onPressed: onRefresh,
                          icon: const Icon(Icons.refresh, size: 15),
                        ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        // Hasta tres líneas a tamaño normal (encoger un aviso largo lo
        // dejaba diminuto y el recuadro más bajo que el de al lado)
        Text(
          value,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Qué restaurar, elegido en la hoja "Restaurar copia".
sealed class _RestoreChoice {
  const _RestoreChoice();
}

class _LocalChoice extends _RestoreChoice {
  const _LocalChoice(this.backup);

  final LocalBackupFile backup;
}

class _DriveChoice extends _RestoreChoice {
  const _DriveChoice();
}

class _FileChoice extends _RestoreChoice {
  const _FileChoice();
}

/// Hoja "Restaurar copia": las copias del móvil (cada una con fecha, tamaño,
/// resumen y botón de compartir), la de Drive y "Elegir otro archivo…".
class _RestoreSheet extends StatelessWidget {
  const _RestoreSheet({
    required this.backups,
    required this.showDrive,
    required this.showFile,
  });

  final List<LocalBackupFile> backups;
  final bool showDrive;
  final bool showFile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.backupRestoreTitle,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  SectionLabel(
                    l10n.backupLocalListTitle,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  ),
                  if (backups.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                      child: Text(
                        l10n.backupNoCopies,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    )
                  else
                    for (final backup in backups) _BackupTile(backup: backup),
                  if (showDrive || showFile) const Divider(),
                  if (showDrive)
                    ListTile(
                      leading: const IconBadge(Icons.cloud_outlined, size: 18),
                      title: Text(l10n.backupRestoreFromDrive),
                      subtitle: Text(l10n.backupRestoreFromDriveHint),
                      onTap: () => Navigator.pop(context, const _DriveChoice()),
                    ),
                  if (showFile)
                    ListTile(
                      leading: const IconBadge(
                        Icons.folder_open_outlined,
                        size: 18,
                      ),
                      title: Text(l10n.backupRestoreChooseFile),
                      subtitle: Text(l10n.backupRestoreChooseFileHint),
                      onTap: () => Navigator.pop(context, const _FileChoice()),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackupTile extends StatelessWidget {
  const _BackupTile({required this.backup});

  final LocalBackupFile backup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<BackupInfo>(
      future: BackupValidator.inspect(backup.file),
      builder: (context, snapshot) {
        final info = snapshot.data;
        final summary = info == null
            ? '…'
            : info.isValid
            ? l10n.backupSummary(info.products, info.sales)
            : l10n.backupRestoreInvalid;
        return ListTile(
          // El móvil para las de aquí; la nube es solo de Drive (BKP-011)
          leading: IconBadge(
            backup.beforeRestore ? Icons.history : Icons.smartphone,
            size: 18,
          ),
          title: Text(
            '${formatBackupDate(context, backup.modified)}'
            ' · ${formatBackupSize(context, backup.sizeBytes)}',
          ),
          subtitle: Text(
            backup.beforeRestore
                ? '${l10n.backupBeforeRestoreLabel} · $summary'
                : summary,
          ),
          // Mandar la copia por correo, Telegram… (sustituye a "Exportar")
          trailing: IconButton(
            tooltip: l10n.backupShare,
            icon: const Icon(Icons.share_outlined),
            onPressed: () => SharePlus.instance.share(
              ShareParams(files: [XFile(backup.file.path)]),
            ),
          ),
          // Las dañadas también: al tocarlas se ofrece recuperarlas (BKP-019)
          enabled:
              info != null &&
              (info.isValid || info.problem == BackupProblem.corrupt),
          onTap: () => Navigator.pop(context, _LocalChoice(backup)),
        );
      },
    );
  }
}
