import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/shared_widgets/app_alerts.dart';
import '../../../core/shared_widgets/app_ui.dart';
import '../../../core/shared_widgets/pull_to_close.dart';
import '../../../l10n/app_localizations_ext.dart';
import '../../sales/data/datasources/sale_local_datasource.dart';
import '../../sales/data/repositories/sale_repository_imp.dart';
import '../data/export_service.dart';
import '../domain/export_options.dart';
import '../domain/export_period.dart';

/// Pantalla «Exportar datos» (EXP-001): qué, periodo, ocultos y formato.
class ExportScreen extends StatefulWidget {
  const ExportScreen({
    super.key,
    this.initial = const ExportOptions(),
    this.service,
    this.loadFairs,
  });

  /// Opciones de partida: desde un grupo del historial llega con su feria
  /// o su día y solo Ventas.
  final ExportOptions initial;

  /// Para tests.
  final ExportService? service;
  final Future<List<String>> Function()? loadFairs;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  late ExportOptions _options = widget.initial;
  late final ExportService _service = widget.service ?? ExportService();
  bool _busy = false;

  /// Periodo con el que se abrió si era un día o una feria concretos: se
  /// ofrece como una opción más para poder volver a él.
  late final ExportPeriod? _origin =
      widget.initial.period.kind == ExportPeriodKind.day ||
          widget.initial.period.kind == ExportPeriodKind.fair
      ? widget.initial.period
      : null;

  void _set(ExportOptions options) {
    FeedbackService.select();
    setState(() => _options = options);
  }

  String _periodLabel(ExportPeriod p) => ExportService.describePeriod(
    p,
    context.l10n,
    Localizations.localeOf(context).toString(),
  );

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final current = _options.period.kind == ExportPeriodKind.range
        ? DateTimeRange(
            start: _options.period.start!,
            end: _options.period.end!,
          )
        : null;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: current,
    );
    if (range == null || !mounted) return;
    _set(_options.copyWith(period: ExportPeriod.range(range.start, range.end)));
  }

  Future<void> _pickFair() async {
    final load =
        widget.loadFairs ??
        () => SaleRepositoryImpl(SaleLocalDatasource()).getAvailableFairs();
    final fairs = await load();
    if (!mounted) return;
    final chosen = await showAppSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FairSheet(fairs: fairs),
    );
    if (chosen == null || !mounted) return;
    _set(_options.copyWith(period: ExportPeriod.fair(chosen)));
  }

  Future<void> _export() async {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    FeedbackService.tap();
    setState(() => _busy = true);
    try {
      final files = await _service.export(_options, l10n, locale);
      final written = await _service.writeTemp(files);
      if (!mounted) return;
      await SharePlus.instance.share(
        ShareParams(files: [for (final f in written) XFile(f.path)]),
      );
    } catch (e, stack) {
      reportLoadError(e, stack);
      if (mounted) AppAlerts.showError(context, l10n.exportDataFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final page = AppSpacing.page(context);
    final side = math.max(page, (width - 720) / 2);
    final o = _options;

    final periods = <(ExportPeriod, String, VoidCallback)>[
      if (_origin != null)
        (
          _origin,
          _periodLabel(_origin),
          () => _set(o.copyWith(period: _origin)),
        ),
      for (final p in const [
        ExportPeriod.all(),
        ExportPeriod.thisMonth(),
        ExportPeriod.lastMonth(),
        ExportPeriod.thisYear(),
      ])
        (p, _periodLabel(p), () => _set(o.copyWith(period: p))),
    ];
    final rangeSelected = o.period.kind == ExportPeriodKind.range;
    final fairSelected =
        o.period.kind == ExportPeriodKind.fair && o.period != _origin;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, page, side, page),
        children: [
          SectionLabel(l10n.exportWhatSection),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                CheckboxListTile(
                  value: o.sales,
                  onChanged: _busy
                      ? null
                      : (v) => _set(o.copyWith(sales: v ?? false)),
                  secondary: const Icon(Icons.receipt_long_outlined),
                  title: Text(l10n.exportSales),
                  subtitle: Text(l10n.exportSalesHint),
                ),
                const Divider(height: 1),
                CheckboxListTile(
                  value: o.inventory,
                  onChanged: _busy
                      ? null
                      : (v) => _set(o.copyWith(inventory: v ?? false)),
                  secondary: const Icon(Icons.inventory_2_outlined),
                  title: Text(l10n.exportInventory),
                  subtitle: Text(l10n.exportInventoryHint),
                ),
              ],
            ),
          ),
          if (!o.hasContent)
            Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                left: AppSpacing.lg,
              ),
              child: Text(
                l10n.exportPickOne,
                style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
              ),
            ),
          if (o.sales) ...[
            const SizedBox(height: AppSpacing.lg),
            SectionLabel(l10n.exportPeriodSection),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final (period, label, onTap) in periods)
                  ChoiceChip(
                    label: Text(label),
                    selected: o.period == period,
                    onSelected: _busy ? null : (_) => onTap(),
                  ),
                ChoiceChip(
                  avatar: rangeSelected
                      ? null
                      : const Icon(Icons.date_range_outlined, size: 18),
                  label: Text(
                    rangeSelected
                        ? _periodLabel(o.period)
                        : l10n.exportPeriodRange,
                  ),
                  selected: rangeSelected,
                  onSelected: _busy ? null : (_) => _pickRange(),
                ),
                ChoiceChip(
                  avatar: fairSelected
                      ? null
                      : const Icon(Icons.storefront_outlined, size: 18),
                  label: Text(
                    fairSelected
                        ? _periodLabel(o.period)
                        : l10n.exportPeriodFair,
                  ),
                  selected: fairSelected,
                  onSelected: _busy ? null : (_) => _pickFair(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                value: o.includeHidden,
                onChanged: _busy
                    ? null
                    : (v) => _set(o.copyWith(includeHidden: v)),
                secondary: const Icon(Icons.archive_outlined),
                title: Text(l10n.exportHiddenTitle),
                subtitle: Text(l10n.exportHiddenHint),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          SectionLabel(l10n.exportFormatSection),
          for (final (format, icon, title, hint) in [
            (
              ExportFormat.xlsx,
              Icons.table_chart_outlined,
              l10n.exportFormatXlsx,
              l10n.exportFormatXlsxHint,
            ),
            (
              ExportFormat.pdf,
              Icons.picture_as_pdf_outlined,
              l10n.exportFormatPdf,
              l10n.exportFormatPdfHint,
            ),
            (
              ExportFormat.csv,
              Icons.description_outlined,
              l10n.exportFormatCsv,
              l10n.exportFormatCsvHint,
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _FormatCard(
                icon: icon,
                title: title,
                hint: hint,
                recommended: format == ExportFormat.xlsx,
                selected: o.format == format,
                onTap: _busy ? null : () => _set(o.copyWith(format: format)),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, AppSpacing.sm, side, page),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: !o.hasContent || _busy ? null : _export,
            icon: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.ios_share),
            label: Text(l10n.exportButton),
          ),
        ),
      ),
    );
  }
}

/// Opción de formato: tarjeta seleccionable con icono, nombre y para qué
/// sirve.
class _FormatCard extends StatelessWidget {
  const _FormatCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.recommended,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool recommended;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: AppCard(
        selected: selected,
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            IconBadge(icon, color: colors.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      if (recommended)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text(
                            context.l10n.exportRecommended,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? colors.primary : colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Hoja para elegir una feria del catálogo.
class _FairSheet extends StatelessWidget {
  const _FairSheet({required this.fairs});

  final List<String> fairs;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(
                l10n.exportPickFair,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (fairs.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  l10n.exportNoFairs,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final fair in fairs)
                      ListTile(
                        leading: const Icon(Icons.storefront_outlined),
                        title: Text(fair),
                        onTap: () => Navigator.pop(context, fair),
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
