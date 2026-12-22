import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/utils/app_numbers.dart';
import '../../../../l10n/app_localizations_ext.dart';
import '../../data/export_service.dart';
import '../../domain/export_options.dart';
import '../../domain/export_summary.dart';

/// Abajo, fijo: lo que saldrá y el botón de exportar (EXP-001).
class ExportSummaryBar extends StatelessWidget {
  const ExportSummaryBar({
    super.key,
    required this.options,
    required this.summary,
    required this.salesFailed,
    required this.hasPacks,
    required this.busy,
    required this.onExport,
  });

  final ExportOptions options;

  /// Lo que entra; null mientras se leen las ventas.
  final ExportSummary? summary;
  final bool salesFailed;

  /// Hay packs: el inventario saca un archivo más (EXP-003).
  final bool hasPacks;
  final bool busy;
  final VoidCallback onExport;

  /// En una línea: «PDF · 16 tickets · 1.255,20 €».
  String _line(BuildContext context) {
    final l10n = context.l10n;
    final o = options;
    final s = summary;
    final parts = <String>[
      if (o.isTickets)
        l10n.exportFormatPdf
      else
        switch (o.format) {
          ExportFormat.xlsx => l10n.exportSummaryExcel,
          ExportFormat.pdf => l10n.exportFormatPdf,
          ExportFormat.csv => l10n.exportSummaryCsv(
            ExportService.plannedFiles(
              o,
              l10n,
              DateTime.now(),
              hasPacks: hasPacks,
            ).length,
          ),
        },
      if (!o.isTickets)
        o.sales && o.inventory
            ? l10n.exportSummaryData
            : (o.sales ? l10n.exportSales : l10n.exportInventory),
    ];
    if (o.needsSales) {
      if (salesFailed) {
        parts.add(l10n.exportSummaryUnavailable);
      } else if (s == null) {
        parts.add(l10n.exportSummaryCounting);
      } else if (s.isEmpty && o.isTickets) {
        return l10n.exportTicketsEmpty;
      } else {
        parts.add(l10n.exportSummaryTickets(s.tickets));
        if (s.tickets > 0) parts.add(context.money(s.total));
      }
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final o = options;
    final summary = this.summary;
    final blocked = o.isTickets && summary != null && summary.isEmpty;
    final button = FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      onPressed: !o.hasContent || blocked || busy ? null : onExport,
      icon: busy
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.ios_share),
      label: Text(l10n.exportButton),
    );
    final hidden = summary == null || !o.needsSales
        ? 0
        : summary.hiddenExcluded;
    final fileIcon = o.isTickets || o.isLabels || o.format == ExportFormat.pdf
        ? Icons.picture_as_pdf_outlined
        : (o.format == ExportFormat.xlsx
              ? Icons.table_chart_outlined
              : Icons.description_outlined);
    final text = Semantics(
      liveRegion: true,
      child: Row(
        children: [
          if (o.hasContent) ...[
            IconBadge(fileIcon, color: colors.primary),
            const SizedBox(width: AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sin nada marcado el aviso va bajo la lista (CORE-013)
                if (o.hasContent)
                  Text(
                    _line(context),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: blocked
                          ? colors.onSurfaceVariant
                          : colors.onSurface,
                    ),
                  ),
                if (hidden > 0)
                  Text(
                    l10n.exportHiddenExcluded(hidden),
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // El texto cambia de modo con el contenido; el botón se queda quieto
        TabShift(index: o.mode.index, child: text),
        const SizedBox(height: AppSpacing.sm),
        button,
      ],
    );
  }
}
