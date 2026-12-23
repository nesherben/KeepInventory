import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

import '../../sales/domain/sale.dart';

/// Nombre automático de una promoción: «3 por 12 €» o «−10 % desde 2 uds».
String promotionAutoName(
  AppLocalizations l,
  String locale, {
  required String type,
  required int threshold,
  required double value,
}) => type == 'percentage'
    ? l.promotionAutoNamePercent(
        threshold,
        AppNumbers.percent(value, locale: locale, maxDecimals: 2),
      )
    : l.promotionAutoNameBundle(
        threshold,
        AppNumbers.amount(value, locale: locale),
      );

/// Nombre de la promoción con la que se vendió una línea (PROMO-012): el que
/// tiene ahora o, si se borró, las condiciones guardadas en la venta.
String soldPromotionLabel(AppLocalizations l, String locale, SaleItem item) {
  final (type, threshold, value) = (
    item.promoType,
    item.promoThreshold,
    item.promoDiscount,
  );
  final sold = type == null || threshold == null || value == null
      ? null
      : promotionAutoName(
          l,
          locale,
          type: type,
          threshold: threshold,
          value: value,
        );
  final now = item.currentPromotion;
  if (now == null) return sold ?? l.offerUnknown;
  // Un nombre automático describe las condiciones de ahora: si cambiaron,
  // lo que vale para esta venta son las suyas
  final auto = promotionAutoName(
    l,
    locale,
    type: now.type,
    threshold: now.threshold,
    value: now.discountValue,
  );
  return now.name == auto ? sold ?? now.name : now.name;
}
