import 'dart:io';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/kebab_menu_button.dart';
import '../../../../core/shared_widgets/service_tag.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../promotions/domain/combo_marks.dart';
import '../../../promotions/domain/promotion.dart';
import '../../domain/inventory_view.dart';
import '../../domain/product.dart';

/// Campos editables uno a uno desde la lista/tabla.
enum InventoryProductField { name, units, price, cost }

/// Acciones comunes a la tarjeta (móvil) y la tabla (tablet).
class InventoryProductActions {
  const InventoryProductActions({
    required this.onEditProduct,
    required this.onDeleteProduct,
    required this.onEditImage,
    required this.onEditField,
    required this.onStockChange,
    required this.onEditPromotion,
    this.onEditCategory,
  });

  final ValueChanged<Product> onEditProduct;
  final ValueChanged<Product> onDeleteProduct;
  final ValueChanged<Product> onEditImage;
  final void Function(Product product, InventoryProductField field) onEditField;
  final void Function(Product product, int amountChange) onStockChange;
  final ValueChanged<Product> onEditPromotion;

  /// Cambiar la categoría tocando su etiqueta.
  final ValueChanged<Product>? onEditCategory;
}

/// Etiqueta de categoría; tocarla abre el selector de categoría.
class InventoryCategoryChip extends StatelessWidget {
  const InventoryCategoryChip({
    super.key,
    required this.name,
    this.onTap,
    this.plain = false,
    this.dense = false,
  });

  /// Menos alto, para la tarjeta de móvil.
  final bool dense;

  /// Sin recuadro ni margen: bajo el nombre en la tabla y en la tarjeta.
  final bool plain;

  final String? name;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final has = name != null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: plain ? 0 : 8,
          vertical: dense ? 3 : 5,
        ),
        decoration: plain
            ? null
            : BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              has ? Icons.category_outlined : Icons.add,
              size: 14,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: plain ? double.infinity : 120,
                ),
                child: Text(
                  name ?? context.l10n.productCategory,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: has && !plain
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: has && !plain
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Menú ⋮: editar todo y eliminar. Promoción y categoría están a la vista en
/// la tarjeta y en la tabla.
class InventoryActionMenu extends StatelessWidget {
  const InventoryActionMenu({
    super.key,
    required this.product,
    required this.actions,
  });

  final Product product;
  final InventoryProductActions actions;

  @override
  Widget build(BuildContext context) {
    return KebabMenuButton(
      padding: EdgeInsets.zero,
      actions: [
        KebabAction(
          icon: Icons.edit_outlined,
          label: context.l10n.editAll,
          onTap: () => actions.onEditProduct(product),
        ),
        KebabAction(
          icon: Icons.delete_outline,
          label: context.l10n.delete,
          destructive: true,
          onTap: () => actions.onDeleteProduct(product),
        ),
      ],
    );
  }
}

/// Foto del producto (o icono "añadir foto"); tocarla permite cambiarla.
class InventoryProductPhoto extends StatelessWidget {
  const InventoryProductPhoto({
    super.key,
    required this.product,
    required this.onTap,
    this.size = 44,
  });

  final Product product;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget placeholder(IconData icon) =>
        Icon(icon, color: colors.onSurfaceVariant, size: size * 0.45);

    Widget image;
    if (product.imageBytes != null && product.imageBytes!.isNotEmpty) {
      image = Image.memory(
        product.imageBytes!,
        // Sin parpadeo al recargar la lista tras cada + / −
        key: ValueKey(product.id),
        gaplessPlayback: true,
        fit: BoxFit.cover,
      );
    } else if (product.imagePath != null && product.imagePath!.isNotEmpty) {
      image = Image.file(
        File(product.imagePath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            placeholder(Icons.image_not_supported_outlined),
      );
    } else {
      image = placeholder(Icons.add_a_photo_outlined);
    }

    final hasPhoto =
        (product.imageBytes?.isNotEmpty ?? false) ||
        (product.imagePath?.isNotEmpty ?? false);
    return Semantics(
      button: true,
      label: hasPhoto
          ? context.l10n.photoChangeOf(product.name)
          : context.l10n.photoAddOf(product.name),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          width: size,
          height: size,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: image,
        ),
      ),
    );
  }
}

/// Control "− unidades +" con aviso de stock bajo/agotado; tocar el número
/// permite escribir la cantidad exacta.
class InventoryStockStepper extends StatelessWidget {
  const InventoryStockStepper({
    super.key,
    required this.product,
    required this.actions,
    this.packedUnits = 0,
    this.large = false,
  });

  final bool large;
  final Product product;
  final InventoryProductActions actions;

  /// Unidades guardadas dentro de packs montados (no están en el stock).
  final int packedUnits;

  @override
  Widget build(BuildContext context) {
    if (product.isService) {
      // Sin stock que contar: su indicativo (INV-016)
      const tag = ServiceTag(fontSize: 13);
      return large ? const Center(widthFactor: 1, child: tag) : tag;
    }
    final level = product.stockLevel;
    final stepper = QuantityStepper(
      large: large,
      label: '${product.units}',
      isEmpty: level == StockLevel.out,
      isLow: level == StockLevel.low,
      onDecrement: product.units > 0
          ? () => actions.onStockChange(product, -1)
          : null,
      onIncrement: () => actions.onStockChange(product, 1),
      onTapLabel: () =>
          actions.onEditField(product, InventoryProductField.units),
    );
    if (packedUnits <= 0 && !large) return stepper;
    // Marca compacta: icono de pack + unidades dentro de packs
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    final packs = Tooltip(
      message: context.l10n.inventoryInPacks(packedUnits),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.card_giftcard_outlined, size: 14, color: color),
          SizedBox(width: large ? 4 : 2),
          Text(
            '$packedUnits',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
    if (!large) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          stepper,
          const SizedBox(width: AppSpacing.xs),
          packs,
        ],
      );
    }
    // Centrado en el alto disponible; los packs van debajo sin moverlo
    return Column(
      children: [
        const Spacer(),
        FittedBox(fit: BoxFit.scaleDown, child: stepper),
        Expanded(
          child: packedUnits <= 0
              ? const SizedBox()
              : Padding(
                  padding: EdgeInsets.zero,
                  child: Align(
                    alignment: Alignment.topCenter,
                    widthFactor: 1,
                    child: FittedBox(fit: BoxFit.scaleDown, child: packs),
                  ),
                ),
        ),
      ],
    );
  }
}

/// Margen en % (rojo si se vende a pérdidas, "—" si el precio es 0).
class InventoryMarginText extends StatelessWidget {
  const InventoryMarginText(this.product, {super.key, this.style});

  final Product product;
  final TextStyle? style;

  static String format(Product product) {
    final pct = product.marginPercent;
    return pct == null ? '—' : '${pct.toStringAsFixed(0)} %';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final negative = product.marginAmount < 0;
    return Text(
      format(product),
      style: (style ?? const TextStyle()).copyWith(
        color: negative ? colors.error : null,
      ),
    );
  }
}

/// Etiqueta de promoción; tocarla abre el selector de promoción.
class InventoryPromotionChip extends StatelessWidget {
  const InventoryPromotionChip({
    super.key,
    required this.promotion,
    required this.onTap,
    this.compactEmpty = false,
    this.plain = false,
  });

  /// Sin recuadro (tarjeta): solo icono y nombre.
  final bool plain;

  /// Sin promoción, sin recuadro: icono atenuado y «Sin promoción» (tabla).
  final bool compactEmpty;

  final Promotion? promotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final has = promotion != null;
    if (!has && compactEmpty) {
      final muted = colors.onSurfaceVariant.withValues(alpha: 0.7);
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_offer_outlined, size: 16, color: muted),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  context.l10n.noPromotion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: plain ? 0 : 8,
          vertical: plain ? 3 : 5,
        ),
        decoration: plain
            ? null
            : BoxDecoration(
                color: has ? AppColors.warning.withValues(alpha: 0.14) : null,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: has
                      ? AppColors.warning.withValues(alpha: 0.5)
                      : Theme.of(context).dividerColor,
                ),
              ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              has ? Icons.local_offer : Icons.local_offer_outlined,
              size: 14,
              color: has ? AppColors.warning : colors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: plain ? double.infinity : 130,
                ),
                child: Text(
                  has ? promotion!.name : context.l10n.noPromotion,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: has ? FontWeight.w600 : FontWeight.normal,
                    color: has ? colors.onSurface : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Informativa: combos de los que forma parte el producto, con su letra (se
/// gestionan en Promociones → Combos).
class InventoryComboTag extends StatelessWidget {
  const InventoryComboTag({
    super.key,
    required this.combos,
    this.compact = false,
  });

  final List<ComboMark> combos;

  /// Solo la pieza y las letras (tarjeta). Los nombres salen siempre al
  /// mantenerlo pulsado.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Tooltip(
      message: ComboMark.describe(combos),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.extension, size: compact ? 16 : 14, color: colors.primary),
          const SizedBox(width: 3),
          Text(
            ComboMark.letters(combos),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          if (!compact && combos.length == 1) ...[
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                combos.single.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tarjeta de producto para pantallas estrechas (móvil).
///
/// Tres columnas: foto y combos; nombre, precio, coste y margen, promoción y
/// categoría; menú, stock y unidades en packs. Todas miden lo mismo.
/// Tocar la tarjeta = editar todo; foto = cambiar foto;
/// − / + = stock; número = escribir stock; ⋮ = resto de acciones.
class InventoryProductCard extends StatelessWidget {
  const InventoryProductCard({
    super.key,
    required this.product,
    required this.promotion,
    required this.actions,
    this.combos = const [],
    this.categoryName,
    this.packedUnits = 0,
    this.selectionMode = false,
    this.selected = false,
    this.onSelectChanged,
    this.onLongPress,
  });

  /// Modo selección (edición múltiple): la tarjeta lleva casilla y tocarla
  /// marca o desmarca, sin abrir las ediciones de cada campo.
  final bool selectionMode;
  final bool selected;
  final VoidCallback? onSelectChanged;

  /// Pulsación larga: empieza la selección con este producto.
  final VoidCallback? onLongPress;

  /// Unidades dentro de packs montados.
  final int packedUnits;
  final Product product;
  final Promotion? promotion;
  final InventoryProductActions actions;

  /// Combos a los que pertenece (solo informativo).
  final List<ComboMark> combos;
  final String? categoryName;

  /// Ancho desde el que se lee bien: con sitio para dos, van en columnas.
  static const double minWidth = 300;

  /// [minWidth] según la letra del sistema. Android agranda menos los tamaños
  /// altos, así que la escala se mide con uno de texto normal.
  static double minWidthOf(BuildContext context) =>
      minWidth * _textScaleOf(context);

  static double _textScaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(12) / 12;

  /// Alto del contenido con letra normal: el mismo en todas las tarjetas.
  static const double _height = 112;

  /// Datos del centro: precio, coste y margen, promoción y categoría (siempre
  /// a la vista, «+ Promoción» si no tiene).
  Widget _buildInfo(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Los importes se abrevian y encogen antes que cortarse (CORE-037)
    Widget amount(String text, String short, TextStyle style) =>
        FitAmount(text, short: short, style: style);
    Widget tag(Widget child) => Expanded(
      child: Align(alignment: AlignmentDirectional.centerStart, child: child),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        amount(
          context.money(product.price),
          context.moneyShort(product.price),
          const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            height: 1.2,
          ),
        ),
        amount(
          context.l10n.inventoryCostMargin(
            context.money(product.cost),
            InventoryMarginText.format(product),
          ),
          context.l10n.inventoryCostMargin(
            context.moneyShort(product.cost),
            InventoryMarginText.format(product),
          ),
          TextStyle(
            fontSize: 12,
            height: 1.3,
            color: product.marginAmount < 0
                ? colors.error
                : colors.onSurfaceVariant,
          ),
        ),
        tag(
          InventoryPromotionChip(
            plain: true,
            promotion: promotion,
            onTap: () => actions.onEditPromotion(product),
          ),
        ),
        tag(
          InventoryCategoryChip(
            name: categoryName,
            plain: true,
            dense: true,
            onTap: actions.onEditCategory == null
                ? null
                : () => actions.onEditCategory!(product),
          ),
        ),
      ],
    );
  }

  /// Tres columnas de alto fijo: foto y combos; datos; menú, stock y packs.
  /// El nombre, en una línea, llega hasta el menú.
  Widget _buildContent(BuildContext context, double width) {
    final photoSize = width < 330 ? 72.0 : 84.0;
    final textScale = _textScaleOf(context);
    return SizedBox(
      height: _height * (textScale < 1 ? 1 : textScale),
      child: Row(
        children: [
          SizedBox(
            width: photoSize,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InventoryProductPhoto(
                  product: product,
                  size: photoSize,
                  onTap: () => actions.onEditImage(product),
                ),
                if (combos.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: InventoryComboTag(combos: combos, compact: true),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          height: 1.3,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      height: 28,
                      child: InventoryActionMenu(
                        product: product,
                        actions: actions,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildInfo(context)),
                        const SizedBox(width: AppSpacing.sm),
                        ConstrainedBox(
                          // Cantidades enormes: encogen, no tapan los datos
                          constraints: BoxConstraints(maxWidth: width * 0.4),
                          child: InventoryStockStepper(
                            product: product,
                            actions: actions,
                            packedUnits: packedUnits,
                            large: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = LayoutBuilder(
      builder: (context, constraints) =>
          _buildContent(context, constraints.maxWidth),
    );

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.fromLTRB(10, 10, 4, 10),
      selected: selected,
      onTap: selectionMode
          ? onSelectChanged
          : () => actions.onEditProduct(product),
      onLongPress: selectionMode ? null : onLongPress,
      child: selectionMode
          ? Row(
              children: [
                Checkbox(
                  value: selected,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (_) => onSelectChanged?.call(),
                ),
                // En selección, solo la tarjeta entera responde al toque
                Expanded(child: IgnorePointer(child: content)),
              ],
            )
          : content,
    );
  }
}
