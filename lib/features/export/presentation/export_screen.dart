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
import '../../../l10n/app_localizations_ext.dart';
import '../../sales/data/datasources/sale_local_datasource.dart';
import '../../sales/data/repositories/sale_repository_imp.dart';
import '../../sales/domain/sale.dart';
import '../../inventory/domain/product.dart';
import '../../inventory/domain/product_category.dart';
import '../../packs/data/datasources/pack_local_datasource.dart';
import '../../packs/data/repositories/pack_repository_impl.dart';
import '../../packs/domain/pack.dart';
import '../data/export_service.dart';
import '../domain/export_options.dart';
import '../domain/export_period.dart';
import '../domain/export_summary.dart';
import 'widgets/export_done_dialog.dart';
import 'widgets/export_data_sections.dart';
import 'widgets/export_summary_bar.dart';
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
    this.loadPacks,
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
  final Future<List<Pack>> Function()? loadPacks;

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

  /// Si hay packs, el inventario lleva una hoja o un archivo más (EXP-003).
  bool _hasPacks = false;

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
    _loadPacks();
    // Una sola guía para toda la pantalla: sus pasos se adaptan al modo
    // (también si se abre ya en Pegatinas) y el «?» la repite (CORE-014)
    CoachGuide.showOnce(context, 'export', _guideSteps);
  }


  /// Lo que entra en la exportación; null mientras se leen las ventas.
  ExportSummary? _summary() => _sales == null
      ? null
      : ExportSummary.from(_sales!, _options, DateTime.now());

  Future<void> _loadPacks() async {
    try {
      final load =
          widget.loadPacks ??
          () => PackRepositoryImpl(PackLocalDatasource()).getPacks();
      final packs = await load();
      if (mounted) setState(() => _hasPacks = packs.isNotEmpty);
    } catch (_) {
      // Solo anuncia los archivos: si la BD falla de verdad, lo dice exportar
    }
  }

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

  /// El contenido entra deslizándose al cambiar de modo, como en el gráfico
  /// de balance (EXP-012).
  Widget _shifting(Widget child) =>
      TabShift(index: _options.mode.index, child: child);

  /// Cada modo recuerda su propio desplazamiento: al cambiar, el nuevo no
  /// aparece a medio bajar.
  Key get _modeListKey => PageStorageKey('export-${_options.mode.name}');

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

    final modeHeader = _modeHeader();
    final sections = <Widget>[
      if (o.mode == ExportMode.data)
        ExportWhatSection(options: o, busy: _busy, onChanged: _set),
      if (!o.isLabels)
        ExportPeriodSection(
          options: o,
          busy: _busy,
          onChanged: _set,
          summary: summary,
          salesFailed: _salesFailed,
          periodLabel: _periodLabel(o.period),
          onPickPeriod: _pickPeriod,
          targetKey: _periodKey,
        ),
      // El papel (Tickets) o el formato (Datos): siempre después del periodo,
      // en móvil y en tablet (EXP-001)
      if (o.mode == ExportMode.data)
        ExportFormatSection(
          options: o,
          busy: _busy,
          onChanged: _set,
          wide: wide,
          targetKey: _outputKey,
        ),
    ];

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
                  child: ExportSummaryBar(
                    key: _exportKey,
                    options: o,
                    summary: summary,
                    salesFailed: _salesFailed,
                    hasPacks: _hasPacks,
                    busy: _busy,
                    onExport: _export,
                  ),
                ),
              ),
            );
            return Column(
              children: [
                ?header(side),
                Expanded(
                  child: _shifting(
                    ListView(
                      key: _modeListKey,
                      padding: EdgeInsets.fromLTRB(
                        side,
                        modeHeader == null ? page : AppSpacing.sm,
                        side,
                        page,
                      ),
                      children: [
                        ...sections,
                      ],
                    ),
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
