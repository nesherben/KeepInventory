import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../sales/domain/sale.dart';
import '../../../sales/presentation/widgets/payment_method_widgets.dart';

/// Fila de un desglose por forma de pago (caja del Inicio y ficha de
/// «Ventas de hoy», DASH-002/008): icono, nombre e importe y, debajo, una
/// barrita en su color con su parte del total. A 0 € va atenuada.
class PaymentShareRow extends StatelessWidget {
  const PaymentShareRow({
    super.key,
    required this.method,
    required this.amount,
    required this.total,
    required this.amountText,
  });

  final PaymentMethod method;
  final double amount;

  /// Suma de los importes positivos del desglose ([totalOf]).
  final double total;

  /// Importe ya formateado (o «••••••» con el modo privacidad).
  final String amountText;

  static double totalOf(Map<PaymentMethod, double> byMethod) =>
      byMethod.values.fold<double>(0, (sum, v) => sum + (v > 0 ? v : 0));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = total <= 0 ? 0.0 : (amount > 0 ? amount / total : 0.0);
    final color = method.colorOf(context);
    final animate = !MediaQuery.disableAnimationsOf(context);
    return Opacity(
      opacity: amount.abs() < 0.005 ? 0.5 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(method.icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          method.label(context),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 12),
                      AmountText(
                        amountText,
                        alignment: AlignmentDirectional.centerEnd,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Parte del total (crece al aparecer)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Container(
                      height: 4,
                      color: theme.colorScheme.surfaceContainerHighest,
                      alignment: AlignmentDirectional.centerStart,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: animate ? 0 : share, end: share),
                        duration: animate
                            ? const Duration(milliseconds: 400)
                            : Duration.zero,
                        curve: Curves.easeOutCubic,
                        builder: (context, f, _) => FractionallySizedBox(
                          widthFactor: f.clamp(0.0, 1.0),
                          child: Container(color: color),
                        ),
                      ),
                    ),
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
