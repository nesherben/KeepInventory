import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;

import '../../../../core/shared_widgets/app_alerts.dart';
import '../../../../core/shared_widgets/app_dialogs.dart';
import '../../../../core/shared_widgets/pull_to_close.dart';
import '../../../../l10n/app_localizations_ext.dart';

/// Aviso al terminar de exportar (EXP-006): dónde se ha guardado, con
/// «Abrir» (otra app) y «Compartir». Con varios archivos, Abrir deja elegir.
Future<void> showExportDone(
  BuildContext context, {
  required List<File> files,
  required bool shared,
  required Future<bool> Function(File file) open,
  required Future<void> Function(List<File> files) share,
}) {
  return showAppDialog<void>(
    context: context,
    builder: (dialogContext) {
      final l10n = dialogContext.l10n;
      final colors = Theme.of(dialogContext).colorScheme;
      final single = files.length == 1;

      Future<void> openOne(File file) async {
        final ok = await open(file);
        if (!ok && dialogContext.mounted) {
          AppAlerts.showWarning(dialogContext, l10n.exportNoAppToOpen);
        }
      }

      Future<void> onOpen() async {
        if (single) return openOne(files.first);
        final chosen = await showAppSheet<File>(
          context: dialogContext,
          builder: (sheetContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Text(
                    l10n.exportChooseFile,
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
                for (final f in files)
                  ListTile(
                    leading: Icon(_iconFor(f.path), color: colors.primary),
                    title: Text(p.basename(f.path)),
                    onTap: () => Navigator.pop(sheetContext, f),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
        if (chosen != null) await openOne(chosen);
      }

      return AlertDialog(
        icon: Icon(Icons.check_circle_outline, color: colors.primary),
        title: Text(l10n.exportDoneTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final f in files)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(_iconFor(f.path), size: 18, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        p.basename(f.path),
                        style: Theme.of(dialogContext).textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(
              shared ? l10n.exportSavedShared : l10n.exportSavedPrivate,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          // Se cierra tocando fuera o con Atrás; así los dos botones caben
          TextButton.icon(
            onPressed: () => share(files),
            icon: const Icon(Icons.share_outlined, size: 18),
            label: Text(l10n.exportShare),
          ),
          FilledButton.icon(
            autofocus: true,
            onPressed: onOpen,
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(l10n.exportOpen),
          ),
        ],
      );
    },
  );
}

IconData _iconFor(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.pdf')) return Icons.picture_as_pdf_outlined;
  if (lower.endsWith('.xlsx')) return Icons.table_chart_outlined;
  return Icons.description_outlined;
}
