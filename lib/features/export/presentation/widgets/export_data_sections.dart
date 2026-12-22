import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../l10n/app_localizations_ext.dart';
import '../../../sync/presentation/widgets/settings_group.dart';
import '../../domain/export_options.dart';
import '../../domain/export_period.dart';
import '../../domain/export_summary.dart';
import 'export_option_widgets.dart';

/// Qué exportar en modo Datos: ventas, inventario o los dos.
class ExportWhatSection extends StatelessWidget {
  const ExportWhatSection({
    super.key,
    required this.options,
    required this.busy,
    required this.onChanged,
  });

  final ExportOptions options;

  /// Mientras se exporta no responde.
  final bool busy;
  final ValueChanged<ExportOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final o = options;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExportGroupLabel(l10n.exportWhatSection),
        // Mismo estilo de fila que el periodo, con la casilla a la derecha
        SettingsGroup(
          children: [
            for (final (icon, title, hint, value, toggle) in [
              (
                // Los mismos iconos que el menú: Caja e Inventario
                Icons.point_of_sale_outlined,
                l10n.exportSales,
                l10n.exportSalesHint,
                o.sales,
                () => o.copyWith(sales: !o.sales),
              ),
              (
                Icons.inventory_2_outlined,
                l10n.exportInventory,
                l10n.exportInventoryHint,
                o.inventory,
                () => o.copyWith(inventory: !o.inventory),
              ),
            ])
              MergeSemantics(
                child: SettingsRow(
                  icon: icon,
                  title: title,
                  subtitle: hint,
                  onTap: busy ? null : () => onChanged(toggle()),
                  trailing: Checkbox(
                    value: value,
                    onChanged: busy ? null : (_) => onChanged(toggle()),
                  ),
                ),
              ),
          ],
        ),
        if (!o.hasContent)
          Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              left: AppSpacing.lg,
            ),
            child: Text(
              l10n.exportPickOne,
              style: TextStyle(color: colors.error, fontSize: 12),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

/// Periodo, ocultos y desactivados, en un grupo estilo Ajustes.
class ExportPeriodSection extends StatelessWidget {
  const ExportPeriodSection({
    super.key,
    required this.options,
    required this.busy,
    required this.onChanged,
    required this.summary,
    required this.salesFailed,
    required this.periodLabel,
    required this.onPickPeriod,
    required this.targetKey,
  });

  final ExportOptions options;

  /// Mientras se exporta no responde.
  final bool busy;
  final ValueChanged<ExportOptions> onChanged;

  /// Lo que entra; null mientras se leen las ventas.
  final ExportSummary? summary;
  final bool salesFailed;
  final String periodLabel;
  final VoidCallback onPickPeriod;

  /// Lo que ilumina la guía de la pantalla (CORE-014).
  final GlobalKey targetKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final o = options;
    final summary = this.summary;
    // Productos desactivados en el inventario exportado (EXP-003)
    final inactiveRow = MergeSemantics(
      child: SettingsRow(
        icon: Icons.inventory_outlined,
        title: l10n.exportInactiveTitle,
        subtitle: o.includeInactive
            ? l10n.exportInactiveHint
            : l10n.exportInactiveOff,
        onTap: busy
            ? null
            : () => onChanged(o.copyWith(includeInactive: !o.includeInactive)),
        trailing: Switch(
          value: o.includeInactive,
          onChanged: busy
              ? null
              : (v) => onChanged(o.copyWith(includeInactive: v)),
        ),
      ),
    );
    final showInactive = o.mode == ExportMode.data && o.inventory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Solo Inventario: los desactivados van en su propio grupo
        if (!o.needsSales && showInactive) ...[
          ExportGroupLabel(l10n.exportIncludeSection),
          SettingsGroup(children: [inactiveRow]),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (o.needsSales) ...[
          ExportGroupLabel(l10n.exportPeriodSection),
          SettingsGroup(
            key: targetKey,
            children: [
              SettingsRow(
                icon: o.period.kind == ExportPeriodKind.fair
                    ? Icons.storefront_outlined
                    : Icons.date_range_outlined,
                title: periodLabel,
                subtitle: salesFailed
                    ? null
                    : (summary == null
                          ? l10n.exportSummaryCounting
                          : l10n.exportSummaryTickets(summary.tickets)),
                onTap: busy ? null : onPickPeriod,
              ),
              MergeSemantics(
                child: SettingsRow(
                  icon: Icons.archive_outlined,
                  title: l10n.exportHiddenTitle,
                  subtitle: o.includeHidden
                      ? l10n.exportHiddenHint
                      : l10n.exportHiddenOff,
                  onTap: busy
                      ? null
                      : () => onChanged(
                          o.copyWith(includeHidden: !o.includeHidden),
                        ),
                  trailing: Switch(
                    value: o.includeHidden,
                    onChanged: busy
                        ? null
                        : (v) => onChanged(o.copyWith(includeHidden: v)),
                  ),
                ),
              ),
              if (showInactive) inactiveRow,
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }
}

/// Formato del archivo en modo Datos, por importancia: PDF, Excel y CSV.
class ExportFormatSection extends StatelessWidget {
  const ExportFormatSection({
    super.key,
    required this.options,
    required this.busy,
    required this.onChanged,
    required this.wide,
    required this.targetKey,
  });

  final ExportOptions options;

  /// Mientras se exporta no responde.
  final bool busy;
  final ValueChanged<ExportOptions> onChanged;

  /// Tablet: tarjetas en vez de un desplegable.
  final bool wide;

  /// Lo que ilumina la guía de la pantalla (CORE-014).
  final GlobalKey targetKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final o = options;
    var pdfHint = l10n.exportFormatPdfHintBasic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExportGroupLabel(l10n.exportFormatSection),
        // Móvil: un desplegable con el formato elegido
        if (!wide)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ExportDropdownRow<ExportFormat>(
              key: targetKey,
              tooltip: l10n.exportFormatSection,
              value: o.format,
              onChanged: busy
                  ? null
                  : (format) => onChanged(o.copyWith(format: format)),
              options: [
                (
                  ExportFormat.pdf,
                  Icons.picture_as_pdf_outlined,
                  '${l10n.exportFormatPdf} · ${l10n.exportRecommended}',
                  pdfHint,
                ),
                (
                  ExportFormat.xlsx,
                  Icons.table_chart_outlined,
                  l10n.exportFormatXlsx,
                  l10n.exportFormatXlsxHint,
                ),
                (
                  ExportFormat.csv,
                  Icons.description_outlined,
                  l10n.exportFormatCsv,
                  l10n.exportFormatCsvHint,
                ),
              ],
            ),
          ),
        // Por importancia: PDF, Excel y CSV
        for (final (format, icon, title, hint) in [
          (
            ExportFormat.pdf,
            Icons.picture_as_pdf_outlined,
            l10n.exportFormatPdf,
            pdfHint,
          ),
          (
            ExportFormat.xlsx,
            Icons.table_chart_outlined,
            l10n.exportFormatXlsx,
            l10n.exportFormatXlsxHint,
          ),
          (
            ExportFormat.csv,
            Icons.description_outlined,
            l10n.exportFormatCsv,
            l10n.exportFormatCsvHint,
          ),
        ]) ...[
          if (wide)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ExportOptionCard(
                key: format == ExportFormat.pdf ? targetKey : null,
                icon: icon,
                title: title,
                hint: hint,
                recommended: format == ExportFormat.pdf,
                selected: o.format == format,
                onTap: busy
                    ? null
                    : () => onChanged(o.copyWith(format: format)),
              ),
            ),
        ],
      ],
    );
  }
}
