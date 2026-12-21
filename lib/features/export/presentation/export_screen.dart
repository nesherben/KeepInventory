import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/app_flavor.dart';
import '../../../core/services/feedback_service.dart';
import '../../../core/services/file_opener.dart';
import '../../../core/services/local_backup_service.dart';
import '../../../core/shared_widgets/app_alerts.dart';
import '../../../core/shared_widgets/app_side_rail.dart' show appDrawer;
import '../../../core/shared_widgets/drawer_swipe.dart';
import '../../../core/shared_widgets/app_ui.dart';
import '../../../core/shared_widgets/coach_marks.dart';
import '../../../core/utils/app_numbers.dart';
import '../../../l10n/app_localizations_ext.dart';
import '../../sales/data/datasources/sale_local_datasource.dart';
import '../../sales/data/repositories/sale_repository_imp.dart';
import '../../sales/domain/sale.dart';
import '../../inventory/domain/product.dart';
import '../../inventory/domain/product_category.dart';
import '../../packs/domain/pack.dart';
import '../../sync/presentation/widgets/settings_group.dart';
import '../data/export_service.dart';
import '../domain/export_options.dart';
import '../domain/export_period.dart';
import '../domain/export_summary.dart';
import 'widgets/export_done_dialog.dart';
import 'widgets/export_option_widgets.dart';
import 'widgets/export_period_sheet.dart';

/// Pantalla «Exportar datos» (EXP-001). En Google Play, dos modos: Datos
/// (ventas e inventario en Excel, PDF o CSV) y Tickets (EXP-012). Abajo, fijo,
/// el resumen de lo que saldrá y «Exportar»; en tablet, la vista previa al
/// lado.
class ExportScreen extends StatefulWidget {
  const ExportScreen({
    super.key,
    this.initial = const ExportOptions(),
    this.service,
    this.loadFairs,
    this.loadSales,
    this.livePdfPreview = true,
    this.loadLabelCatalog,
    this.fromMenu = false,
  });

  /// Abierta desde el menú lateral: lleva ☰ y el gesto del borde como sus
  /// hermanas; desde el historial o el inventario, flecha de atrás.
  final bool fromMenu;

  /// Opciones de partida: desde un grupo del historial llega con su feria
  /// o su día y solo Ventas (en Play, en modo Tickets).
  final ExportOptions initial;

  /// Para tests.
  final ExportService? service;
  final Future<List<String>> Function()? loadFairs;
  final Future<List<Sale>> Function()? loadSales;

  /// En tablet, las páginas del PDF de verdad. Los tests lo apagan: dibujarlo
  /// necesita el motor nativo de `printing`.
  final bool livePdfPreview;

  /// Para tests: productos, packs y categorías de la hoja de pegatinas.
  final Future<
    ({
      List<Product> products,
      List<Pack> packs,
      List<ProductCategory> categories,
    })
  >
  Function()?
  loadLabelCatalog;

  /// Nombre de la ruta, para que el menú lateral la marque (CORE-012).
  static const routeName = '/documents';

  /// Abre Documentos como página normal, con flecha de atrás (EXP-001).
  static Future<void> open(
    BuildContext context, {
    ExportOptions initial = const ExportOptions(),
  }) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      // Con nombre: la barra lateral marca Documentos mientras se ve
      settings: const RouteSettings(name: ExportScreen.routeName),
      builder: (_) => ExportScreen(initial: initial),
    ),
  );

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  late ExportOptions _options = widget.initial;
  late final ExportService _service = widget.service ?? ExportService();
  bool _busy = false;

  // Guía de la pantalla (CORE-014): elementos que se iluminan
  final _modeKey = GlobalKey();
  final _periodKey = GlobalKey();
  final _outputKey = GlobalKey();
  final _previewKey = GlobalKey();
  final _exportKey = GlobalKey();

  List<CoachStep> _guideSteps() {
    final l10n = context.l10n;
    final labels = _options.isLabels;
    return [
      // Modos y vista previa solo existen en Play: en GitHub el contador no
      // los cuenta
      if (AppFlavor.isPlay)
        CoachStep(target: _modeKey, text: l10n.coachExportMode),
      CoachStep(
        target: _periodKey,
        text: labels ? l10n.coachExportLabels : l10n.coachExportPeriod,
      ),
      CoachStep(
        target: _outputKey,
        text: labels
            ? l10n.coachExportLabelPaper
            : (_options.isTickets
                  ? l10n.coachExportPaper
                  : l10n.coachExportFormat),
      ),
      if (AppFlavor.isPlay)
        CoachStep(target: _previewKey, text: l10n.coachExportPreview),
      CoachStep(target: _exportKey, text: l10n.coachExportButton),
    ];
  }

  /// Todas las ventas, leídas una vez para el resumen y la exportación.
  List<Sale>? _sales;
  bool _salesFailed = false;


  /// Periodo con el que se abrió si era un día o una feria concretos: se
  /// ofrece el primero en la hoja para poder volver a él.
  late final ExportPeriod? _origin =
      widget.initial.period.kind == ExportPeriodKind.day ||
          widget.initial.period.kind == ExportPeriodKind.fair
      ? widget.initial.period
      : null;

  @override
  void initState() {
    super.initState();
    _loadSales();
    // Una sola guía para toda la pantalla: sus pasos se adaptan al modo
    // (también si se abre ya en Pegatinas) y el «?» la repite (CORE-014)
    CoachGuide.showOnce(context, 'export', _guideSteps);
  }


  /// Lo que entra en la exportación; null mientras se leen las ventas.
  ExportSummary? _summary() => _sales == null
      ? null
      : ExportSummary.from(_sales!, _options, DateTime.now());

  Future<void> _loadSales() async {
    try {
      final load =
          widget.loadSales ??
          () => SaleRepositoryImpl(SaleLocalDatasource()).getSales();
      final sales = await load();
      if (mounted) setState(() => _sales = sales);
    } catch (e, stack) {
      // Sin cifras, pero se puede exportar igual (lee la BD de nuevo)
      reportLoadError(e, stack);
      if (mounted) setState(() => _salesFailed = true);
    }
  }

  void _set(ExportOptions options) {
    FeedbackService.select();
    setState(() => _options = options);
  }

  /// Envuelve el contenido con el gesto de cambiar de modo deslizando.
  Widget _modeSwipe(Widget child) {
    return child;
  }

  String _periodLabel(ExportPeriod p) => ExportService.describePeriod(
    p,
    context.l10n,
    Localizations.localeOf(context).toString(),
  );

  Future<void> _pickPeriod() async {
    FeedbackService.tap();
    final load =
        widget.loadFairs ??
        () => SaleRepositoryImpl(SaleLocalDatasource()).getAvailableFairs();
    final fairs = await load();
    if (!mounted) return;
    final chosen = await showExportPeriodSheet(
      context,
      current: _options.period,
      origin: _origin,
      fairs: fairs,
      ticketsByFair: ExportSummary.ticketsByFair(
        _sales ?? const [],
        includeHidden: _options.includeHidden,
      ),
      describe: _periodLabel,
    );
    if (chosen == null || !mounted) return;
    _set(_options.copyWith(period: chosen));
  }


  Future<void> _export() async {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    // El color de la app en este momento (para el informe PDF)
    final accent = Theme.of(context).colorScheme.primary.toARGB32();
    FeedbackService.tap();
    setState(() => _busy = true);
    try {
      final files = await _service.export(
        _options,
        l10n,
        locale,
        accent: accent,
        sales: _sales,
      );
      // Siempre se guarda una copia en Exports (EXP-006)
      final folder = await LocalBackupService.exportsFolder();
      final written = await _service.save(files, folder.dir);
      if (!mounted) return;
      setState(() => _busy = false);
      FeedbackService.success();
      await showExportDone(
        context,
        files: written,
        shared: folder.shared,
        open: (f) => FileOpener.open(f.path, ExportService.mimeOf(f.path)),
        share: (all) => SharePlus.instance.share(
          ShareParams(files: [for (final f in all) XFile(f.path)]),
        ),
      );
    } on NoTicketsException {
      if (mounted) AppAlerts.showError(context, l10n.exportTicketsEmpty);
    } catch (e, stack) {
      reportLoadError(e, stack);
      if (mounted) AppAlerts.showError(context, l10n.exportDataFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Lo que saldrá, en una línea: «PDF · 16 tickets · 1.255,20 €».
  String _summaryLine(ExportSummary? s) {
    final l10n = context.l10n;
    final o = _options;
    final parts = <String>[
      if (o.isTickets)
        l10n.exportFormatPdf
      else
        switch (o.format) {
          ExportFormat.xlsx => l10n.exportSummaryExcel,
          ExportFormat.pdf => l10n.exportFormatPdf,
          ExportFormat.csv => l10n.exportSummaryCsv(
            ExportService.plannedFiles(o, l10n, DateTime.now()).length,
          ),
        },
      if (!o.isTickets)
        o.sales && o.inventory
            ? l10n.exportSummaryData
            : (o.sales ? l10n.exportSales : l10n.exportInventory),
    ];
    if (o.needsSales) {
      if (_salesFailed) {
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


  /// Dos columnas en pantalla ancha, solo con vista previa (Play). En GitHub,
  /// sin vistas previas, siempre una columna centrada.
  bool _wideLayout(double width) {
    return false;
  }

  /// Selector «Datos | Tickets»: cabecera fija, no hace scroll con el
  /// contenido. Solo en Google Play (EXP-012).
  Widget? _modeHeader() {
    return null;
  }


  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final page = AppSpacing.page(context);
    // Tablet / pantalla ancha: dos columnas como el gráfico del Inicio
    // (opciones a la izquierda; vista previa, resumen y botón a la derecha)
    final wide = _wideLayout(width);
    final side = math.max(page, (width - 720) / 2);
    final o = _options;
    final summary = _summary();
    final blocked = o.isTickets && summary != null && summary.isEmpty;

    // Abajo, fijo: lo que saldrá y el botón
    final exportButton = FilledButton.icon(
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
      onPressed: !o.hasContent || blocked || _busy ? null : _export,
      icon: _busy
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
    final summaryBox = Semantics(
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
                    _summaryLine(summary),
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

    final modeHeader = _modeHeader();
    // Qué exportar (modo Datos)
    final whatSection = <Widget>[
      if (o.mode == ExportMode.data) ...[
        _groupLabel(l10n.exportWhatSection),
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
                  onTap: _busy ? null : () => _set(toggle()),
                  trailing: Checkbox(
                    value: value,
                    onChanged: _busy ? null : (_) => _set(toggle()),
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
    ];
    // Productos desactivados en el inventario exportado (EXP-003)
    final inactiveRow = MergeSemantics(
      child: SettingsRow(
        icon: Icons.inventory_outlined,
        title: l10n.exportInactiveTitle,
        subtitle: o.includeInactive
            ? l10n.exportInactiveHint
            : l10n.exportInactiveOff,
        onTap: _busy
            ? null
            : () => _set(o.copyWith(includeInactive: !o.includeInactive)),
        trailing: Switch(
          value: o.includeInactive,
          onChanged: _busy ? null : (v) => _set(o.copyWith(includeInactive: v)),
        ),
      ),
    );
    final showInactive = o.mode == ExportMode.data && o.inventory;
    // Periodo, ocultos y desactivados, en un grupo estilo Ajustes
    final periodSection = <Widget>[
      // Solo Inventario: los desactivados van en su propio grupo
      if (!o.needsSales && showInactive) ...[
        _groupLabel(l10n.exportIncludeSection),
        SettingsGroup(children: [inactiveRow]),
        const SizedBox(height: AppSpacing.lg),
      ],
      if (o.needsSales) ...[
        _groupLabel(l10n.exportPeriodSection),
        SettingsGroup(
          key: _periodKey,
          children: [
            SettingsRow(
              icon: o.period.kind == ExportPeriodKind.fair
                  ? Icons.storefront_outlined
                  : Icons.date_range_outlined,
              title: _periodLabel(o.period),
              subtitle: _salesFailed
                  ? null
                  : (summary == null
                        ? l10n.exportSummaryCounting
                        : l10n.exportSummaryTickets(summary.tickets)),
              onTap: _busy ? null : _pickPeriod,
            ),
            MergeSemantics(
              child: SettingsRow(
                icon: Icons.archive_outlined,
                title: l10n.exportHiddenTitle,
                subtitle: o.includeHidden
                    ? l10n.exportHiddenHint
                    : l10n.exportHiddenOff,
                onTap: _busy
                    ? null
                    : () => _set(o.copyWith(includeHidden: !o.includeHidden)),
                trailing: Switch(
                  value: o.includeHidden,
                  onChanged: _busy
                      ? null
                      : (v) => _set(o.copyWith(includeHidden: v)),
                ),
              ),
            ),
            if (showInactive) inactiveRow,
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    ];
    var pdfHint = l10n.exportFormatPdfHintBasic;
    final formatSection = <Widget>[
      if (o.mode == ExportMode.data) ...[
        _groupLabel(l10n.exportFormatSection),
        // Móvil: un desplegable con el formato elegido
        if (!wide)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ExportDropdownRow<ExportFormat>(
              key: _outputKey,
              tooltip: l10n.exportFormatSection,
              value: o.format,
              onChanged: _busy
                  ? null
                  : (format) => _set(o.copyWith(format: format)),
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
                key: format == ExportFormat.pdf ? _outputKey : null,
                icon: icon,
                title: title,
                hint: hint,
                recommended: format == ExportFormat.pdf,
                selected: o.format == format,
                onTap: _busy ? null : () => _set(o.copyWith(format: format)),
              ),
            ),
        ],
      ],
    ];
    // El papel (Tickets) o el formato (Datos): siempre después del periodo,
    // en móvil y en tablet (EXP-001)
    final outputSection = <Widget>[
      ...formatSection,
    ];
    final leading = <Widget>[...whatSection, ...periodSection];

    final drawer = widget.fromMenu ? appDrawer(context) : null;
    final scaffold = Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(l10n.exportTitle),
        actions: [
          HelpButton(
            onPressed: () => CoachGuide.replay(context, 'export', _guideSteps),
          ),
        ],
      ),
      drawer: drawer,
      body: _modeSwipe(
        Builder(
          builder: (context) {
            Widget? header(double h) => modeHeader == null
                ? null
                : Padding(
                    padding: EdgeInsets.fromLTRB(h, page, h, AppSpacing.sm),
                    child: KeyedSubtree(key: _modeKey, child: modeHeader),
                  );
            Widget bottom(double h) => DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.outlineVariant)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(h, AppSpacing.md, h, page),
                  child: Column(
                    key: _exportKey,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      summaryBox,
                      const SizedBox(height: AppSpacing.sm),
                      exportButton,
                    ],
                  ),
                ),
              ),
            );
            return Column(
              children: [
                ?header(side),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      side,
                      modeHeader == null ? page : AppSpacing.sm,
                      side,
                      page,
                    ),
                    children: [
                      ...leading,
                      ...outputSection,
                    ],
                  ),
                ),
                bottom(side),
              ],
            );
          },
        ),
      ),
    );
    // Desde el menú, deslizar a la derecha abre el menú como en sus hermanas
    // (CORE-012); desde el historial no hay menú, solo la flecha de atrás
    if (drawer == null) return scaffold;
    return DrawerSwipe(scaffoldKey: _scaffoldKey, child: scaffold);
  }
}

/// Título de grupo con el mismo aire que Copias y Ajustes (`DataSectionLabel`):
/// un poco de margen a los lados y separado de las filas que agrupa.
Widget _groupLabel(String text) => SectionLabel(
  text,
  padding: const EdgeInsets.fromLTRB(4, 0, 4, AppSpacing.sm),
);
