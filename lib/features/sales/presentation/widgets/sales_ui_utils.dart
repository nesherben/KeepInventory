import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../inventory/domain/product.dart';
import '../../../packs/domain/pack.dart';
import '../../domain/manual_line_discount.dart';

/// "Descuento −10 %" / "Descuento −2,00 €" de una línea con descuento manual
/// ([value] es el porcentaje o el importe, según [type]).
String lineDiscountLabel(
  BuildContext context,
  ManualDiscountType type,
  double value,
) => context.l10n.lineDiscountTag(
  type == ManualDiscountType.percent
      ? '−${context.percent(value, maxDecimals: 2)}'
      : '−${context.money(value)}',
);

// ---------------------------------------------------------------------------
// Imágenes
// ---------------------------------------------------------------------------

Widget buildProductImage(Product product, {BoxFit fit = BoxFit.cover}) {
  return _buildImage(
    product.imageBytes,
    product.imagePath,
    Icons.inventory,
    fit,
  );
}

Widget buildPackImage(Pack pack, {BoxFit fit = BoxFit.cover}) {
  return _buildImage(pack.imageBytes, pack.imagePath, Icons.card_giftcard, fit);
}

Widget _placeholder(IconData icon) {
  // Colores del tema (claro u oscuro, y teñidos con el color elegido)
  return Builder(
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return Container(
        color: colors.surfaceContainerHighest,
        child: Icon(icon, color: colors.onSurfaceVariant, size: 40),
      );
    },
  );
}

Widget _buildImage(
  Uint8List? bytes,
  String? path,
  IconData fallbackIcon,
  BoxFit fit,
) {
  Widget broken(BuildContext context, Object error, StackTrace? stackTrace) =>
      _placeholder(Icons.image_not_supported_outlined);

  if (bytes != null) {
    return Image.memory(bytes, fit: fit, errorBuilder: broken);
  }
  if (path != null) {
    return Image.file(File(path), fit: fit, errorBuilder: broken);
  }
  return _placeholder(fallbackIcon);
}
