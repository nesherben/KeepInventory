import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';

import '../../../../core/shared_widgets/service_tag.dart';
import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/theme/app_colors.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../promotions/presentation/promotion_label.dart';
import '../../domain/offer_savings.dart';
import '../../domain/sale.dart';
import '../sale_history_group.dart';
import 'payment_method_widgets.dart';
import 'sales_ui_utils.dart';

import 'package:keepinventory/core/services/feedback_service.dart';

class SaleHistoryGroupCard extends StatefulWidget {
  const SaleHistoryGroupCard({
    super.key,
    required this.group,
    required this.onAssignFair,
    required this.onRefund,
    required this.onToggleHidden,
    required this.onChangePayment,
    required this.onChangeFair,
    required this.onExport,
    this.expanded = true,
    this.onExpandedChanged,
    this.selectedSaleId,
    this.onSelectSale,
  });

  /// Modo tablet: los tickets son filas seleccionables (el detalle va aparte).
  final int? selectedSaleId;
  final ValueChanged<Sale>? onSelectSale;

  final SaleHistoryGroup group;
  final void Function(String datePrefix, String currentFairName) onAssignFair;
  final ValueChanged<Sale> onRefund;

  /// Oculta o vuelve a mostrar un ticket (SALES-023).
  final ValueChanged<Sale> onToggleHidden;

  /// Corrige el método de pago de un ticket (SALES-026).
  final ValueChanged<Sale> onChangePayment;

  /// Pone el ticket en otra feria o lo saca de la suya (SALES-028).
  final ValueChanged<Sale> onChangeFair;

  /// Exporta los tickets de este grupo (EXP-001).
  final ValueChanged<SaleHistoryGroup> onExport;

  /// Si se ven sus tickets o solo la cabecera (SALES-010). Lo decide la
  /// pantalla, que recuerda lo que el usuario abre y cierra.
  final bool expanded;
  final ValueChanged<bool>? onExpandedChanged;

  @override
  State<SaleHistoryGroupCard> createState() => _SaleHistoryGroupCardState();
}

class _SaleHistoryGroupCardState extends State<SaleHistoryGroupCard> {
  late bool _shown = widget.expanded;

  /// Cambia cuando la pantalla abre o cierra el grupo (p. ej. al buscar):
  /// `ExpansionTile` solo mira `initiallyExpanded` al crearse.
  int _generation = 0;

  @override
  void didUpdateWidget(SaleHistoryGroupCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.expanded != _shown) {
      _shown = widget.expanded;
      _generation++;
    }
  }

  void _onExpansionChanged(bool expanded) {
    FeedbackService.select();
    _shown = expanded;
    widget.onExpandedChanged?.call(expanded);
  }

  @override
  Widget build(BuildContext context) {
    final SaleHistoryGroupCard(
      :group,
      :onAssignFair,
      :onRefund,
      :onToggleHidden,
      :onChangePayment,
      :onChangeFair,
      :onExport,
      :selectedSaleId,
      :onSelectSale,
    ) = widget;
    final theme = Theme.of(context);
    final baseColor = group.isFair
        ? theme.colorScheme.secondary
        : theme.colorScheme.primary;
    final headerColor = baseColor.withValues(alpha: 0.12);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: ValueKey((group.key, _generation)),
        onExpansionChanged: _onExpansionChanged,
        initiallyExpanded: _shown,
        backgroundColor: theme.colorScheme.surface,
        collapsedBackgroundColor: headerColor,
        shape: const Border(),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // La fecha o feria tiene su propia línea: un importe largo no la
            // corta
            Row(
              children: [
                Icon(
                  group.isFair
                      ? Icons.storefront_outlined
                      : Icons.calendar_today_outlined,
                  size: 20,
                  color: baseColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    group.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    // Los ocultos no se ven pero cuentan en el total: se avisa
                    group.hiddenCount > 0
                        ? '${context.l10n.ticketCount(group.sales.length)} · '
                              '${context.l10n.historyGroupIncludesHidden(group.hiddenCount)}'
                        : context.l10n.ticketCount(group.sales.length),
                    style: TextStyle(
                      fontSize: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    context.money(group.total),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Recuento por método para cuadrar la caja de la feria/día
            PaymentMethodTotals(totals: PaymentMethod.totalsOf(group.allSales)),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: Icon(
                  group.isFair ? Icons.edit : Icons.add_circle,
                  size: 16,
                  color: baseColor,
                ),
                label: Text(
                  group.isFair
                      ? context.l10n.changeFair
                      : context.l10n.groupIntoFair,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                visualDensity: VisualDensity.compact,
                backgroundColor: theme.colorScheme.surface,
                side: BorderSide(color: baseColor.withValues(alpha: 0.5)),
                onPressed: () => onAssignFair(group.datePrefix, group.fairName),
              ),
              // Exportar solo esta feria o este día (EXP-001)
              ActionChip(
                avatar: Icon(
                  Icons.folder_copy_outlined,
                  size: 16,
                  color: baseColor,
                ),
                label: Text(
                  context.l10n.historyExportGroup,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                visualDensity: VisualDensity.compact,
                backgroundColor: theme.colorScheme.surface,
                side: BorderSide(color: baseColor.withValues(alpha: 0.5)),
                onPressed: () => onExport(group),
              ),
            ],
          ),
        ),
        children: [
          Container(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.2,
            ),
            padding: const EdgeInsets.all(12),
            child: Column(
              children: group.sales
                  .map(
                    (sale) => onSelectSale != null
                        ? SaleTicketRow(
                            key: ValueKey(sale.id),
                            sale: sale,
                            selected: sale.id == selectedSaleId,
                            onTap: () => onSelectSale(sale),
                          )
                        : _SaleTicketCard(
                            key: ValueKey(sale.id),
                            sale: sale,
                            headerColor: headerColor,
                            headerTextColor: baseColor,
                            onRefund: () => onRefund(sale),
                            onToggleHidden: () => onToggleHidden(sale),
                            onChangePayment: () => onChangePayment(sale),
                            onChangeFair: () => onChangeFair(sale),
                          ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleTicketCard extends StatelessWidget {
  const _SaleTicketCard({
    super.key,
    required this.sale,
    required this.headerColor,
    required this.headerTextColor,
    required this.onRefund,
    required this.onToggleHidden,
    required this.onChangePayment,
    required this.onChangeFair,
  });

  final Sale sale;
  final Color headerColor;
  final Color headerTextColor;
  final VoidCallback onRefund;
  final VoidCallback onToggleHidden;
  final VoidCallback onChangePayment;
  final VoidCallback onChangeFair;

  /// Devoluciones parciales ya hechas: importe, cuándo y qué se devolvió.
  List<Widget> _buildRefunds(BuildContext context) {
    if (sale.refunds.isEmpty) return const [];
    final colors = Theme.of(context).colorScheme;
    String when(DateTime d) {
      final sameDay =
          d.year == sale.date.year &&
          d.month == sale.date.month &&
          d.day == sale.date.day;
      final day =
          '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
      return sameDay ? _formatDateTime(d) : '$day ${_formatDateTime(d)}';
    }

    return [
      const Divider(height: 16),
      for (final refund in sale.refunds)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.undo, size: 16, color: colors.error),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.ticketRefundLine(
                        context.amount(refund.amount),
                        when(refund.date),
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: colors.error,
                      ),
                    ),
                    Text(
                      refund.summary,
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
        ),
    ];
  }

  String _formatDateTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildSaleItem(BuildContext context, SaleItem item) {
    final colors = Theme.of(context).colorScheme;
    final originalTotal = item.originalPrice * item.quantity;
    final discountedTotal =
        item.historicalPrice * item.quantity * sale.adjustmentFactor;
    final hasDiscount = originalTotal > discountedTotal + 0.005;
    final fromPromotion =
        item.saleComboId == null && OfferSavings.ofLine(item).offer >= 0.005;
    TextStyle discountStyle(Color color) =>
        TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${item.quantity}x',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName ?? context.l10n.unknown,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (item.isService) const ServiceTag(),
                if (hasDiscount && item.hasManualDiscount)
                  Text(
                    lineDiscountLabel(
                      context,
                      item.manualDiscountType!,
                      item.manualDiscountValue!,
                    ),
                    // Descuento manual en rojo (precio tocado a mano, no se
                    // puede devolver); el de promoción, como siempre
                    style: discountStyle(colors.error),
                  ),
                if (hasDiscount && (fromPromotion || !item.hasManualDiscount))
                  Text(
                    // Combo o total acordado: no hay promoción que nombrar
                    fromPromotion
                        ? soldPromotionLabel(
                            context.l10n,
                            Localizations.localeOf(context).toString(),
                            item,
                          )
                        : context.l10n.discountApplied,
                    style: discountStyle(
                      AppColors.successFor(Theme.of(context).brightness),
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (hasDiscount)
                Text(
                  context.money(originalTotal),
                  style: TextStyle(
                    // El rojo se reserva a borrar: el precio tachado va neutro
                    color: colors.onSurfaceVariant,
                    decoration: TextDecoration.lineThrough,
                    fontSize: 12,
                  ),
                ),
              Text(
                context.money(discountedTotal),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Líneas del ticket: primero cada combo (cabecera + sus productos) y
  /// después los productos sueltos.
  List<Widget> _buildItems(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final widgets = <Widget>[];
    final grouped = <SaleItem>{};
    for (final combo in sale.combos) {
      final lines = sale.items.where((i) => i.saleComboId == combo.id).toList();
      if (lines.isEmpty) continue;
      grouped.addAll(lines);
      final total = lines.fold<double>(
        0,
        (t, i) => t + i.historicalPrice * i.quantity * sale.adjustmentFactor,
      );
      final full = lines.fold<double>(
        0,
        (t, i) => t + i.refundUnitPrice * i.quantity,
      );
      final title = context.l10n.comboCartTitle(combo.name);
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Icon(Icons.extension, size: 16, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  combo.quantity > 1
                      ? '$title ${context.l10n.comboCount(combo.quantity)}'
                      : title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                context.money(total),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      );
      if (full - total > 0.005) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Text(
              context.l10n.comboSaving(context.amount(full - total)),
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
          ),
        );
      }
      for (final line in lines) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: _buildSaleItem(context, line),
          ),
        );
      }
    }
    for (final item in sale.items) {
      if (!grouped.contains(item)) widgets.add(_buildSaleItem(context, item));
    }
    return widgets;
  }

  Widget _buildPackItem(BuildContext context, SalePackItem packItem) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${packItem.quantity}x',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  packItem.packName ?? context.l10n.unknownPackDeleted,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 2),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'PACK',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            context.money(
              packItem.quantity *
                  packItem.historicalPrice *
                  sale.adjustmentFactor,
            ),
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  /// Ticket devuelto por completo: ya no quedan líneas, solo sus devoluciones.
  bool get isFullyRefunded =>
      sale.items.isEmpty && sale.packItems.isEmpty && sale.refunds.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.dividerColor),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          // Al abrir un ticket del final de la lista, el botón Devolver
          // quedaba fuera de pantalla: se hace scroll hasta que se vea
          onExpansionChanged: (expanded) {
            FeedbackService.select();
            if (!expanded) return;
            Future.delayed(const Duration(milliseconds: 250), () {
              if (!context.mounted) return;
              Scrollable.ensureVisible(
                context,
                duration: const Duration(milliseconds: 200),
                alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
              );
            });
          },
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          shape: const Border(),
          collapsedShape: const Border(),
          leading: _dimIfHidden(
            IconBadge(Icons.receipt_long, color: headerTextColor),
          ),
          title: _dimIfHidden(
            Text(
              context.l10n.ticketTitle(sale.id.toString()),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
          subtitle: _dimIfHidden(
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      // Con letra grande, fecha y hora pasan a dos líneas
                      Flexible(
                        child: Text(
                          ticketWhen(sale),
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  PaymentMethodBadge(method: sale.paymentMethod),
                  if (isFullyRefunded)
                    Text(
                      context.l10n.ticketFullyRefunded,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (sale.hidden) const HiddenTicketTag(),
                ],
              ),
            ),
          ),
          trailing: _dimIfHidden(
            Text(
              context.money(sale.totalAmount),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
          children: [
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(16),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: buildDetailBody(context),
            ),
          ],
        ),
      ),
    );
  }

  /// Líneas, devoluciones, packs y botón Devolver del ticket.
  Widget buildDetailBody(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 16),
        ..._buildItems(context),
        ..._buildRefunds(context),
        if (sale.packItems.isNotEmpty && sale.items.isNotEmpty)
          const SizedBox(height: 8),
        ...sale.packItems.map((packItem) => _buildPackItem(context, packItem)),
        const SizedBox(height: 8),
        _buildPayment(context),
        _buildFair(context),
        const SizedBox(height: 8),
        // Ocultar/Mostrar a la izquierda; Devolver (si queda algo) a la derecha
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              TextButton.icon(
                icon: Icon(
                  sale.hidden
                      ? Icons.unarchive_outlined
                      : Icons.archive_outlined,
                  size: 18,
                ),
                label: Text(
                  sale.hidden
                      ? context.l10n.historyShowTicket
                      : context.l10n.historyHideTicket,
                ),
                onPressed: onToggleHidden,
              ),
              if (!isFullyRefunded)
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.errorContainer,
                    foregroundColor: theme.colorScheme.onErrorContainer,
                  ),
                  icon: const Icon(Icons.undo, size: 18),
                  label: Text(context.l10n.refund),
                  onPressed: onRefund,
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Con qué se pagó. Es una línea más del ticket, con el método alineado con
  /// los importes; tocarla lo cambia, por si se eligió mal (SALES-026).
  Widget _buildPayment(BuildContext context) {
    return _editableRow(
      context,
      label: context.l10n.ticketPaidWith,
      value: PaymentMethodBadge(
        method: sale.paymentMethod,
        selectable: !isFullyRefunded,
      ),
      hint: context.l10n.ticketPaymentChange,
      onTap: isFullyRefunded ? null : onChangePayment,
    );
  }

  /// En qué feria está; tocarla cambia solo este ticket (SALES-028). También
  /// si está reembolsado: sigue contando en su grupo.
  Widget _buildFair(BuildContext context) => _editableRow(
    context,
    label: context.l10n.ticketFair,
    value: _FairBadge(sale.fairName),
    hint: context.l10n.ticketFairChange,
    onTap: onChangeFair,
  );

  /// Línea del ticket con su dato a la derecha, alineado con los importes; se
  /// cambia tocándola entera.
  Widget _editableRow(
    BuildContext context, {
    required String label,
    required Widget value,
    required String hint,
    VoidCallback? onTap,
  }) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: value),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      // Aparte: si no, TalkBack la lee junto con los artículos
      container: true,
      onTapHint: hint,
      child: PressScale(
        scale: 0.98,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: row,
        ),
      ),
    );
  }

  /// Un ticket oculto se ve atenuado (solo la cabecera: los botones no).
  Widget _dimIfHidden(Widget child) =>
      sale.hidden ? Opacity(opacity: 0.55, child: child) : child;
}

/// La feria del ticket, con el mismo aspecto que el método de pago.
class _FairBadge extends StatelessWidget {
  const _FairBadge(this.fairName);

  final String? fairName;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final name = fairName ?? '';
    final color = name.isEmpty ? colors.onSurfaceVariant : colors.secondary;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.storefront_outlined, size: 18, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name.isEmpty ? context.l10n.ticketNoFair : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
          ),
          Icon(Icons.arrow_drop_down, size: 20, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }
}

/// Etiqueta «Oculto» de un ticket oculto en el historial.
class HiddenTicketTag extends StatelessWidget {
  const HiddenTicketTag({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: colors.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.archive_outlined,
            size: 12,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            context.l10n.historyHiddenLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Detalle de un ticket (líneas, devoluciones y botón Devolver) para el panel
/// de la derecha en tablet.
class SaleTicketDetail extends StatelessWidget {
  const SaleTicketDetail({
    super.key,
    required this.sale,
    required this.onRefund,
    required this.onToggleHidden,
    required this.onChangePayment,
    required this.onChangeFair,
  });

  final Sale sale;
  final VoidCallback onRefund;
  final VoidCallback onToggleHidden;
  final VoidCallback onChangePayment;
  final VoidCallback onChangeFair;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SaleTicketCard(
      sale: sale,
      headerColor: Colors.transparent,
      headerTextColor: theme.colorScheme.primary,
      onRefund: onRefund,
      onToggleHidden: onToggleHidden,
      onChangePayment: onChangePayment,
      onChangeFair: onChangeFair,
    ).buildDetailBody(context);
  }
}

/// Fila compacta de un ticket para la lista de tablet: se selecciona y su
/// detalle se ve en el panel de la derecha.
class SaleTicketRow extends StatelessWidget {
  const SaleTicketRow({
    super.key,
    required this.sale,
    required this.selected,
    required this.onTap,
  });

  final Sale sale;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final refunded =
        sale.items.isEmpty && sale.packItems.isEmpty && sale.refunds.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? colors.primary.withValues(alpha: 0.08)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(
            color: selected ? colors.primary : theme.dividerColor,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Opacity(
            opacity: sale.hidden ? 0.55 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  IconBadge(Icons.receipt_long, color: colors.primary),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.ticketTitle(sale.id.toString()),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              ticketWhen(sale),
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                            PaymentMethodBadge(method: sale.paymentMethod),
                            if (refunded)
                              Text(
                                context.l10n.ticketFullyRefunded,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            if (sale.hidden) const HiddenTicketTag(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text(
                    context.money(sale.totalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
