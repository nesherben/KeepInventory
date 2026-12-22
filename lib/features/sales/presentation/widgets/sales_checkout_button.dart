import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../domain/payment_method.dart';

/// Botón de cobrar con el total visible (confirma el importe de un vistazo) y,
/// en efectivo, la calculadora de vueltas al lado.
class SalesCheckoutButton extends StatelessWidget {
  const SalesCheckoutButton({
    super.key,
    required this.isEmpty,
    required this.total,
    required this.paymentMethod,
    required this.processing,
    required this.onCheckout,
    required this.onCashChange,
    required this.large,
    this.compact = false,
  });

  /// Sin nada en el carrito: apagado y sin importe.
  final bool isEmpty;
  final double total;
  final PaymentMethod paymentMethod;

  /// Se está registrando la venta: no responde a más toques.
  final bool processing;
  final VoidCallback onCheckout;
  final VoidCallback onCashChange;
  final bool large;

  /// Móvil en horizontal, sin icono ni importe (el total ya se ve arriba del
  /// panel) para que quepa junto al método de pago.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton.icon(
      style: FilledButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: large ? 18 : 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      onPressed: isEmpty || processing ? null : onCheckout,
      icon: compact ? null : const Icon(Icons.point_of_sale),
      // El importe se reduce antes que cortarse
      label: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          isEmpty || compact
              ? context.l10n.checkout
              : '${context.l10n.checkout} · ${context.money(total)}',
          maxLines: 1,
          style: TextStyle(
            fontSize: large ? 19 : 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
    // En efectivo, a la izquierda de COBRAR: calculadora de vueltas (no con Bizum/PayPal)
    if (paymentMethod != PaymentMethod.cash || isEmpty) return button;
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: context.l10n.cashCalculatorTitle,
          style: IconButton.styleFrom(
            minimumSize: Size(large ? 60 : 56, large ? 60 : 56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
          onPressed: processing ? null : onCashChange,
          icon: const Icon(Icons.calculate_outlined),
        ),
        const SizedBox(width: 8),
        Expanded(child: button),
      ],
    );
  }
}
