import 'package:keepinventory/core/shared_widgets/form_fields.dart';
import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/select_all_on_focus.dart';
import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/kebab_menu_button.dart';

import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';

/// Total del carrito, con el ajuste a un total acordado.
class SalesCartTotalSummary extends StatelessWidget {
  const SalesCartTotalSummary({
    super.key,
    required this.baseTotal,
    required this.total,
    required this.itemCount,
    required this.fontSize,
    required this.hasAdjustment,
    required this.onTotalAdjusted,
    required this.onReset,
    this.savings = 0,
  });

  final double baseTotal;
  final double total;
  final int itemCount;
  final double fontSize;
  final bool hasAdjustment;

  /// Suma de los descuentos manuales de línea (0 = no se muestra).
  final double savings;
  final ValueChanged<double> onTotalAdjusted;
  final VoidCallback onReset;

  Future<void> _adjustTotal(BuildContext context) async {
    if (baseTotal <= 0) return;

    final controller = TextEditingController(text: context.amountInput(total));
    final agreedTotal = await showAppDialog<double>(
      context: context,
      builder: (dialogContext) {
        String? errorText;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void submit() {
              final value = AppNumbers.parseDecimal(controller.text);
              if (value == null || !value.isFinite || value < 0) {
                setDialogState(() {
                  errorText = context.l10n.salesInvalidAgreedTotal;
                });
                return;
              }
              // Un punto mal tecleado ("10.555") se leería como miles
              if (value > baseTotal * 2) {
                setDialogState(() {
                  errorText = context.l10n.salesAgreedTotalTooHigh;
                });
                return;
              }
              Navigator.pop(dialogContext, value);
            }

            return AlertDialog(
              title: Text(context.l10n.salesAdjustTotal),
              content: SelectAllOnFocus(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.salesCartAdjustmentHint),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      keyboardType: AppNumbers.decimalKeyboard,
                      inputFormatters: AppNumbers.decimalInputFormatters,
                      decoration: InputDecoration(
                        labelText: context.l10n.salesAgreedTotal,
                        errorText: errorText,
                      ).withSymbol('€'),
                      onChanged: (_) {
                        if (errorText != null) {
                          setDialogState(() => errorText = null);
                        }
                      },
                      onSubmitted: (_) => submit(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(onPressed: submit, child: Text(context.l10n.save)),
              ],
            );
          },
        );
      },
    );
    // `controller` no se libera aquí: el diálogo lo sigue usando mientras se
    // cierra. Sin nadie que lo escuche, se recoge solo.

    if (context.mounted && agreedTotal != null) {
      onTotalAdjusted(agreedTotal);
    }
  }

  Widget _buildMenu(BuildContext context) => KebabMenuButton(
    enabled: itemCount > 0,
    tooltip: context.l10n.salesAdjustTotal,
    padding: EdgeInsets.zero,
    iconSize: 20,
    actions: [
      KebabAction(
        icon: Icons.price_change_outlined,
        label: context.l10n.salesAdjustTotal,
        onTap: () => _adjustTotal(context),
      ),
      if (hasAdjustment)
        KebabAction(
          icon: Icons.undo,
          label: context.l10n.salesResetTotalAdjustment,
          onTap: onReset,
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (hasAdjustment)
          Text(
            context.money(baseTotal),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
              fontSize: 12,
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Rueda al cambiar el importe (SALES-019)
            // y deja pasar los toques: en el móvil, la cabecera abre el carrito
            // Muy largo se reduce, nunca se corta
            Flexible(
              child: IgnorePointer(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: RollingNumber(
                    text: context.l10n.cartTotal(context.amount(total)),
                    value: total,
                    style: textStyle,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(width: 40, height: 40, child: _buildMenu(context)),
          ],
        ),
        if (savings > 0.004)
          Padding(
            padding: const EdgeInsets.only(right: 44),
            child: Text(
              context.l10n.cartSavings(context.amount(savings)),
              style: TextStyle(
                color: Theme.of(context).colorScheme.tertiary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}
