import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/service_tag.dart';
import '../../../inventory/domain/product.dart';
import '../../../packs/domain/pack.dart';
import '../../../promotions/domain/combo_marks.dart';
import '../../../promotions/domain/promotion.dart';
import '../../domain/sale_cart.dart';
import '../../domain/sale_cart_pricing_calculator.dart';
import 'item_preview_info.dart';
import 'sales_catalog_tabs.dart';
import 'sales_ui_utils.dart';

/// Vista previa de un producto, desde el catálogo o el carrito. Lee el
/// carrito real: total con ofertas, combos y descuentos (SALES-021).
void showCartProductPreview(
  BuildContext context,
  Product product, {
  required SaleCart cart,
  required SaleItemActions<Product> actions,
  required Map<int, Promotion> Function() promotions,
  required Map<int, List<ComboMark>> Function() comboMarks,
}) {
  showItemPreview(
    context,
    icon: product.isService ? serviceIcon : Icons.inventory_2_outlined,
    image: product.imageBytes == null && product.imagePath == null
        ? null
        : buildProductImage(product),
    fullImage: buildProductImage(product, fit: BoxFit.contain),
    onAdd: () => actions.add(product),
    onRemove: () => actions.remove(product),
    onRemoveAll: () => actions.removeAll(product),
    read: () {
      final pricing = cart.pricing;
      return ItemPreviewData(
        title: product.name,
        price: product.price,
        stock: product.stockLimit,
        quantity: cart.products[product] ?? 0,
        total: pricing.totalOf(product),
        promoName: promotions()[product.promotionId]?.name,
        promoMissing: SaleCartPricingCalculator.missingForPromotion(
          product,
          pricing.loose,
          promotions(),
        ),
        combos: comboMarks()[product.id] ?? const [],
      );
    },
  );
}

/// Lo mismo para un pack, con lo que lleva dentro.
void showCartPackPreview(
  BuildContext context,
  Pack pack, {
  required SaleCart cart,
  required SaleItemActions<Pack> actions,
}) {
  showItemPreview(
    context,
    icon: Icons.card_giftcard,
    image: pack.imageBytes == null && pack.imagePath == null
        ? null
        : buildPackImage(pack),
    fullImage: buildPackImage(pack, fit: BoxFit.contain),
    onAdd: () => actions.add(pack),
    onRemove: () => actions.remove(pack),
    onRemoveAll: () => actions.removeAll(pack),
    read: () {
      final quantity = cart.packs[pack] ?? 0;
      return ItemPreviewData(
        title: pack.name,
        price: pack.price,
        stock: pack.units,
        quantity: quantity,
        total: pack.price * quantity,
        contents: [
          for (final item in pack.items)
            (
              name: item.productName ?? context.l10n.unknownDeleted,
              quantity: item.quantity,
            ),
        ],
      );
    },
  );
}
