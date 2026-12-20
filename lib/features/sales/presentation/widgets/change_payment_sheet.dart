import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/pull_to_close.dart';
import '../../../../l10n/app_localizations_ext.dart';
import '../../domain/sale.dart';
import 'payment_method_widgets.dart';

/// Hoja para corregir el método de pago de un ticket (SALES-026). Devuelve el
/// método elegido, o null si se cierra o se elige el que ya tenía.
Future<PaymentMethod?> showChangePaymentSheet(
  BuildContext context,
  Sale sale,
) async {
  final current = sale.paymentMethod;
  final methods = [
    for (final m in PaymentMethod.selectable)
      // El del ticket sale aunque ya no esté activado en Ajustes
      if (m == current || PaymentMethod.available.contains(m)) m,
  ];
  final chosen = await showAppSheet<PaymentMethod>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      final l10n = context.l10n;
      final colors = Theme.of(context).colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.ticketPaymentSheetTitle('${sale.id}'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.ticketPaymentSheetHint,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              for (final m in methods)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  leading: Icon(m.icon, color: m.colorOf(context)),
                  title: Text(
                    m.label(context),
                    style: TextStyle(
                      fontWeight: m == current ? FontWeight.w700 : null,
                    ),
                  ),
                  selected: m == current,
                  selectedColor: colors.onSurface,
                  trailing: m == current
                      ? Icon(Icons.check, color: colors.primary)
                      : null,
                  onTap: () => Navigator.pop(context, m),
                ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      );
    },
  );
  return chosen == current ? null : chosen;
}
