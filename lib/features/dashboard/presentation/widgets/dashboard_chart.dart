import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/services/app_preferences.dart';
import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/blinking_eye_icon.dart';
import '../../../../core/shared_widgets/coach_marks.dart';
import '../../../../core/shared_widgets/privacy_toggle.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../sales/domain/offer_savings.dart';
import '../../../sales/domain/payment_method.dart';
import '../../../sales/presentation/widgets/payment_method_widgets.dart';

import 'package:keepinventory/core/services/feedback_service.dart';

part 'dashboard_chart_painters.dart';

/// Pantalla de balance por ferias y días.
///
/// Estructura (de arriba abajo): filtro → cifras clave → gráfico de barras
/// apiladas por método de pago con marca de beneficio neto → detalle de la
/// barra seleccionada → historial completo (también sirve de vista tabla).
class FullScreenChartScreen extends StatefulWidget {
  final Map<String, double> dailySales;
  final Map<String, double> dailyNetProfits;
  final Map<String, Map<PaymentMethod, double>> revenueByMethodPerGroup;

  /// Lo que dejó de ganar cada oferta, por feria o día (DASH-019).
  final Map<String, List<OfferSaving>> offersPerGroup;

  /// Abre los tickets de una feria o un día (DASH-018); null = sin botón.
  final ValueChanged<String>? onOpenTickets;

  const FullScreenChartScreen({
    super.key,
    required this.dailySales,
    required this.dailyNetProfits,
    this.revenueByMethodPerGroup = const {},
    this.offersPerGroup = const {},
    this.onOpenTickets,
  });

  @override
  State<FullScreenChartScreen> createState() => _FullScreenChartScreenState();
}

enum _GroupFilter { all, fairs, days }

/// Un día suelto o una feria, con sus importes ya calculados.
class _Group {
  _Group({
    required this.key,
    required this.isFair,
    required this.revenue,
    required this.net,
    required this.methods,
  });

  final String key;
  final bool isFair;
  final double revenue;
  final double net;
  final Map<PaymentMethod, double> methods;

  static final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  double get margin => revenue > 0 ? net / revenue * 100 : 0;

  /// Etiqueta corta para el eje: "07/11" o el nombre de la feria.
  String get shortLabel {
    if (isFair) return key;
    final p = key.split('-');
    return '${p[2]}/${p[1]}';
  }

  String title(BuildContext context) {
    if (isFair) return context.l10n.chartFairTitle(key);
    final p = key.split('-');
    return context.l10n.chartDayTitle('${p[2]}/${p[1]}/${p[0]}');
  }
}

class _FullScreenChartScreenState extends State<FullScreenChartScreen>
    with TickerProviderStateMixin {
  static const double _columnWidth = 60;
  static const double _plotHeight = 200;
  static const double _labelHeight = 34;

  late bool _privacyActive;
  late final List<_Group> _groups;
  final _chartScroll = ScrollController();
  _GroupFilter _filter = _GroupFilter.all;
  String? _selectedKey;

  // Crecimiento de las barras al abrir y al cambiar de filtro: en ola de
  // izquierda a derecha entre las columnas visibles
  late final AnimationController _grow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  // Cambio de filtro: el contenido entra deslizándose desde el lado del
  // filtro nuevo (derecha si va hacia Días, izquierda si vuelve a Todos)
  late final AnimationController _shift = AnimationController(
    vsync: this,
    duration: TabShiftTransition.duration,
    value: 1,
  );
  int _shiftDirection = 1;

  // Guía de la pantalla (mini tutorial): elementos que se iluminan
  final _filterKey = GlobalKey();
  final _barsKey = GlobalKey();
  final _detailKey = GlobalKey();

  List<CoachStep> _guideSteps() {
    final l10n = context.l10n;
    return [
      CoachStep(target: _filterKey, text: l10n.coachChartFilter),
      CoachStep(target: _barsKey, text: l10n.coachChartBars),
      CoachStep(target: _detailKey, text: l10n.coachChartDetail),
    ];
  }

  @override
  void initState() {
    super.initState();
    _privacyActive = AppPreferences.privacyModeEnabled.value;
    AppPreferences.privacyModeEnabled.addListener(_onPrivacyModeChanged);
    _groups = _buildGroups();
    _selectedKey = _groups.isEmpty ? null : _groups.last.key;
    _scrollChartToEnd();
    _replayGrow();
    // Sin datos no hay nada que iluminar: la guía espera a tener alguno
    if (_groups.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) CoachGuide.showOnce(context, 'chart', _guideSteps);
      });
    }
  }

  @override
  void dispose() {
    AppPreferences.privacyModeEnabled.removeListener(_onPrivacyModeChanged);
    _chartScroll.dispose();
    _grow.dispose();
    _shift.dispose();
    _scrollEdges.dispose();
    super.dispose();
  }

  void _onPrivacyModeChanged() {
    if (mounted) {
      setState(() => _privacyActive = AppPreferences.privacyModeEnabled.value);
    }
  }

  void _replayGrow() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _grow.value = 1;
      } else {
        _grow.forward(from: 0);
      }
    });
    // Mientras llega el primer frame, las barras parten de cero
    if (_grow.value == 1) _grow.value = 0;
  }

  /// Avance (0–1) de la barra [index]: cada columna visible empieza un poco
  /// después que la de su izquierda.
  double _growOf(int index, int count, int visibleColumns) {
    final pos = math.max(0, index - (count - visibleColumns));
    final start = math.min(pos * 0.05, 0.4);
    return Curves.easeOutCubic.transform(
      ((_grow.value - start) / 0.6).clamp(0.0, 1.0),
    );
  }

  // El ojo cambia al momento y los importes al cerrarse el párpado
  void _togglePrivacyMode() => PrivacyToggle.toggle(context);

  /// Une los tres mapas en grupos, en orden cronológico (el de dailySales).
  List<_Group> _buildGroups() {
    final keys = <String>{
      ...widget.dailySales.keys,
      ...widget.dailyNetProfits.keys,
    };
    // Un importe infinito o NaN no se puede dibujar: cuenta como 0
    double finite(double? v) => v == null || !v.isFinite ? 0 : v;
    return [
      for (final key in keys)
        _Group(
          key: key,
          isFair: !_Group._datePattern.hasMatch(key),
          revenue: finite(widget.dailySales[key]),
          net: finite(widget.dailyNetProfits[key]),
          methods: widget.revenueByMethodPerGroup[key] ?? const {},
        ),
    ];
  }

  List<_Group> get _visibleGroups => switch (_filter) {
    _GroupFilter.all => _groups,
    _GroupFilter.fairs => _groups.where((g) => g.isFair).toList(),
    _GroupFilter.days => _groups.where((g) => !g.isFair).toList(),
  };

  void _scrollChartToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chartScroll.hasClients) {
        _chartScroll.jumpTo(_chartScroll.position.maxScrollExtent);
      }
    });
  }

  void _setFilter(_GroupFilter filter) {
    if (filter == _filter) return;
    _shiftDirection = filter.index > _filter.index ? 1 : -1;
    if (MediaQuery.disableAnimationsOf(context)) {
      _shift.value = 1;
    } else {
      _shift.forward(from: 0);
    }
    setState(() {
      _filter = filter;
      final visible = _visibleGroups;
      if (!visible.any((g) => g.key == _selectedKey)) {
        _selectedKey = visible.isEmpty ? null : visible.last.key;
      }
    });
    _scrollChartToEnd();
    _replayGrow();
  }

  /// Recorrido horizontal del gesto en curso; null cuando ya cambió el filtro.
  double? _swipe;

  /// Deslizar cambia de filtro sin esperar a soltar (DASH-016): a la izquierda
  /// el siguiente, a la derecha el anterior. Las barras, si tienen recorrido,
  /// se quedan con el gesto para desplazarse.
  void _onSwipeUpdate(DragUpdateDetails details) {
    final total = _swipe;
    if (total == null) return;
    final next = total + details.delta.dx;
    if (next.abs() < _swipeDistance) {
      _swipe = next;
      return;
    }
    _swipe = null;
    final index = _filter.index + (next < 0 ? 1 : -1);
    if (index < 0 || index >= _GroupFilter.values.length) return;
    FeedbackService.select();
    _setFilter(_GroupFilter.values[index]);
  }

  static const _swipeDistance = 60.0;

  /// Envuelve un bloque para que entre deslizándose y apareciendo al cambiar
  /// de filtro.
  Widget _shifting(Widget child) => TabShiftTransition(
    animation: _shift,
    direction: _shiftDirection,
    child: child,
  );

  /// Selecciona un grupo y centra su barra en el gráfico.
  void _select(String key, {bool scrollChart = false}) {
    FeedbackService.select();
    setState(() => _selectedKey = key);
    if (!scrollChart || !_chartScroll.hasClients) return;
    final index = _visibleGroups.indexWhere((g) => g.key == key);
    if (index < 0) return;
    final viewport = _chartScroll.position.viewportDimension;
    final target = (index * _columnWidth - (viewport - _columnWidth) / 2).clamp(
      0.0,
      _chartScroll.position.maxScrollExtent,
    );
    _chartScroll.animateTo(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  String _formatCurrency(double amount) {
    if (_privacyActive) return '•••••• €';
    return context.money(amount);
  }

  /// Totales de arriba cuando la cifra entera no cabe (CORE-037).
  String _formatCurrencyShort(double amount) =>
      _privacyActive ? '•••••• €' : context.moneyShort(amount);

  /// "68,6 %" (es) / "68.6 %" (en), con el separador decimal del idioma.
  String _formatPercent(double value) => context.percent(value, maxDecimals: 1);

  /// Margen de beneficio: con el ojo cerrado también se oculta (dice cuánto
  /// se gana), igual que en el Inicio.
  String _formatMargin(double value) =>
      _privacyActive ? '•• %' : _formatPercent(value);

  /// Métodos que aparecen en el gráfico (orden fijo): los de la caja más
  /// cualquier otro que tenga importe en alguna barra visible.
  List<PaymentMethod> _methodsInUse(List<_Group> groups) =>
      PaymentMethod.shownIn({
        for (final m in PaymentMethod.values)
          m: groups.fold(0.0, (sum, g) => sum + (g.methods[m] ?? 0).abs()),
      });

  // ---------------------------------------------------------------------------
  // Cabecera: filtro + cifras clave
  // ---------------------------------------------------------------------------

  Widget _buildFilter() {
    return AppTabs<_GroupFilter>(
      tabs: [
        AppTab(
          _GroupFilter.all,
          context.l10n.chartFilterAll,
          Icons.bar_chart_outlined,
        ),
        AppTab(
          _GroupFilter.fairs,
          context.l10n.chartFairs,
          Icons.storefront_outlined,
        ),
        AppTab(
          _GroupFilter.days,
          context.l10n.chartDays,
          Icons.calendar_today_outlined,
        ),
      ],
      selected: _filter,
      onChanged: (filter) {
        FeedbackService.select();
        _setFilter(filter);
      },
    );
  }

  Widget _buildSummary(List<_Group> groups) {
    final revenue = groups.fold<double>(0, (s, g) => s + g.revenue);
    final net = groups.fold<double>(0, (s, g) => s + g.net);
    final margin = revenue > 0 ? net / revenue * 100 : 0.0;
    return Row(
      children: [
        Expanded(
          child: _buildStatTile(
            context.l10n.chartTotalRevenue,
            _formatCurrency(revenue),
            _formatCurrencyShort(revenue),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatTile(
            context.l10n.chartTotalNet,
            _formatCurrency(net),
            _formatCurrencyShort(net),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatTile(
            context.l10n.chartMargin,
            revenue > 0 ? _formatMargin(margin) : '—',
          ),
        ),
      ],
    );
  }

  Widget _buildStatTile(String label, String value, [String? shortValue]) =>
      StatTile(label: label, value: value, shortValue: shortValue);

  // ---------------------------------------------------------------------------
  // Gráfico
  // ---------------------------------------------------------------------------

  Widget _buildChartCard(List<_Group> groups) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: groups.isEmpty
          ? SizedBox(
              height: _plotHeight,
              child: Center(
                child: Text(
                  context.l10n.chartNoDataForFilter,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLegend(groups),
                const SizedBox(height: 16),
                _buildPlot(groups),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    context.l10n.chartTapHint,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  /// Leyenda: color = método (siempre con nombre), marca = beneficio neto.
  Widget _buildLegend(List<_Group> groups) {
    final ink = Theme.of(context).colorScheme.onSurface;
    final textStyle = TextStyle(fontSize: 12, color: ink);
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final method in _methodsInUse(groups))
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: method.colorOf(context),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text(method.label(context), style: textStyle),
            ],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 16, height: 3, color: ink),
            const SizedBox(width: 6),
            Text(context.l10n.chartNetProfit, style: textStyle),
          ],
        ),
      ],
    );
  }

  Widget _buildPlot(List<_Group> groups) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    // Escala única en € (ingresos y beneficio comparten unidad → un solo eje)
    var maxValue = groups.fold<double>(
      0,
      (m, g) => math.max(m, math.max(g.revenue, g.net)),
    );
    final minValue = groups.fold<double>(0, (m, g) => math.min(m, g.net));
    final ticks = _niceTicks(minValue, maxValue <= 0 ? 1 : maxValue);
    final scale = _Scale(ticks.first, ticks.last, _plotHeight);
    maxValue = ticks.last;
    final locale = Localizations.localeOf(context).toString();
    // El hueco crece hasta un tope; si no llega, las marcas se abrevian
    final axisWidth = _privacyActive
        ? 44.0
        : _AxisLabelsPainter.widthFor(ticks, locale);

    final methods = _methodsInUse(groups);
    final methodColors = {for (final m in methods) m: m.colorOf(context)};

    return SizedBox(
      height: _plotHeight + _labelHeight,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Eje Y (oculto en modo privacidad)
          SizedBox(
            width: axisWidth,
            height: _plotHeight,
            child: CustomPaint(
              painter: _AxisLabelsPainter(
                ticks: _privacyActive ? const [] : ticks,
                scale: scale,
                color: colors.onSurfaceVariant,
                locale: locale,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: _plotHeight,
                  child: CustomPaint(
                    painter: _GridPainter(
                      ticks: ticks,
                      scale: scale,
                      gridColor: colors.outlineVariant.withValues(alpha: 0.5),
                      baselineColor: colors.outline,
                    ),
                  ),
                ),
                NotificationListener<ScrollMetricsNotification>(
                  onNotification: (n) {
                    _updateScrollEdges(n.metrics);
                    return false;
                  },
                  child: NotificationListener<ScrollUpdateNotification>(
                    onNotification: (n) {
                      _updateScrollEdges(n.metrics);
                      return false;
                    },
                    child: ValueListenableBuilder<(bool, bool)>(
                      valueListenable: _scrollEdges,
                      builder: (context, edges, list) => ShaderMask(
                        blendMode: BlendMode.dstIn,
                        shaderCallback: (rect) =>
                            _edgeFade(rect, edges.$1, edges.$2),
                        child: list,
                      ),
                      child: _buildBars(groups, scale, methods, methodColors),
                    ),
                  ),
                ),
                // Flechas que avisan de que hay más barras por ese lado
                ValueListenableBuilder<(bool, bool)>(
                  valueListenable: _scrollEdges,
                  builder: (context, edges, _) => Positioned.fill(
                    bottom: _labelHeight,
                    child: IgnorePointer(
                      child: Row(
                        children: [
                          _ScrollHint(
                            visible: edges.$1,
                            icon: Icons.chevron_left,
                          ),
                          const Spacer(),
                          _ScrollHint(
                            visible: edges.$2,
                            icon: Icons.chevron_right,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Hay barras ocultas a la izquierda / a la derecha del gráfico.
  final _scrollEdges = ValueNotifier<(bool, bool)>((false, false));

  void _updateScrollEdges(ScrollMetrics m) {
    if (m.axis != Axis.horizontal) return;
    _scrollEdges.value = (m.extentBefore > 1, m.extentAfter > 1);
  }

  /// Máscara que difumina los bordes con más barras detrás.
  Shader _edgeFade(Rect rect, bool before, bool after) {
    const fade = 28.0;
    final stop = (fade / rect.width).clamp(0.0, 0.5);
    return LinearGradient(
      colors: [
        before ? Colors.transparent : Colors.black,
        Colors.black,
        Colors.black,
        after ? Colors.transparent : Colors.black,
      ],
      stops: [0, stop, 1 - stop, 1],
    ).createShader(rect);
  }

  Widget _buildBars(
    List<_Group> groups,
    _Scale scale,
    List<PaymentMethod> methods,
    Map<PaymentMethod, Color> methodColors,
  ) {
    final colors = Theme.of(context).colorScheme;
    final surface = Theme.of(context).cardColor;
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: _grow,
        builder: (context, _) => ListView.builder(
          controller: _chartScroll,
          scrollDirection: Axis.horizontal,
          itemCount: groups.length,
          itemExtent: _columnWidth,
          itemBuilder: (context, index) {
            final group = groups[index];
            return _buildColumn(
              group,
              grow: _growOf(
                index,
                groups.length,
                (box.maxWidth / _columnWidth).ceil(),
              ),
              scale: scale,
              methods: methods,
              methodColors: methodColors,
              surface: surface,
              ink: colors.onSurface,
              selectedFill: colors.primary.withValues(alpha: 0.08),
            );
          },
        ),
      ),
    );
  }

  Widget _buildColumn(
    _Group group, {
    required double grow,
    required _Scale scale,
    required List<PaymentMethod> methods,
    required Map<PaymentMethod, Color> methodColors,
    required Color surface,
    required Color ink,
    required Color selectedFill,
  }) {
    final selected = group.key == _selectedKey;
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label:
          '${group.title(context)}: ${_formatCurrency(group.revenue)}, '
          '${context.l10n.chartNet(_formatCurrency(group.net))}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _select(group.key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: selected ? selectedFill : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              SizedBox(
                height: _plotHeight,
                width: double.infinity,
                // La barra elegida se ensancha con un pequeño rebote
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: selected ? 1 : 0),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  builder: (context, lift, _) => CustomPaint(
                    painter: _BarPainter(
                      grow: grow,
                      lift: lift,
                      group: group,
                      scale: scale,
                      methods: methods,
                      methodColors: methodColors,
                      surface: selected
                          ? Color.alphaBlend(selectedFill, surface)
                          : surface,
                      ink: ink,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: _labelHeight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    group.shortLabel,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      height: 1.15,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      color: selected
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 4–5 marcas "redondas" (1, 2, 5 × 10ⁿ) que cubren [min, max].
  static List<double> _niceTicks(double min, double max) {
    // Un importe infinito o NaN (dato raro en la BD) no debe romper la
    // gráfica: se cae a una escala de 0 a 1
    if (!min.isFinite) min = 0;
    if (!max.isFinite || max <= min) max = min + 1;
    final range = max - min;
    final rawStep = range / 4;
    final magnitude = math
        .pow(10, (math.log(rawStep) / math.ln10).floor())
        .toDouble();
    final normalized = rawStep / magnitude;
    final step =
        (normalized <= 1
            ? 1
            : normalized <= 2
            ? 2
            : normalized <= 5
            ? 5
            : 10) *
        magnitude;
    final start = (min / step).floor() * step;
    final end = (max / step).ceil() * step;
    return [for (var v = start; v <= end + step / 2; v += step) v];
  }

  // ---------------------------------------------------------------------------
  // Detalle de la barra seleccionada
  // ---------------------------------------------------------------------------

  Widget _buildDetailCard(_Group group) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final methods = [
      for (final m in PaymentMethod.values)
        if ((group.methods[m] ?? 0).abs() > 0.005) m,
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                group.isFair ? Icons.store : Icons.calendar_month,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  group.title(context),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildDetailValue(
                  context.l10n.chartTotalRevenue,
                  group.revenue,
                  _formatCurrency,
                ),
              ),
              Expanded(
                child: _buildDetailValue(
                  context.l10n.chartTotalNet,
                  group.net,
                  _formatCurrency,
                ),
              ),
              Expanded(
                child: _buildDetailValue(
                  context.l10n.chartMargin,
                  group.revenue > 0 ? group.margin : null,
                  _formatMargin,
                ),
              ),
            ],
          ),
          if (methods.isNotEmpty) ...[
            const Divider(height: 28),
            _detailHeading(context.l10n.revenueByPaymentMethod),
            const SizedBox(height: 8),
            for (final m in methods) _buildMethodRow(group, m),
          ],
          ..._buildOffers(group),
          if (widget.onOpenTickets != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.receipt_long_outlined, size: 18),
                label: Text(context.l10n.summaryOpenTickets),
                onPressed: () {
                  FeedbackService.select();
                  widget.onOpenTickets!(group.key);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailHeading(String text) => Text(
    text,
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.bold,
      letterSpacing: 0.5,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

  /// Lo que dejó de ganar cada promoción y combo del grupo, con su parte del
  /// total (DASH-019). No entra en ingresos, neto ni margen.
  List<Widget> _buildOffers(_Group group) {
    final offers = widget.offersPerGroup[group.key] ?? const <OfferSaving>[];
    if (offers.isEmpty) return const [];
    final total = offers.fold<double>(0, (t, o) => t + o.amount);
    return [
      const Divider(height: 28),
      Row(
        children: [
          Expanded(child: _detailHeading(context.l10n.offersLostSection)),
          const SizedBox(width: 8),
          CountUpText(
            value: total,
            format: _formatCurrency,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      const SizedBox(height: 8),
      for (final o in offers)
        _buildShareRow(
          icon: o.isCombo ? Icons.extension : Icons.local_offer_outlined,
          color: AppColors.accent,
          label: o.name,
          amount: o.amount,
          share: o.amount / total,
        ),
    ];
  }

  /// Cifra del detalle: al cambiar de barra cuenta desde la anterior.
  /// Sin valor (margen sin ingresos) muestra "—".
  Widget _buildDetailValue(
    String label,
    double? value,
    String Function(double) format,
  ) {
    const style = TextStyle(fontSize: 15, fontWeight: FontWeight.bold);
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: value == null
              ? const Text('—', style: style)
              : CountUpText(value: value, format: format, style: style),
        ),
      ],
    );
  }

  Widget _buildMethodRow(_Group group, PaymentMethod method) {
    final amount = group.methods[method] ?? 0;
    return _buildShareRow(
      icon: method.icon,
      color: method.colorOf(context),
      label: method.label(context),
      amount: amount,
      share: group.revenue > 0 ? amount / group.revenue : 0.0,
    );
  }

  /// Fila: icono · nombre · importe · % con barra de proporción.
  Widget _buildShareRow({
    required IconData icon,
    required Color color,
    required String label,
    required double amount,
    required double share,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              CountUpText(
                value: amount,
                format: _formatCurrency,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(
                width: 56,
                child: Text(
                  _formatPercent(share * 100),
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: share.clamp(0.0, 1.0)),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 6,
                color: color,
                backgroundColor: colors.surfaceContainerHighest,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Historial (vista tabla)
  // ---------------------------------------------------------------------------

  Widget _buildHistoryHeader() {
    return SectionLabel(
      context.l10n.chartHistory,
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    );
  }

  Widget _buildHistoryRow(_Group group) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      radius: 14,
      selected: group.key == _selectedKey,
      onTap: () => _select(group.key, scrollChart: true),
      child: Row(
        children: [
          Icon(
            group.isFair ? Icons.store : Icons.calendar_month,
            size: 20,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.title(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 6),
                _buildShareBar(group),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AmountText(
                _formatCurrency(group.revenue),
                alignment: AlignmentDirectional.centerEnd,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              AmountText(
                context.l10n.chartNet(_formatCurrency(group.net)),
                alignment: AlignmentDirectional.centerEnd,
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Barra fina 100% con el reparto por método (separadores de 2px).
  Widget _buildShareBar(_Group group) {
    final parts = [
      for (final m in PaymentMethod.values)
        if ((group.methods[m] ?? 0) > 0.005) (m, group.methods[m]!),
    ];
    if (parts.isEmpty || group.revenue <= 0) return const SizedBox(height: 6);

    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 6,
        child: Row(
          children: [
            for (var i = 0; i < parts.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                flex: math.max(1, (parts[i].$2 / group.revenue * 1000).round()),
                child: ColoredBox(color: parts[i].$1.colorOf(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isWideScreen = MediaQuery.of(context).size.width >= 700;
    final visible = _visibleGroups;
    final selected = visible.where((g) => g.key == _selectedKey).firstOrNull;
    final history = visible.reversed.toList(); // más reciente primero

    final overview = <Widget>[
      KeyedSubtree(key: _filterKey, child: _buildFilter()),
      const SizedBox(height: 16),
      _shifting(_buildSummary(visible)),
      const SizedBox(height: 16),
      KeyedSubtree(key: _barsKey, child: _shifting(_buildChartCard(visible))),
      if (selected != null) ...[
        const SizedBox(height: 16),
        KeyedSubtree(
          key: _detailKey,
          child: _shifting(_buildDetailCard(selected)),
        ),
      ],
    ];
    final historyItems = <Widget>[
      if (history.isNotEmpty) _buildHistoryHeader(),
      for (final g in history) _shifting(_buildHistoryRow(g)),
    ];

    // Tirar hacia abajo cierra: el botón queda lejos del pulgar (DASH-017)
    final screen = PullToCloseScreen(
      title: Text(context.l10n.chartDetailsTitle),
      actions: [
        HelpButton(
          onPressed: () => CoachGuide.replay(context, 'chart', _guideSteps),
        ),
        ValueListenableBuilder<bool>(
          valueListenable: PrivacyToggle.eyeClosed,
          builder: (context, closed, _) => IconButton(
            icon: BlinkingEyeIcon(
              closed: closed,
              color: closed ? Theme.of(context).colorScheme.secondary : null,
            ),
            onPressed: _togglePrivacyMode,
            tooltip: closed
                ? context.l10n.privacyOffShort
                : context.l10n.privacyOnShort,
          ),
        ),
        const SizedBox(width: 8),
      ],
      body: Builder(
        builder: (context) {
          final physics = PullToCloseScreen.physicsOf(context);
          return _groups.isEmpty
              ? Center(
                  child: Text(
                    context.l10n.chartEmpty,
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : isWideScreen
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ListView(
                        physics: physics,
                        padding: AppSpacing.navSafe(
                          context,
                          const EdgeInsets.all(20),
                        ),
                        children: overview,
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      flex: 2,
                      child: ListView(
                        physics: physics,
                        padding: AppSpacing.navSafe(
                          context,
                          const EdgeInsets.all(20),
                        ),
                        children: historyItems,
                      ),
                    ),
                  ],
                )
              : ListView(
                  physics: physics,
                  padding: AppSpacing.navSafe(
                    context,
                    const EdgeInsets.all(16),
                  ),
                  children: [
                    ...overview,
                    const SizedBox(height: 16),
                    ...historyItems,
                  ],
                );
        },
      ),
    );
    return GestureDetector(
      onHorizontalDragStart: (_) => _swipe = 0,
      onHorizontalDragUpdate: _onSwipeUpdate,
      child: screen,
    );
  }
}

/// Flecha pequeña en el borde del gráfico cuando hay más barras por ese lado;
/// aparece y desaparece con un fundido.
class _ScrollHint extends StatelessWidget {
  const _ScrollHint({required this.visible, required this.icon});

  final bool visible;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: colors.surface.withValues(alpha: 0.9),
          shape: BoxShape.circle,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Icon(icon, size: 18, color: colors.onSurfaceVariant),
      ),
    );
  }
}
