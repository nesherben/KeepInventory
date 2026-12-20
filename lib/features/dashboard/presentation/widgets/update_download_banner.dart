import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/services/update_download_service.dart';
import '../../../../core/shared_widgets/app_alerts.dart';
import '../../../../core/theme/app_colors.dart';
import 'backup_reminder_banner.dart';

/// Franja de Inicio con la actualización descargada en segundo plano: lista
/// para instalar o fallida (CORE-011, solo GitHub).
class UpdateDownloadBanner extends StatelessWidget {
  const UpdateDownloadBanner({super.key});

  static Future<void> install(BuildContext context) async {
    final opened = await UpdateDownloadService.install();
    if (!opened && context.mounted) {
      AppAlerts.showError(context, context.l10n.updateInstallError);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UpdateDownloadState>(
      valueListenable: UpdateDownloadService.state,
      builder: (context, update, _) {
        final l10n = context.l10n;
        return switch (update.phase) {
          UpdateDownloadPhase.ready => DashboardBanner(
            color: Theme.of(context).colorScheme.primary,
            icon: Icons.system_update,
            title: l10n.updateReady(update.version),
            action: DashboardBanner.button(
              l10n.updateInstall,
              () => install(context),
            ),
          ),
          UpdateDownloadPhase.failed => DashboardBanner(
            color: AppColors.warning,
            icon: Icons.error_outline,
            title: l10n.updateFailedShort,
            action: DashboardBanner.button(
              l10n.retry,
              () => UpdateDownloadService.retry(
                title: l10n.updateNotificationTitle(update.version),
              ),
            ),
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }
}
