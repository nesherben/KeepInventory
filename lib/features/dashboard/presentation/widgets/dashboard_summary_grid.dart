import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/services/feedback_service.dart';
import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../inventory/domain/inventory_view.dart';
import '../../../sales/domain/sale.dart';
import '../../../sales/presentation/widgets/payment_method_widgets.dart';
import '../../domain/dashboard_today_summary.dart';
import 'dashboard_summary_sheets.dart';
import 'method_mini_bars.dart';
import 'payment_share_row.dart';

/// Resumen del Inicio en móvil: la sección "Hoy" (ventas y tickets) y la de
/// "Almacén y balance", con tarjetas compactas de dos en dos. Al tocar una
/// sale una ficha con qué significa la cifra y, a veces, su detalle.
class DashboardSummaryGrid extends StatelessWidget {
  /// Título de sección: más cerca de sus tarjetas (8) que de lo anterior.
  static const _labelPadding = EdgeInsets.fromLTRB(2, 0, 0, 8);

  const DashboardSummaryGrid({
    super.key,
    required this.today,
    required this.inventoryCost,
    required this.expectedRevenue,
    required this.netProfit,
    required this.onOpenTickets,
    this.totalRevenue = 0,
    this.offersLost = 0,
    required this.onOpenInventory,
    this.hideAmounts = false,
    this.firstTileKey,
    this.now,
  });

  /// Hora de referencia para «hace N min» (por defecto, ahora).
  final DateTime? now;

  final DashboardTodaySummary today;
  final double inventoryCost;
  final double expectedRevenue;

  /// Beneficio acumulado de siempre (no es el de hoy).
  final double netProfit;

  /// Caja acumulada de siempre (para el margen del beneficio).
  final double totalRevenue;

  /// Lo que se dejó de ganar con promociones y combos (PROMO-012): solo se
  /// enseña en la ficha del beneficio, no cambia ninguna cifra.
  final double offersLost;
  final VoidCallback onOpenTickets;
  final VoidCallback onOpenInventory;

  /// Modo privacidad: los importes y el nº de tickets se ocultan.
  final bool hideAmounts;

  /// Clave de todo el resumen (la usa la guía de la pantalla).
  final Key? firstTileKey;

  String _money(BuildContext context, double value) =>
      hideAmounts ? '•••••• €' : context.money(value);

  /// Cifra abreviada de la tarjeta, solo si la entera no cabe (CORE-037). La
  /// ficha que se abre al tocarla lleva siempre la exacta.
  String _moneyShort(BuildContext context, double value) =>
      hideAmounts ? '•••••• €' : context.moneyShort(value);

  String _time(BuildContext context, DateTime date) => MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay.fromDateTime(date), alwaysUse24HourFormat: true);

  /// Diferencia con la última fecha con ventas (se entiende «el día
  /// anterior»): flecha verde si va por encima, roja si va por debajo.
  /// Sin ventas hoy o sin fechas anteriores no se muestra.
  ({IconData icon, Color color, String text, String short})? _vsPrevious(
    BuildContext context,
  ) {
    final prev = today.previousDay;
    if (today.ticketCount == 0 || prev == null) return null;
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final diff = today.total - prev.total;
    final text = _money(context, diff.abs());
    final short = _moneyShort(context, diff.abs());
    if (diff.abs() < 0.005) {
      return (
        icon: Icons.remove,
        color: colors.onSurfaceVariant,
        text: text,
        short: short,
      );
    }
    return diff > 0
        ? (
            icon: Icons.arrow_drop_up,
            color: dark ? Colors.green.shade400 : AppColors.success,
            text: text,
            short: short,
          )
        : (
            icon: Icons.arrow_drop_down,
            color: colors.error,
            text: text,
            short: short,
          );
  }

  /// Porcentaje redondeado de [part] sobre [whole]; con el ojo cerrado
  /// también se oculta (dice cuánto se gana).
  String _percent(double part, double whole) =>
      hideAmounts ? '••' : (part / whole * 100).round().toString();

  /// Detalle de una ficha partida en coste y ganancia: barra (coste gris,
  /// ganancia verde) y tres filas con su leyenda. [lost], si lo hay, alarga la
  /// barra con un tramo amarillo y va debajo del total: nunca se cobró.
  List<Widget> _splitDetails(
    BuildContext context, {
    required (String, double) total,
    required (String, double) cost,
    required (String, double) gain,
    (String, double)? lost,
  }) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final green = dark ? Colors.green.shade400 : AppColors.success;
    Widget dot(Color c) => Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    );
    return [
      const SizedBox(height: 4),
      MethodMiniBars(
        height: 8,
        values: [
          (colors.outline, cost.$2),
          (green, gain.$2),
          if (lost != null) (AppColors.accent, lost.$2),
        ],
      ),
      const SizedBox(height: 10),
      summaryDetailList(context, [
        summaryDetailRow(
          cost.$1,
          _money(context, cost.$2),
          leading: dot(colors.outline),
        ),
        summaryDetailRow(
          gain.$1,
          _money(context, gain.$2),
          leading: dot(green),
          rightColor: green,
        ),
        summaryDetailRow(total.$1, _money(context, total.$2)),
        if (lost != null)
          summaryDetailRow(
            lost.$1,
            _money(context, lost.$2),
            leading: dot(AppColors.accent),
          ),
      ]),
      if (lost != null) ...[
        const SizedBox(height: AppSpacing.sm),
        Text(
          context.l10n.offersLostInfo,
          style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
        ),
      ],
    ];
  }

  /// Importe con signo («+15,00» / «−3,00»), oculto con privacidad.
  String _signed(BuildContext context, double v, {bool short = false}) {
    if (hideAmounts) return '••••••';
    final amount = short
        ? context.amountShort(v.abs())
        : context.amount(v.abs());
    return '${v < 0 ? '−' : '+'}$amount';
  }

  /// Comparación en la ficha: aquí sí cabe la fecha y su total.
  Widget? _sheetComparison(
    BuildContext context,
    ({IconData icon, Color color, String text, String short})? vs,
  ) {
    final prev = today.previousDay;
    if (vs == null || prev == null) return null;
    final day =
        '${prev.date.day.toString().padLeft(2, '0')}/'
        '${prev.date.month.toString().padLeft(2, '0')}';
    String amount(double v) => hideAmounts ? '••••••' : context.amount(v);
    return Row(
      children: [
        if (!hideAmounts) Icon(vs.icon, size: 22, color: vs.color),
        Flexible(
          child: Text(
            context.l10n.dashVsDay(
              amount((today.total - prev.total).abs()),
              day,
              amount(prev.total),
            ),
          ),
        ),
      ],
    );
  }

  /// Cuándo fue el último ticket, junto al nº de tickets: «hace 16 min».
  String? _lastTicketNote(BuildContext context) {
    final last = today.lastTicket;
    if (last == null) return null;
    final l10n = context.l10n;
    if (last.refunded) return l10n.dashLastRefunded;
    final minutes = (now ?? DateTime.now()).difference(last.date).inMinutes;
    if (minutes < 1) return l10n.dashLastJustNow;
    if (minutes < 60) return l10n.dashLastAgo(minutes);
    return l10n.dashLastAtTime(_time(context, last.date));
  }

  // Las tarjetas tienen siempre tres líneas de altura fija, así que las dos
  // de cada fila miden lo mismo sin tener que medirse entre sí
  Widget _row(List<Widget> pair, {Key? key}) => KeyedSubtree(
    key: key,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: pair[0]),
        const SizedBox(width: 8),
        Expanded(child: pair[1]),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final restockCount = today.restock.length;
    final hasOut = today.outCount > 0;
    final neutral = colors.onSurfaceVariant;
    final stockColor = restockCount == 0
        ? neutral
        : (hasOut ? colors.error : AppColors.warning);
    final stockIcon = restockCount == 0
        ? Icons.check_circle_outline
        : Icons.warning_amber_rounded;
    final salesValue = _money(context, today.total);
    String moneyFmt(double v) => _money(context, v);
    String shortFmt(double v) => _moneyShort(context, v);
    String countFmt(double v) => hideAmounts ? '••' : '${v.round()}';
    final ticketsValue = hideAmounts ? '••' : '${today.ticketCount}';

    final vsPrevious = _vsPrevious(context);
    final salesTile = _SummaryTile(
      icon: Icons.point_of_sale,
      color: colors.primary,
      label: l10n.dashSalesToday,
      value: salesValue,
      number: today.total,
      format: moneyFmt,
      shortFormat: shortFmt,
      subtitle: today.ticketCount == 0 ? l10n.dashNoSalesToday : null,
      // Sin fecha anterior: se dice, y las líneas siguen alineadas con
      // las de «Tickets de hoy»
      valueNote:
          vsPrevious?.text ??
          (today.ticketCount > 0 ? l10n.dashFirstSalesDay : null),
      valueNoteShort: vsPrevious?.short,
      // Con el ojo cerrado tampoco se ve si sube o baja
      valueNoteIcon: hideAmounts ? null : vsPrevious?.icon,
      valueNoteIconColor: vsPrevious?.color,
      onTap: () => showSummarySheet(
        context,
        icon: Icons.point_of_sale,
        color: colors.primary,
        title: l10n.dashSalesToday,
        value: salesValue,
        info: l10n.dashSalesTodayInfo,
        valueNote: _sheetComparison(context, vsPrevious),
        details: [
          SectionLabel(
            l10n.dashByMethodToday,
            padding: const EdgeInsets.only(top: 4, bottom: 4),
          ),
          // Métodos de la caja más los que tengan importe hoy (SALES-005)
          // Mismas filas que el desglose de la caja (barrita de su parte)
          for (final method in PaymentMethod.shownIn(today.byMethod))
            PaymentShareRow(
              method: method,
              amount: today.byMethod[method] ?? 0,
              total: PaymentShareRow.totalOf(today.byMethod),
              amountText: _money(context, today.byMethod[method] ?? 0),
            ),
        ],
        actionLabel: l10n.summaryOpenTickets,
        onAction: onOpenTickets,
      ),
    );

    final ticketsTile = _SummaryTile(
      icon: Icons.receipt_long,
      color: colors.primary,
      label: l10n.dashTicketsToday,
      value: ticketsValue,
      number: today.ticketCount.toDouble(),
      format: countFmt,
      valueNote: _lastTicketNote(context),
      subtitle: today.ticketCount == 0 ? l10n.dashNoTicketsShort : null,
      onTap: () => showSummarySheet(
        context,
        icon: Icons.receipt_long,
        color: colors.primary,
        title: l10n.dashTicketsToday,
        value: ticketsValue,
        countFirst: true,
        info: today.ticketCount == 0
            ? l10n.dashNoTicketsToday
            : l10n.dashTicketsTodayInfo,
        valueNote: today.ticketCount == 0
            ? null
            : Text(
                l10n.dashAvgTicket(
                  hideAmounts ? '••••••' : context.amount(today.averageTicket),
                ),
              ),
        details: [
          // Hora, forma de pago (icono en su color) e importe; con
          // devolución, el precio original tachado delante de lo que queda
          // (o de «Devuelto» si se devolvió entero)
          if (today.latestTickets.isNotEmpty)
            summaryDetailList(context, [
              for (final t in today.latestTickets)
                summaryDetailRow(
                  _time(context, t.date),
                  t.refunded
                      ? l10n.dashTicketRefunded
                      : _money(context, t.amount),
                  rightColor: t.refunded ? colors.onSurfaceVariant : null,
                  struck: t.refundedAmount > 0.004
                      ? _money(context, t.amount + t.refundedAmount)
                      : null,
                  leading: Icon(
                    t.method.icon,
                    size: 20,
                    color: t.method.colorOf(context),
                  ),
                ),
            ]),
        ],
        actionLabel: l10n.summaryOpenTickets,
        onAction: onOpenTickets,
      ),
    );

    final costValue = _money(context, inventoryCost);
    final unitsText = l10n.dashUnitsCount(
      today.stockUnits,
      '${today.stockUnits}',
    );
    final costTile = _SummaryTile(
      icon: Icons.inventory_2_outlined,
      color: neutral,
      label: l10n.dashInventoryCost,
      value: costValue,
      number: inventoryCost,
      format: moneyFmt,
      shortFormat: shortFmt,
      valueNote: unitsText,
      valueNoteShort: l10n.dashUnitsCount(
        today.stockUnits,
        context.countShort(today.stockUnits),
      ),
      onTap: () => showSummarySheet(
        context,
        icon: Icons.inventory_2_outlined,
        color: neutral,
        title: l10n.dashInventoryCost,
        value: costValue,
        // «84 unidades en 23 productos»
        valueNote: Text(
          '$unitsText ${l10n.dashInProducts(today.stockProducts)}',
        ),
        info: l10n.summaryCostInfo,
        details: [
          if (today.topStock.isNotEmpty)
            SectionLabel(
              l10n.dashTopCostTitle,
              padding: const EdgeInsets.only(top: 4, bottom: 4),
            ),
          // Lo que más vale a coste: nombre, unidades e importe
          if (today.topStock.isNotEmpty)
            summaryDetailList(context, [
              for (final p in today.topStock)
                summaryDetailRow(
                  p.name,
                  _money(context, p.cost * p.units),
                  leftNote: l10n.unitCount(p.units),
                ),
            ]),
        ],
        actionLabel: l10n.summaryOpenInventory,
        onAction: onOpenInventory,
      ),
    );

    final margin = expectedRevenue - inventoryCost;
    // Sin stock, un «+0,00 € de margen» no dice nada: se avisa de que no hay
    final noStock = today.stockUnits <= 0;
    final worthValue = _money(context, expectedRevenue);
    final worthTile = _SummaryTile(
      icon: Icons.trending_up,
      color: neutral,
      label: l10n.dashSalesValue,
      value: worthValue,
      number: expectedRevenue,
      format: moneyFmt,
      shortFormat: shortFmt,
      // Lo que ganarías si lo vendes todo: valor de venta − coste
      valueNote: noStock
          ? l10n.dashNoStockItems
          : l10n.dashMarginAmount(_signed(context, margin)),
      valueNoteShort: noStock
          ? null
          : l10n.dashMarginAmount(_signed(context, margin, short: true)),
      onTap: () => showSummarySheet(
        context,
        icon: Icons.trending_up,
        color: neutral,
        title: l10n.dashSalesValue,
        value: worthValue,
        valueNote: Text(
          noStock
              ? l10n.dashNoStockItems
              : expectedRevenue > 0.004
              ? l10n.dashMarginBoth(
                  _signed(context, margin),
                  _percent(margin, expectedRevenue),
                )
              : l10n.dashMarginAmount(_signed(context, margin)),
        ),
        info: l10n.summaryValueInfo,
        details: _splitDetails(
          context,
          total: (l10n.dashSalesValue, expectedRevenue),
          cost: (l10n.dashCostLabel, inventoryCost),
          gain: (l10n.dashMarginLabel, margin),
        ),
        actionLabel: l10n.summaryOpenInventory,
        onAction: onOpenInventory,
      ),
    );

    final profitValue = _money(context, netProfit);
    final hasRevenue = totalRevenue > 0.004;
    final profitTile = _SummaryTile(
      icon: Icons.savings_outlined,
      color: AppColors.success,
      label: l10n.dashNetProfit,
      value: profitValue,
      number: netProfit,
      format: moneyFmt,
      shortFormat: shortFmt,
      // Margen sobre lo cobrado (con el ojo cerrado, «Margen •• %»)
      valueNote: hasRevenue
          ? l10n.dashMarginPercent(_percent(netProfit, totalRevenue))
          : l10n.dashboardNoTicketsYet,
      onTap: () => showSummarySheet(
        context,
        icon: Icons.savings_outlined,
        color: AppColors.success,
        title: l10n.dashNetProfit,
        value: profitValue,
        valueNote: hasRevenue
            ? Text(
                l10n.dashMarginOver(
                  _percent(netProfit, totalRevenue),
                  hideAmounts ? '••••••' : context.amount(totalRevenue),
                ),
              )
            : null,
        info: l10n.dashNetProfitInfo,
        details: hasRevenue
            ? _splitDetails(
                context,
                total: (l10n.dashCollectedLabel, totalRevenue),
                cost: (l10n.dashSoldCostLabel, totalRevenue - netProfit),
                gain: (l10n.dashProfitLabel, netProfit),
                lost: offersLost >= 0.005
                    ? (l10n.offersLostLabel, offersLost)
                    : null,
              )
            : const [],
      ),
    );

    // Por reponer: solo lo que haya («1 agotado · 2 bajos»), sin nombres
    final restockParts = [
      if (today.outCount > 0) l10n.dashOutCount(today.outCount),
      if (today.lowCount > 0) l10n.dashLowShort(today.lowCount),
    ].join(' · ');
    final restockTile = _SummaryTile(
      icon: stockIcon,
      color: stockColor,
      label: l10n.dashRestock,
      value: '$restockCount',
      number: restockCount.toDouble(),
      format: (v) => '${v.round()}',
      valueNote: restockCount == 0 ? l10n.dashAllInStock : restockParts,
      onTap: () => showSummarySheet(
        context,
        icon: stockIcon,
        color: stockColor,
        title: l10n.dashRestock,
        value: '$restockCount',
        countFirst: true,
        valueNote: restockCount == 0 ? null : Text(restockParts),
        info: restockCount == 0
            ? l10n.dashboardAllStocked
            : l10n.summaryLowStockInfo,
        details: [
          if (today.restock.isNotEmpty)
            summaryDetailList(context, [
              for (final p in today.restock)
                summaryDetailRow(
                  p.name,
                  StockLevel.of(p.units) == StockLevel.out
                      ? l10n.outOfStock
                      : l10n.unitCount(p.units),
                  rightColor: StockLevel.of(p.units) == StockLevel.out
                      ? colors.error
                      : AppColors.warningFor(Theme.of(context).brightness),
                  leading: Icon(
                    StockLevel.of(p.units) == StockLevel.out
                        ? Icons.remove_shopping_cart_outlined
                        : Icons.warning_amber_rounded,
                    size: 20,
                    color: StockLevel.of(p.units) == StockLevel.out
                        ? colors.error
                        : AppColors.warning,
                  ),
                ),
            ]),
        ],
        actionLabel: l10n.summaryOpenInventory,
        onAction: onOpenInventory,
      ),
    );

    return KeyedSubtree(
      key: firstTileKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(
            l10n.dashTodaySection,
            padding: _labelPadding.copyWith(top: 4),
          ),
          _row([salesTile, ticketsTile]),
          const SizedBox(height: AppSpacing.lg),
          SectionLabel(l10n.dashStockSection, padding: _labelPadding),
          _row([costTile, worthTile]),
          const SizedBox(height: 8),
          _row([profitTile, restockTile]),
        ],
      ),
    );
  }
}

/// Tarjeta compacta: icono a la izquierda; etiqueta, cifra y subtítulo opcional.
class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
    this.subtitle,
    this.valueNote,
    this.valueNoteIcon,
    this.valueNoteIconColor,
    this.valueNoteShort,
    this.number,
    this.format,
    this.shortFormat,
  });

  /// Si se da, la cifra sube contando hasta [number] (como la caja total,
  /// SALES-019) usando [format] para cada paso (respeta la privacidad).
  final double? number;
  final String Function(double)? format;

  /// Como [format] pero abreviado: solo se usa si la cifra entera no cabe.
  final String Function(double)? shortFormat;

  /// Icono antes de la nota de la cifra (flecha de la comparación).
  final IconData? valueNoteIcon;
  final Color? valueNoteIconColor;

  /// Nota pequeña bajo la cifra (p. ej. «Último hace 16 min»).
  final String? valueNote;

  /// [valueNote] con la cifra abreviada, solo si entera no cabe.
  final String? valueNoteShort;

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? subtitle;
  final VoidCallback onTap;

  /// La única línea de detalle de la tarjeta (regla: título, dato y un
  /// detalle): la nota con su flecha o, si no hay nota, el subtítulo; si no
  /// cabe se corta con «…».
  Widget _detail(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = TextStyle(fontSize: 11, color: colors.onSurfaceVariant);
    final text = valueNote ?? subtitle;
    final lineHeight = MediaQuery.textScalerOf(context).scale(17);
    // Sin detalle se reserva igual su línea: todas las tarjetas miden igual
    if (text == null) return SizedBox(height: lineHeight);
    return SizedBox(
      height: lineHeight,
      child: Row(
        children: [
          if (valueNote != null && valueNoteIcon != null)
            // La flecha trae margen propio: se recorta para que quede pegada
            // al importe y alineada con el texto
            SizedBox(
              width: 13,
              height: 16,
              child: OverflowBox(
                maxWidth: 16,
                alignment: AlignmentDirectional.centerEnd,
                child: Icon(valueNoteIcon, size: 16, color: valueNoteIconColor),
              ),
            ),
          Expanded(
            // Suele llevar un importe: se abrevia o reduce, nunca se corta
            child: FitAmount(
              text,
              short: valueNote == null ? null : valueNoteShort,
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  /// Cifra a 17 px (15 si no cabe); si ni así cabe entera, abreviada
  /// (CORE-037) y, en último caso, reducida (DASH-008). Lo decide el importe
  /// final, para que no salte mientras cuenta.
  Widget _value(BuildContext context, double maxWidth) {
    TextStyle style(double size) => TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.15,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    double widthAt(double size, String text) =>
        FitAmount.widthOf(context, text, style(size));

    final size = widthAt(17, value) > maxWidth ? 15.0 : 17.0;
    final canShorten = number != null && shortFormat != null;
    final abbreviated = canShorten && widthAt(size, value) > maxWidth;
    final shown = abbreviated ? shortFormat!(number!) : value;
    final shownFormat = abbreviated ? shortFormat : format;
    final chosen = style(size);
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(20),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: math.max(maxWidth, widthAt(size, shown)),
            child: number != null && shownFormat != null
                ? CountUpText(
                    value: number!,
                    format: shownFormat,
                    style: chosen,
                  )
                : Text(shown, maxLines: 1, softWrap: false, style: chosen),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppCard(
      onTap: () {
        FeedbackService.select();
        onTap();
      },
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          IconBadge(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            // Texto arriba: en una fila de tarjetas de distinta altura, los
            // nombres y las cifras quedan alineados entre sí
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    _value(context, box.maxWidth),
                    // Regla: solo tres líneas (título, dato y un detalle)
                    _detail(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
