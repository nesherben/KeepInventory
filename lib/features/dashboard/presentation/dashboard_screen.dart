import '../../../core/theme/app_theme.dart';
import '../../../core/shared_widgets/coach_marks.dart';
import 'widgets/backup_reminder_banner.dart';
import '../../../core/shared_widgets/app_side_rail.dart';
import 'widgets/dashboard_overview_panels.dart';
import 'widgets/dashboard_summary_sheets.dart';
import 'widgets/dashboard_summary_grid.dart';
import '../domain/dashboard_today_summary.dart';
import '../domain/dashboard_cash_trend.dart';
import 'widgets/cash_trend_curve.dart';
import 'widgets/payment_share_row.dart';

import '../../inventory/domain/inventory_view.dart';
import '../../inventory/domain/product.dart';
import '../../sales/data/datasources/sale_local_datasource.dart';
import '../../sales/data/repositories/sale_repository_imp.dart';
import '../../sales/domain/offer_savings.dart';
import '../../sales/domain/sale.dart';
import '../../promotions/presentation/promotion_label.dart';
import '../../inventory/data/repositories/product_repository_impl.dart';
import '../../inventory/data/datasources/product_local_datasource.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

// Rutas actualizadas a la arquitectura modular
import '../../../core/shared_widgets/app_drawer.dart';
import '../../../core/shared_widgets/play_promo.dart';
import '../../../core/shared_widgets/app_alerts.dart'; // 💡 Importamos tus AppAlerts
import '../../../core/config/app_flavor.dart';
import '../../../core/services/app_preferences.dart';
import '../../../core/shared_widgets/app_ui.dart';
import '../../../core/shared_widgets/equal_height_row.dart';
import '../../../core/shared_widgets/blinking_eye_icon.dart';
import '../../../core/shared_widgets/privacy_toggle.dart';
import '../data/datasources/dashboard_local_datasource.dart';
import '../data/repositories/dashboard_repository_impl.dart';
import '../../../../core/services/github_update_service.dart';
import '../../../../core/services/update_download_service.dart';

// Importa tu paleta de colores
import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';

import 'widgets/dashboard_chart.dart'; // Ajusta esta ruta si es distinta
import 'widgets/update_available_dialog.dart';
import 'widgets/update_download_banner.dart';

import 'package:keepinventory/core/services/feedback_service.dart';
import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';

import '../../../core/shared_widgets/drawer_swipe.dart';

/// Inicio: caja, resumen de hoy, almacén y avisos.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _dashboardRepository = DashboardRepositoryImpl(
    DashboardLocalDatasource(),
  );

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool _isLoading = true;

  /// Ya se leyeron las cifras alguna vez: si falla al refrescar, se conservan.
  bool _hasData = false;

  /// Falló la carga sin cifras previas: error con «Reintentar» (CORE-032).
  bool _loadFailed = false;
  List<Sale> _recentSales = [];

  // Guía de la pantalla (mini tutorial): elementos que se iluminan
  final _mainKey = GlobalKey();
  final _metricsKey = GlobalKey();
  final _chartKey = GlobalKey();
  final _privacyKey = GlobalKey();
  bool _guideTried = false;

  List<CoachStep> _guideSteps() {
    final l10n = context.l10n;
    return [
      CoachStep(target: _mainKey, text: l10n.coachDashMain),
      CoachStep(target: _metricsKey, text: l10n.coachDashMetrics),
      CoachStep(target: _chartKey, text: l10n.coachDashChart),
      CoachStep(target: _privacyKey, text: l10n.coachDashPrivacy),
    ];
  }

  List<Product> _lowStock = [];
  // Cifras de hoy y stock por reponer (móvil)
  Timer? _minuteTimer;

  // Últimas fechas con ventas de la tarjeta de caja (DASH-015)
  DashboardCashTrend _cashTrend = DashboardCashTrend.empty;
  DashboardTodaySummary _today = DashboardTodaySummary.from(
    const [],
    const [],
    DateTime.now(),
  );

  bool get _isPrivacyModeEnabled => AppPreferences.privacyModeEnabled.value;

  double _totalRevenue = 0;
  double _inventoryCost = 0;
  double _expectedRevenue = 0;
  double _actualNetProfit = 0;

  /// Lo que se dejó de ganar con ofertas (PROMO-012) y las ventas que las
  /// llevan, para desglosarlas en el balance.
  double _offersLost = 0;
  List<Sale> _offerSales = const [];
  Map<String, double> _dailySales = {};
  Map<String, double> _dailyNetProfits = {};
  Map<PaymentMethod, double> _revenueByMethod = {};
  Map<String, Map<PaymentMethod, double>> _revenueByMethodPerGroup = {};

  static bool _hasCheckedForUpdate = false;

  @override
  void initState() {
    super.initState();
    AppPreferences.privacyModeEnabled.addListener(_onPrivacyModeChanged);
    _loadMetrics();
    // «Último hace N min» de Tickets de hoy: se refresca cada minuto
    _minuteTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted && _today.lastTicket != null) setState(() {});
    });

    if (AppFlavor.hasSelfUpdater && !_hasCheckedForUpdate) {
      _hasCheckedForUpdate = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkForAppUpdates(); // Comprobación automática silenciosa
      });
    }
  }

  @override
  void dispose() {
    AppPreferences.privacyModeEnabled.removeListener(_onPrivacyModeChanged);
    _minuteTimer?.cancel();
    super.dispose();
  }

  void _onPrivacyModeChanged() {
    if (mounted) setState(() {});
  }

  // El ojo cambia al momento y los importes al cerrarse el párpado
  void _togglePrivacyMode() => PrivacyToggle.toggle(context);

  // 💡 Añadido el parámetro 'manual' para distinguir si pulsaste el botón
  Future<void> _checkForAppUpdates({bool manual = false}) async {
    // Con una descarga en marcha o lista, el botón informa de ella
    final update = UpdateDownloadService.state.value;
    if (manual && update.phase == UpdateDownloadPhase.downloading) {
      AppAlerts.showInfo(
        context,
        context.l10n.updateDownloading(_updatePercent(update)),
      );
      return;
    }
    if (manual && update.phase == UpdateDownloadPhase.ready) {
      await UpdateDownloadBanner.install(context);
      return;
    }
    try {
      if (!manual) {
        await Future.delayed(const Duration(seconds: 2));
      } else {
        // Aviso visual rápido si el usuario le dio al botón
        AppAlerts.showInfo(
          context,
          context.l10n.updateSearching,
          duration: const Duration(seconds: 2),
        );
      }

      if (!mounted) return;

      final updateInfo = await GithubUpdateService.checkForUpdate(
        context.l10n,
        throwOnError: manual,
      );

      // Si no hay actualizaciones o falló la conexión
      if (updateInfo == null) {
        if (manual && mounted) {
          AppAlerts.showSuccess(context, context.l10n.updateLatest);
        } else if (mounted) {
          // Sin actualización pendiente: aviso de la versión de Google Play
          await PlayPromo.showOnLaunch(context);
        }
        return;
      }

      if (!mounted) return;

      final String version =
          updateInfo['version']?.toString() ??
          context.l10n.updateUnknownVersion;
      final String notes =
          updateInfo['notes']?.toString() ?? context.l10n.updateNoNotes;
      final String url = updateInfo['url']?.toString() ?? '';

      // Ya se está descargando o espera en la franja de Inicio
      if (url.isEmpty || UpdateDownloadService.handles(version)) return;

      final notificationTitle = context.l10n.updateNotificationTitle(version);
      showAppDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => UpdateAvailableDialog(
          version: version,
          notes: notes,
          onUpdate: () => UpdateDownloadService.start(
            url: url,
            version: version,
            title: notificationTitle,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error checking for app updates: $e');
      if (manual && mounted) {
        AppAlerts.showError(context, context.l10n.updateConnectionError);
      }
    }
  }

  static String _updatePercent(UpdateDownloadState update) =>
      ((update.progress ?? 0) * 100).toStringAsFixed(0);

  Future<void> _loadMetrics() async {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });

    try {
      final revenue = await _dashboardRepository.getTotalRevenue();
      final cost = await _dashboardRepository.getInventoryCost();
      final expected = await _dashboardRepository.getExpectedRevenue();
      final netProfit = await _dashboardRepository.getActualNetProfit();
      final dailySales = await _dashboardRepository.getDailySales();
      final dailyNetProfits = await _dashboardRepository.getDailyNetProfits();
      final revenueByMethod = await _dashboardRepository
          .getRevenueByPaymentMethod();
      final revenueByMethodPerGroup = await _dashboardRepository
          .getRevenueByPaymentMethodPerGroup();
      // Paneles de la tablet: últimos tickets y stock que se acaba
      final sales = await SaleRepositoryImpl(SaleLocalDatasource()).getSales();
      sales.sort((a, b) => b.date.compareTo(a.date));
      final products = await ProductRepositoryImpl(ProductLocalDatasource())
          .getProducts();
      final low =
          products
              .where((p) => StockLevel.of(p.units) != StockLevel.ok)
              .toList()
            ..sort((a, b) => a.units.compareTo(b.units));

      if (!mounted) return;
      setState(() {
        _totalRevenue = revenue;
        _inventoryCost = cost;
        _expectedRevenue = expected;
        _actualNetProfit = netProfit;
        _offerSales = [
          for (final s in sales)
            if (OfferSavings.total([s]) > 0) s,
        ];
        _offersLost = OfferSavings.total(_offerSales);
        _dailySales = dailySales;
        _dailyNetProfits = dailyNetProfits;
        _revenueByMethod = revenueByMethod;
        _revenueByMethodPerGroup = revenueByMethodPerGroup;
        _recentSales = sales.take(5).toList();
        _lowStock = low.take(5).toList();
        _today = DashboardTodaySummary.from(sales, products, DateTime.now());
        _cashTrend = DashboardCashTrend.from(sales);
        _isLoading = false;
        _hasData = true;
        _loadFailed = false;
      });
      _checkFirstSteps();
    } catch (e, stack) {
      reportLoadError(e, stack);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        // Nunca ceros que parezcan datos reales (DASH-001)
        _loadFailed = !_hasData;
      });
      if (_hasData) {
        AppAlerts.showError(context, context.l10n.loadErrorReload);
      }
    }
  }

  /// Sin productos: la entrada Inventario del menú parpadea y, la primera
  /// vez, el menú se abre solo para enseñar por dónde empezar.
  Future<void> _checkFirstSteps() async {
    final products = await ProductRepositoryImpl(ProductLocalDatasource())
        .getProducts();
    final empty = products.isEmpty;
    AppDrawer.catalogEmpty.value = empty;
    if (!empty || AppPreferences.menuHintShown) {
      // Con el inventario vacío la primera vez, el menú que se abre solo
      // ocupa ese momento: la guía sale en otra visita
      if (mounted && !_guideTried) {
        _guideTried = true;
        CoachGuide.showOnce(context, 'dashboard', _guideSteps);
      }
      return;
    }
    // Esperar a que Inicio esté a la vista (p. ej. tras cerrar el tutorial)
    for (var i = 0; i < 240; i++) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent ?? false) break;
    }
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    await AppPreferences.markMenuHintShown();
    // Con la barra lateral de tablet no hace falta abrir el menú: la pista es
    // la guía de Inicio
    if (AppShell.railVisible) {
      if (mounted && !_guideTried) {
        _guideTried = true;
        CoachGuide.showOnce(context, 'dashboard', _guideSteps);
      }
      return;
    }
    _scaffoldKey.currentState?.openDrawer();
  }

  void _openFullScreenChart() {
    FeedbackService.select();
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final navigator = Navigator.of(context);
    Navigator.push(
      context,
      PullToCloseRoute<void>(
        context: context,
        builder: (context) => FullScreenChartScreen(
          dailySales: _dailySales,
          dailyNetProfits: _dailyNetProfits,
          revenueByMethodPerGroup: _revenueByMethodPerGroup,
          offersPerGroup: OfferSavings.byGroup(
            _offerSales,
            (item) => soldPromotionLabel(l10n, locale, item),
          ),
          onOpenTickets: (group) => navigator.pushNamedAndRemoveUntil(
            '/history',
            (_) => false,
            arguments: group,
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double amount) {
    if (_isPrivacyModeEnabled) {
      return '•••••• €';
    }
    return context.money(amount);
  }

  /// Cifra de la tarjeta de la caja: abreviada, solo si la entera no
  /// cabe (CORE-037); su ficha lleva siempre la exacta.
  String _formatCurrencyShort(double amount) =>
      _isPrivacyModeEnabled ? '•••••• €' : context.moneyShort(amount);

  Widget _buildChartButton() {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      key: _chartKey,
      onTap: _openFullScreenChart,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          IconBadge(Icons.bar_chart_rounded, color: colors.primary, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.chartButtonTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.chartButtonSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }

  /// Ficha de la caja con lo cobrado por cada método, para cuadrar caja; igual
  /// que las de las demás tarjetas (DASH-002).
  void _openCashSheet() {
    FeedbackService.select();
    final l10n = context.l10n;
    final last = _cashTrend.last;
    showSummarySheet(
      context,
      icon: Icons.account_balance_wallet_outlined,
      color: Theme.of(context).colorScheme.primary,
      title: l10n.dashCash,
      value: _formatCurrency(_totalRevenue),
      info: l10n.dashCashInfo,
      valueNote: last == null ? null : Text(_lastDateDelta(last.total)),
      details: [
        SectionLabel(
          l10n.revenueByPaymentMethod,
          padding: const EdgeInsets.only(top: 4, bottom: 4),
        ),
        // Métodos de la caja más los que tengan importe (SALES-005)
        for (final method in PaymentMethod.shownIn(_revenueByMethod))
          PaymentShareRow(
            method: method,
            amount: _revenueByMethod[method] ?? 0,
            total: PaymentShareRow.totalOf(_revenueByMethod),
            amountText: _formatCurrency(_revenueByMethod[method] ?? 0),
          ),
      ],
      actionLabel: l10n.summaryOpenTickets,
      onAction: () =>
          Navigator.pushNamedAndRemoveUntil(context, '/history', (_) => false),
    );
  }

  String _lastDateDelta(double total, {bool short = false}) =>
      context.l10n.cashLastDateDelta(
        _isPrivacyModeEnabled
            ? '••••••'
            : (short ? context.amountShort(total) : context.amount(total)),
      );

  /// Últimos tickets y stock bajo, en dos columnas (tablet).
  Widget _buildOverviewPanels(OverviewPart part) => DashboardOverviewPanels(
    part: part,
    recentSales: _recentSales,
    lowStock: _lowStock,
    hideAmounts: _isPrivacyModeEnabled,
    onOpenTickets: () =>
        Navigator.pushNamedAndRemoveUntil(context, '/history', (_) => false),
    onOpenInventory: () =>
        Navigator.pushNamedAndRemoveUntil(context, '/inventory', (_) => false),
  );

  /// Resumen "Hoy" y "Almacén y balance": el mismo en móvil y tablet.
  Widget _buildSummaryGrid() => DashboardSummaryGrid(
    firstTileKey: _metricsKey,
    today: _today,
    inventoryCost: _inventoryCost,
    expectedRevenue: _expectedRevenue,
    netProfit: _actualNetProfit,
    totalRevenue: _totalRevenue,
    offersLost: _offersLost,
    hideAmounts: _isPrivacyModeEnabled,
    onOpenTickets: () =>
        Navigator.pushNamedAndRemoveUntil(context, '/history', (_) => false),
    onOpenInventory: () =>
        Navigator.pushNamedAndRemoveUntil(context, '/inventory', (_) => false),
  );

  Widget _buildMainCard(bool isWideScreen) {
    final cashStyle = TextStyle(
      color: Colors.white,
      fontSize: isWideScreen ? 40 : 36,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
    );
    // 💡 Obtenemos el color primario actual dinámicamente desde el tema aplicado
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          // Con el color principal, siempre legible en blanco
          colors: AppTheme.cashGradient(
            primaryColor,
            Theme.of(context).brightness,
          ),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _openCashSheet,
            child: Stack(
              children: [
                // Dibujo de fondo solo sin mini gráfico (no se pisan)
                if (_cashTrend.isEmpty)
                  Positioned(
                    right: -25,
                    bottom: -25,
                    child: Icon(
                      Icons.point_of_sale,
                      size: 130,
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.all(isWideScreen ? 28 : 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: Colors.white,
                                  size: 13,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  context.l10n.cashDesk,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.trending_up,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      // Cuenta hasta la cifra al abrir Inicio (SALES-019)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: FitAmount(
                              _formatCurrency(_totalRevenue),
                              short: _formatCurrencyShort(_totalRevenue),
                              style: cashStyle,
                              builder: (abbreviated) => CountUpText(
                                value: _totalRevenue,
                                format: abbreviated
                                    ? _formatCurrencyShort
                                    : _formatCurrency,
                                style: cashStyle,
                              ),
                            ),
                          ),
                          // Curva del acumulado en las 5 últimas fechas (DASH-015)
                          if (!_cashTrend.isEmpty) ...[
                            const SizedBox(width: 12),
                            // Cómo ha crecido la caja en las 5 últimas
                            // fechas: centrada con la cifra
                            CashTrendCurve(values: _cashTrend.cumulative),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          if (_cashTrend.last case final last?)
                            // Lo cobrado en la última fecha con ventas
                            Expanded(
                              child: FitAmount(
                                _lastDateDelta(last.total),
                                short: _lastDateDelta(last.total, short: true),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            )
                          else ...[
                            Icon(
                              Icons.info_outline,
                              color: Colors.white,
                              size: 13,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                context.l10n.cumulativeBalance,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                          // Pista visual: toca la tarjeta para ver el desglose
                          const Icon(
                            Icons.chevron_right,
                            color: Colors.white,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isWideScreen = screenWidth >= 600;

    return DrawerSwipe(
      scaffoldKey: _scaffoldKey,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(context.l10n.dashboardTitle),
          elevation: 0,
          actions: [
            if (!_loadFailed)
              HelpButton(
                onPressed: () =>
                    CoachGuide.replay(context, 'dashboard', _guideSteps),
              ),
            ValueListenableBuilder<bool>(
              valueListenable: PrivacyToggle.eyeClosed,
              builder: (context, closed, _) => IconButton(
                key: _privacyKey,
                icon: BlinkingEyeIcon(
                  closed: closed,
                  color: closed
                      ? Theme.of(context).colorScheme.secondary
                      : null,
                ),
                onPressed: _togglePrivacyMode,
                tooltip: closed
                    ? context.l10n.privacyOff
                    : context.l10n.privacyOn,
              ),
            ),
            // Buscar actualizaciones (en Play actualiza la tienda)
            if (AppFlavor.hasSelfUpdater)
              ValueListenableBuilder<UpdateDownloadState>(
                valueListenable: UpdateDownloadService.state,
                builder: (context, update, _) {
                  final downloading =
                      update.phase == UpdateDownloadPhase.downloading;
                  return IconButton(
                    icon: downloading
                        ? SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              value: update.progress,
                              strokeWidth: 3,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant,
                            ),
                          )
                        : const Icon(Icons.system_update_alt),
                    onPressed: () => _checkForAppUpdates(manual: true),
                    tooltip: downloading
                        ? context.l10n.updateDownloading(_updatePercent(update))
                        : context.l10n.searchUpdates,
                  );
                },
              ),
            const SizedBox(width: 8),
          ],
        ),
        drawer: appDrawer(context),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
            ? LoadErrorState(onRetry: _loadMetrics)
            : RefreshIndicator(
                onRefresh: () {
                  FeedbackService.select();
                  return _loadMetrics();
                },
                child: ListView(
                  padding: AppSpacing.navSafe(
                    context,
                    EdgeInsets.all(isWideScreen ? 24.0 : 16.0),
                  ),
                  children: [
                    const BackupReminderBanner(),
                    if (AppFlavor.hasSelfUpdater) const UpdateDownloadBanner(),
                    if (isWideScreen) ...[
                      // Rejilla por filas (DASH-010): la caja y el gráfico
                      // acaban a ras del resumen; los dos paneles, iguales
                      EqualHeightRow(
                        gap: 20,
                        children: [
                          StretchColumn(
                            grow: 0,
                            children: [
                              KeyedSubtree(
                                key: _mainKey,
                                child: _buildMainCard(true),
                              ),
                              const SizedBox(height: 12),
                              _buildChartButton(),
                            ],
                          ),
                          StretchColumn(children: [_buildSummaryGrid()]),
                        ],
                      ),
                      const SizedBox(height: 20),
                      EqualHeightRow(
                        gap: 20,
                        children: [
                          _buildOverviewPanels(OverviewPart.tickets),
                          _buildOverviewPanels(OverviewPart.stock),
                        ],
                      ),
                    ] else ...[
                      KeyedSubtree(key: _mainKey, child: _buildMainCard(false)),
                      const SizedBox(height: 16),
                      _buildChartButton(),
                      const SizedBox(height: 12),
                      // Resúmenes compactos con icono; al tocarlos sale una
                      // ficha que explica la cifra
                      _buildSummaryGrid(),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}
