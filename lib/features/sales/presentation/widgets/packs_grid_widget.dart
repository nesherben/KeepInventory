import 'package:flutter/material.dart';

import 'catalog_tile.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/app_alerts.dart'; // 💡 Importamos las alertas
import '../../../packs/domain/pack.dart';

import 'sales_ui_utils.dart';

/// Cuadrícula de packs de la caja.
class PacksGridWidget extends StatelessWidget {
  final List<Pack> packs;
  final Map<Pack, int> cartPacks;
  final double bottomPadding;
  final int crossAxisCount;
  final Function(Pack) onAddToCart;
  final Function(Pack) onRemoveFromCart;
  final Function(Pack) onRemoveAllFromCart;

  /// Mantener pulsada una tarjeta: vista previa (SALES-021).
  final ValueChanged<Pack> onShowPreview;

  const PacksGridWidget({
    super.key,
    required this.packs,
    required this.cartPacks,
    required this.bottomPadding,
    required this.crossAxisCount,
    required this.onAddToCart,
    required this.onRemoveFromCart,
    required this.onRemoveAllFromCart,
    required this.onShowPreview,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.fromLTRB(12, 12, 12, bottomPadding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 0.72,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: packs.length,
      itemBuilder: (context, index) {
        final pack = packs[index];
        final qtyInCart = cartPacks[pack] ?? 0;
        return CatalogTile(
          image: buildPackImage(pack),
          name: pack.name,
          price: pack.price,
          stock: pack.units,
          quantityInCart: qtyInCart,
          onTap: pack.units > 0
              ? () => onAddToCart(pack)
              : () => AppAlerts.showError(context, context.l10n.packOutOfStock),
          onLongPress: () => onShowPreview(pack),
          onRemove: () => onRemoveFromCart(pack),
          onRemoveAll: () => onRemoveAllFromCart(pack),
        );
      },
    );
  }
}
