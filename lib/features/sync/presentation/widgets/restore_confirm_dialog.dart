import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/database/database_helper.dart';
import '../../../../core/services/backup_summary.dart';
import '../../../../core/shared_widgets/app_dialogs.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/backup_formatters.dart';

/// Pide confirmación para sustituir los datos por una copia, comparando lo
/// que hay ahora con lo que lleva (BKP-005). [downloadBytes] es lo que habrá
/// que descargar, si la copia aún no está en el móvil.
Future<bool> showRestoreConfirmDialog(
  BuildContext context, {
  required BackupComparison comparison,
  required DateTime date,
  int? downloadBytes,
}) async {
  final confirmed = await showAppDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      final colors = theme.colorScheme;
      final backup = comparison.backup;
      final muted = TextStyle(color: colors.onSurfaceVariant);
      final fewerSales = comparison.missingSales;
      final fewerProducts = comparison.missingProducts;
      final warning = fewerSales > 0 && fewerProducts > 0
          ? l10n.backupFewerBoth(fewerSales, fewerProducts)
          : fewerSales > 0
          ? l10n.backupFewerSales(fewerSales)
          : fewerProducts > 0
          ? l10n.backupFewerProducts(fewerProducts)
          : null;
      final warningColor = AppColors.warningFor(theme.brightness);
      return AlertDialog(
        scrollable: true,
        icon: Icon(Icons.restore, color: colors.error),
        title: Text(l10n.backupRestoreConfirmTitle),
        // En tablet no se estira: las dos columnas tienen que quedar juntas
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.backupRestoreReplaceBody(formatBackupDate(context, date)),
              ),
              const SizedBox(height: 16),
              _ComparisonTable(comparison: comparison),
              if (warning != null) ...[
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: warningColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        warning,
                        style: TextStyle(
                          color: warningColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (backup.schemaVersion < DatabaseHelper.schemaVersion) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.backupRestoreOlderVersion(backup.appVersion ?? '?'),
                  style: muted,
                ),
              ],
              if (downloadBytes != null && downloadBytes > 0) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.backupRestoreDownloadSize(
                    formatBackupSize(context, downloadBytes),
                  ),
                  style: muted,
                ),
              ],
            ],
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

/// «Ahora» y «En la copia» lado a lado. El nombre de cada dato va encima: así
/// la fecha de la última venta cabe en un móvil estrecho con letra grande.
class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({required this.comparison});

  final BackupComparison comparison;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final now = comparison.current;
    final copy = comparison.backup;
    final muted = TextStyle(fontSize: 12, color: colors.onSurfaceVariant);
    String sale(DateTime? date) =>
        date == null ? '—' : formatBackupDate(context, date);

    Widget columns(String? left, String right, TextStyle style) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (left != null) ...[
          Expanded(child: Text(left, style: style)),
          const SizedBox(width: 12),
        ],
        Expanded(child: Text(right, style: style)),
      ],
    );
    Widget entry(String label, String? left, String right) => MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: muted),
            columns(
              left,
              right,
              TextStyle(color: colors.onSurface, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        columns(
          now == null ? null : l10n.backupCompareNow,
          l10n.backupCompareCopy,
          TextStyle(color: colors.primary, fontWeight: FontWeight.w700),
        ),
        const Divider(height: 8),
        entry(
          l10n.historyEntityProducts,
          now == null ? null : '${now.products}',
          '${copy.products}',
        ),
        entry(
          l10n.exportSales,
          now == null ? null : '${now.sales}',
          '${copy.sales}',
        ),
        entry(
          l10n.backupCompareLastSale,
          now == null ? null : sale(now.lastSale),
          sale(copy.lastSale),
        ),
      ],
    );
  }
}
