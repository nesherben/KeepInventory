import 'dart:io';

import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_locale_resolution.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

import '../services/backup_restore_service.dart';
import '../services/backup_validator.dart';
import '../services/local_backup_service.dart';
import '../theme/app_theme.dart';
import '../utils/backup_formatters.dart';
import 'app_alerts.dart';
import 'app_dialogs.dart';
import 'app_text_scale.dart';
import 'app_ui.dart';
import 'pull_to_close.dart';
import 'system_bars.dart';

/// Copia del móvil a la que se puede volver desde la pantalla de error.
class RescueCopy {
  const RescueCopy({
    required this.file,
    required this.info,
    this.beforeRestore = false,
  });

  final File file;
  final BackupInfo info;

  /// Copia guardada automáticamente antes de restaurar otra.
  final bool beforeRestore;
}

/// Copias válidas y con datos, de la más reciente a la más antigua. Si no se
/// pueden buscar (p. ej. sin permiso de archivos), las que se encuentren.
Future<List<RescueCopy>> loadRescueCopies() async {
  final copies = <RescueCopy>[];
  try {
    for (final backup in await LocalBackupService.listBackups()) {
      final info = await BackupValidator.inspect(backup.file);
      if (info.isValid && !info.isEmpty) {
        copies.add(
          RescueCopy(
            file: backup.file,
            info: info,
            beforeRestore: backup.beforeRestore,
          ),
        );
      }
    }
  } catch (e) {
    debugPrint('No se pudieron buscar copias para el rescate: $e');
  }
  return copies;
}

Future<RestoreStatus> _restoreCopy(File file) async =>
    (await BackupRestoreService.restoreFrom(file)).status;

/// App mínima para cuando falla el arranque (CORE-034): sin rutas ni menú,
/// porque nada de lo que hay detrás funciona sin la base de datos. Si hay
/// copias en el móvil, deja volver a una de ellas.
class StartupErrorApp extends StatefulWidget {
  const StartupErrorApp({
    super.key,
    required this.onRetry,
    this.loadCopies = loadRescueCopies,
    this.restore = _restoreCopy,
  });

  /// Repite el arranque. Si va bien, sustituye esta app por la normal.
  final Future<void> Function() onRetry;

  /// Copias a las que se puede volver (inyectable en tests).
  final Future<List<RescueCopy>> Function() loadCopies;

  /// Sustituye la BD por la copia.
  final Future<RestoreStatus> Function(File file) restore;

  @override
  State<StartupErrorApp> createState() => _StartupErrorAppState();
}

class _StartupErrorAppState extends State<StartupErrorApp> {
  bool _retrying = false;
  List<RescueCopy> _copies = const [];

  @override
  void initState() {
    super.initState();
    _loadCopies();
  }

  Future<void> _loadCopies() async {
    final copies = await widget.loadCopies();
    if (mounted) setState(() => _copies = copies);
  }

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    await widget.onRetry();
    if (mounted) setState(() => _retrying = false);
  }

  Future<void> _chooseCopy(BuildContext context) async {
    final copy = await showAppSheet<RescueCopy>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _RescueSheet(copies: _copies),
    );
    if (copy == null || !context.mounted) return;
    if (!await _confirm(context, copy) || !context.mounted) return;

    setState(() => _retrying = true);
    final status = await widget.restore(copy.file);
    if (status == RestoreStatus.restored) {
      // La copia ya está puesta y vigilada (BKP-018): se arranca con ella
      await widget.onRetry();
      if (mounted) setState(() => _retrying = false);
      return;
    }
    if (!mounted) return;
    setState(() => _retrying = false);
    await _loadCopies();
    if (!context.mounted) return;
    // Los mismos avisos que al restaurar desde «Restaurar copia»
    AppAlerts.showError(context, switch (status) {
      RestoreStatus.newer => context.l10n.backupRestoreNewer,
      RestoreStatus.failed => context.l10n.restoreFailed,
      _ => context.l10n.backupRestoreInvalid,
    });
  }

  Future<bool> _confirm(BuildContext context, RescueCopy copy) async {
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (context) {
        final l10n = context.l10n;
        final colors = Theme.of(context).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.restore, color: colors.error),
          title: Text(l10n.backupRestoreConfirmTitle),
          content: Text(
            l10n.backupRestoreConfirmBody(
              copy.info.products,
              copy.info.sales,
              formatBackupDate(context, copy.info.modified),
            ),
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
              child: Text(l10n.backupRestoreConfirmButton),
            ),
          ],
        );
      },
    );
    return confirmed == true;
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    localeListResolutionCallback: resolveAppLocaleList,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    builder: (context, child) => SystemBars(child: AppTextScale(child: child!)),
    home: Builder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: _retrying
              ? const Center(child: CircularProgressIndicator())
              : EmptyState(
                  icon: Icons.sync_problem,
                  title: context.l10n.startupErrorTitle,
                  message: context.l10n.startupErrorMessage,
                  action: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilledButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh),
                        label: Text(context.l10n.retry),
                      ),
                      if (_copies.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          onPressed: () => _chooseCopy(context),
                          icon: const Icon(Icons.settings_backup_restore),
                          label: Text(context.l10n.startupRestoreButton),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    ),
  );
}

/// Lista de copias del móvil, como en «Restaurar copia».
class _RescueSheet extends StatelessWidget {
  const _RescueSheet({required this.copies});

  final List<RescueCopy> copies;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Text(
              l10n.startupRestoreSheetTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final copy in copies)
                  ListTile(
                    leading: IconBadge(
                      copy.beforeRestore ? Icons.history : Icons.smartphone,
                      size: 18,
                    ),
                    title: Text(
                      '${formatBackupDate(context, copy.info.modified)}'
                      ' · ${formatBackupSize(context, copy.info.sizeBytes)}',
                    ),
                    subtitle: Text(
                      copy.beforeRestore
                          ? '${l10n.backupBeforeRestoreLabel} · '
                                '${l10n.backupSummary(copy.info.products, copy.info.sales)}'
                          : l10n.backupSummary(
                              copy.info.products,
                              copy.info.sales,
                            ),
                    ),
                    onTap: () => Navigator.pop(context, copy),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
