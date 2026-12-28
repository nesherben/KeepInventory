import 'package:keepinventory/core/shared_widgets/form_fields.dart';

import '../../../../core/shared_widgets/service_tag.dart';
import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/adaptive_form.dart';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../domain/sale.dart';
import '../../domain/sale_refund_calculator.dart';
import 'payment_method_widgets.dart';
import 'sales_ui_utils.dart';
import '../../../../core/services/feedback_service.dart';

typedef PartialRefundHandler = Future<void> Function({
  required Map<SaleItem, int> itemsToRefund,
  required Map<SalePackItem, int> packsToRefund,
  required bool restockAsComponents,
  required double customRefundAmount,
});

/// Formulario de devolución de un ticket, entera o por unidades.
class PartialRefundDialog extends StatefulWidget {
  const PartialRefundDialog({
    super.key,
    required this.sale,
    required this.onConfirm,
  });

  final Sale sale;
  final PartialRefundHandler onConfirm;

  @override
  State<PartialRefundDialog> createState() => _PartialRefundDialogState();
}

class _PartialRefundDialogState extends State<PartialRefundDialog> {
  late final Map<SaleItem, int> _refundItemQuantities;
  late final Map<SalePackItem, int> _refundPackQuantities;
  final _refundAmountController = TextEditingController(text: '0');

  /// Error del importe, en línea bajo el campo (como en los formularios).
  String? _refundAmountError;
  late final FocusNode _refundAmountFocusNode;
  bool _restockAsComponents = false;

  int get _totalItemsToRefund =>
      _refundItemQuantities.values.fold(
        0,
        (total, quantity) => total + quantity,
      ) +
      _refundPackQuantities.values.fold(
        0,
        (total, quantity) => total + quantity,
      );

  /// Se devuelve todo lo que queda del ticket (la venta se elimina).
  bool get _isFullRefund =>
      _totalItemsToRefund > 0 &&
      _refundItemQuantities.entries.every((e) => e.value == e.key.quantity) &&
      _refundPackQuantities.entries.every((e) => e.value == e.key.quantity);

  bool get _hasPacksSelected =>
      _refundPackQuantities.values.any((quantity) => quantity > 0);

  @override
  void initState() {
    super.initState();
    _refundItemQuantities = {for (final item in widget.sale.items) item: 0};
    _refundPackQuantities = {for (final pack in widget.sale.packItems) pack: 0};
    _refundAmountFocusNode = FocusNode()
      ..addListener(_onRefundAmountFocusChanged);
  }

  @override
  void dispose() {
    _refundAmountFocusNode
      ..removeListener(_onRefundAmountFocusChanged)
      ..dispose();
    _refundAmountController.dispose();
    super.dispose();
  }

  void _onRefundAmountFocusChanged() {
    if (!_refundAmountFocusNode.hasFocus) _formatRefundAmount();
  }

  void _formatRefundAmount() {
    final amount = AppNumbers.parseDecimal(_refundAmountController.text);
    if (amount == null || !amount.isFinite) return;
    final formatted = context.amountInput(amount);
    if (_refundAmountController.text == formatted) return;
    _refundAmountController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  void _recalculateDefaultRefund() {
    // Cantidades del ticket original (antes de devolver nada).
    final originalItemQuantities = {
      for (final item in widget.sale.items) item: item.quantity,
    };
    final keptItemQuantities = {
      for (final item in widget.sale.items)
        item: item.quantity - (_refundItemQuantities[item] ?? 0),
    };
    final keptPackQuantities = {
      for (final pack in widget.sale.packItems)
        pack: pack.quantity - (_refundPackQuantities[pack] ?? 0),
    };
    final remainingValue = SaleRefundCalculator.calculateRemainingCartValue(
      originalItemQuantities: originalItemQuantities,
      keptItemQuantities: keptItemQuantities,
      keptPackQuantities: keptPackQuantities,
      combos: widget.sale.combos,
      adjustmentFactor: widget.sale.adjustmentFactor,
    );
    final refundAmount = (widget.sale.totalAmount - remainingValue).clamp(
      0.0,
      double.infinity,
    );

    _refundAmountController.text = context.amountInput(refundAmount);
  }

  Widget _buildProductRow(BuildContext context, SaleItem item) {
    final colors = Theme.of(context).colorScheme;
    return _buildRefundLine(
      context,
      title: item.productName ?? context.l10n.unknown,
      isService: item.isService,
      summary:
          '${context.l10n.purchasedItemSummary(item.quantity.toString(), context.amount(item.quantity * item.historicalPrice * widget.sale.adjustmentFactor))}\n${context.l10n.salesRefundOriginalUnitPrice(context.amount(item.refundUnitPrice))}',
      value: _refundItemQuantities[item] ?? 0,
      maxValue: item.quantity,
      backgroundColor: colors.surfaceContainerHighest.withValues(alpha: 0.3),
      borderColor: colors.outlineVariant.withValues(alpha: 0.5),
      onChanged: (value) {
        setState(() => _refundItemQuantities[item] = value);
        _recalculateDefaultRefund();
      },
    );
  }

  /// Combos de la venta con sus líneas, y líneas sueltas.
  List<Widget> _buildProductRows(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final widgets = <Widget>[];
    final grouped = <SaleItem>{};
    for (final combo in widget.sale.combos) {
      final lines = widget.sale.items
          .where((i) => i.saleComboId == combo.id)
          .toList();
      if (lines.isEmpty) continue;
      grouped.addAll(lines);
      final selected = lines.any((i) => (_refundItemQuantities[i] ?? 0) > 0);
      final whole = lines.every(
        (i) => (_refundItemQuantities[i] ?? 0) == i.quantity,
      );
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(Icons.extension, size: 16, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.comboCartTitle(combo.name),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              TextButton(
                onPressed: whole
                    ? null
                    : () {
                        setState(() {
                          for (final line in lines) {
                            _refundItemQuantities[line] = line.quantity;
                          }
                        });
                        _recalculateDefaultRefund();
                      },
                child: Text(context.l10n.comboRefundWhole),
              ),
            ],
          ),
        ),
      );
      if (selected && !whole) {
        widgets.add(
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: colors.errorContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: colors.onErrorContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.comboRefundBreaks(combo.name),
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      widgets.addAll(lines.map((line) => _buildProductRow(context, line)));
      widgets.add(const SizedBox(height: 8));
    }
    for (final item in widget.sale.items) {
      // Las de descuento manual van aparte, sin selector (no se devuelven)
      if (!grouped.contains(item) && !item.hasManualDiscount) {
        widgets.add(_buildProductRow(context, item));
      }
    }
    return widgets;
  }

  /// Línea con descuento manual: se ve lo comprado y lo abonado, pero no se
  /// puede marcar para devolver.
  /// Marca de una vez todo lo que se puede devolver (lo de descuento manual
  /// no entra: no se devuelve).
  void _selectAll() {
    setState(() {
      for (final item in widget.sale.items) {
        if (!item.hasManualDiscount) {
          _refundItemQuantities[item] = item.quantity;
        }
      }
      for (final pack in widget.sale.packItems) {
        _refundPackQuantities[pack] = pack.quantity;
      }
    });
    _recalculateDefaultRefund();
  }

  Widget _buildBlockedRow(BuildContext context, SaleItem item) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName ?? context.l10n.unknown,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (item.isService) const ServiceTag(),
                const SizedBox(height: 4),
                Text(
                  context.l10n.purchasedItemSummary(
                    item.quantity.toString(),
                    context.amount(
                      item.quantity *
                          item.historicalPrice *
                          widget.sale.adjustmentFactor,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                // En rojo, como en el carrito: precio tocado a mano
                Text(
                  lineDiscountLabel(
                    context,
                    item.manualDiscountType!,
                    item.manualDiscountValue!,
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: colors.error,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.lock_outline, size: 18, color: colors.onSurfaceVariant),
        ],
      ),
    );
  }

  Widget _buildPackRow(BuildContext context, SalePackItem pack) {
    final colors = Theme.of(context).colorScheme;
    return _buildRefundLine(
      context,
      title: context.l10n.packNameLabel(
        pack.packName ?? context.l10n.unknownPackDeleted,
      ),
      summary:
          '${context.l10n.purchasedPackSummary(pack.quantity.toString(), context.amount(pack.quantity * pack.historicalPrice * widget.sale.adjustmentFactor))}\n${context.l10n.salesRefundOriginalUnitPrice(context.amount(pack.historicalPrice))}',
      value: _refundPackQuantities[pack] ?? 0,
      maxValue: pack.quantity,
      backgroundColor: colors.secondaryContainer.withValues(alpha: 0.3),
      borderColor: colors.secondaryContainer,
      onChanged: (value) {
        setState(() => _refundPackQuantities[pack] = value);
        _recalculateDefaultRefund();
      },
    );
  }

  Widget _buildRefundLine(
    BuildContext context, {
    required String title,
    bool isService = false,
    required String summary,
    required int value,
    required int maxValue,
    required Color backgroundColor,
    required Color borderColor,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isService) const ServiceTag(),
                  const SizedBox(height: 4),
                  Text(
                    summary,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            _RefundQuantitySelector(
              value: value,
              maxValue: maxValue,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestockSwitch(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.error.withValues(alpha: 0.3)),
      ),
      child: SwitchListTile(
        dense: true,
        title: Text(
          context.l10n.openPackRestock,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          context.l10n.openPackRestockSubtitle,
          style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
        ),
        value: _restockAsComponents,
        activeThumbColor: colors.error,
        onChanged: (value) {
          FeedbackService.toggle();
          setState(() => _restockAsComponents = value);
        },
      ),
    );
  }

  /// Aviso por cada promoción que deshace la devolución (p. ej. devolver 1
  /// de "3 por 12 €"): explica por qué se devuelve menos o nada.
  List<Widget> _buildPromotionWarnings(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final broken = SaleRefundCalculator.brokenPromotions(
      sale: widget.sale,
      itemsToRefund: _refundItemQuantities,
    );
    return [
      for (final item in broken)
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colors.errorContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: colors.onErrorContainer,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.promotionRefundBreaks(
                    item.promoType == 'bundle_fixed_price'
                        ? context.l10n.promotionAutoNameBundle(
                            item.promoThreshold!,
                            context.amount(item.promoDiscount ?? 0),
                          )
                        : context.l10n.promotionAutoNamePercent(
                            item.promoThreshold!,
                            context.percent(
                              item.promoDiscount ?? 0,
                              maxDecimals: 2,
                            ),
                          ),
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onErrorContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _buildRefundAmountField(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final method = widget.sale.paymentMethod;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.refundTotalLabel,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        // La devolución se hace siempre por el método de pago original
        PaymentMethodBadge(
          method: method,
          text: method == PaymentMethod.unspecified
              ? context.l10n.refundMethodUnknown
              : context.l10n.refundViaMethod(method.label(context)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _refundAmountController,
          focusNode: _refundAmountFocusNode,
          keyboardType: AppNumbers.decimalKeyboard,
          inputFormatters: AppNumbers.decimalInputFormatters,
          onEditingComplete: _formatRefundAmount,
          onChanged: (_) {
            if (_refundAmountError != null) {
              setState(() => _refundAmountError = null);
            }
          },
          onSubmitted: (_) => _refundAmountFocusNode.unfocus(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: colors.error,
          ),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: colors.errorContainer.withValues(alpha: 0.1),
            prefixIcon: Icon(method.icon, color: colors.error),
            isDense: true,
            helperText: context.l10n.refundAutoHelp,
            helperMaxLines: 2,
            errorText: _refundAmountError,
            errorMaxLines: 2,
          ).withSymbol('€'),
        ),
      ],
    );
  }

  /// Ya confirmada: un segundo toque durante el cierre no devuelve dos veces
  /// ni cierra también la pantalla de Tickets.
  bool _confirmed = false;

  Future<void> _confirmRefund() async {
    if (_confirmed) return;
    final refundAmount =
        AppNumbers.parseDecimal(_refundAmountController.text) ?? 0.0;
    if (refundAmount > widget.sale.totalAmount) {
      setState(() => _refundAmountError = context.l10n.refundCannotExceed);
      return;
    }

    _confirmed = true;
    Navigator.pop(context);
    await widget.onConfirm(
      itemsToRefund: _refundItemQuantities,
      packsToRefund: _refundPackQuantities,
      restockAsComponents: _restockAsComponents,
      customRefundAmount: refundAmount,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Mismo formato que el resto de formularios (panel en el móvil,
    // lateral en tablet horizontal, diálogo en vertical)
    return AdaptiveFormScaffold(
      title: context.l10n.refundTitle(widget.sale.id.toString()),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        // En rojo: devuelve dinero y repone stock
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: _totalItemsToRefund == 0 ? null : _confirmRefund,
          icon: const Icon(Icons.undo, size: 18),
          label: Text(context.l10n.confirm),
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.refundInstruction,
                  style: TextStyle(
                    fontSize: 14,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (widget.sale.items.any((i) => !i.hasManualDiscount) ||
                  widget.sale.packItems.isNotEmpty)
                TextButton.icon(
                  onPressed: _selectAll,
                  icon: const Icon(Icons.done_all, size: 18),
                  label: Text(context.l10n.refundAll),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (widget.sale.items.any((i) => !i.hasManualDiscount)) ...[
            SectionLabel(
              context.l10n.looseProducts,
              padding: const EdgeInsets.only(bottom: 8),
            ),
            ..._buildProductRows(context),
            const SizedBox(height: 8),
          ],
          if (widget.sale.items.any((i) => i.hasManualDiscount)) ...[
            SectionLabel(
              context.l10n.refundBlockedManualDiscount,
              padding: const EdgeInsets.only(bottom: 8),
            ),
            for (final item in widget.sale.items)
              if (item.hasManualDiscount) _buildBlockedRow(context, item),
            const SizedBox(height: 8),
          ],
          if (widget.sale.packItems.isNotEmpty) ...[
            SectionLabel(
              context.l10n.packsBundles,
              padding: const EdgeInsets.only(bottom: 8),
            ),
            ...widget.sale.packItems.map(
              (pack) => _buildPackRow(context, pack),
            ),
            if (_hasPacksSelected) ...[
              const SizedBox(height: 8),
              _buildRestockSwitch(context),
            ],
          ],
          ..._buildPromotionWarnings(context),
          const Divider(height: 32),
          _buildRefundAmountField(context),
          if (_isFullRefund) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.refundFullTicketNote,
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RefundQuantitySelector extends StatelessWidget {
  const _RefundQuantitySelector({
    required this.value,
    required this.maxValue,
    required this.onChanged,
  });

  final int value;
  final int maxValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    // Mismo contador "− n +" que el stock del inventario
    return QuantityStepper(
      label: '$value',
      onDecrement: value > 0 ? () => onChanged(value - 1) : null,
      onIncrement: value < maxValue ? () => onChanged(value + 1) : null,
    );
  }
}
