import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/adaptive_form.dart';
import '../../../../core/shared_widgets/app_dialogs.dart';
import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/service_tag.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../inventory/domain/inventory_view.dart';
import '../../../promotions/domain/combo_marks.dart';
import 'cart_fly.dart';

import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';

/// Lo que enseña la vista previa, leído del carrito real en cada cambio.
class ItemPreviewData {
  const ItemPreviewData({
    required this.title,
    required this.price,
    required this.stock,
    required this.quantity,
    required this.total,
    this.promoName,
    this.promoMissing = 0,
    this.combos = const [],
    this.contents = const [],
  });

  final String title;

  /// Precio de una unidad.
  final double price;

  /// Null = servicio, sin límite (SALES-030).
  final int? stock;

  /// Unidades en el carrito y lo que cuestan, con ofertas y descuentos.
  final int quantity;
  final double total;

  final String? promoName;

  /// Unidades que faltan para activar la promoción (0 = aplicada).
  final int promoMissing;
  final List<ComboMark> combos;

  /// Productos de un pack, con las unidades que lleva cada uno.
  final List<({String name, int quantity})> contents;

  bool get outOfStock => (stock ?? 1) <= 0;

  /// Las que quedan por añadir; null = sin límite.
  int? get available {
    final stock = this.stock;
    return stock == null ? null : math.max(0, stock - quantity);
  }
}

/// Vista previa de un artículo de la caja (SALES-021): panel inferior en el
/// móvil, ventana en tablet. [read] se vuelve a leer tras cada acción.
Future<void> showItemPreview(
  BuildContext context, {
  required ItemPreviewData Function() read,
  required VoidCallback onAdd,
  required VoidCallback onRemove,
  required VoidCallback onRemoveAll,
  required IconData icon,

  /// Foto del artículo; nula si no tiene.
  Widget? image,

  /// La misma foto sin recortar, para verla a pantalla completa.
  Widget? fullImage,
}) {
  ItemPreview preview(Widget? close) => ItemPreview(
    read: read,
    onAdd: onAdd,
    onRemove: onRemove,
    onRemoveAll: onRemoveAll,
    icon: icon,
    image: image,
    fullImage: fullImage,
    closeButton: close,
  );

  if (AdaptiveForm.isSheet(context)) {
    return showAppSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Con foto, la pestaña va encima de ella
      showDragHandle: image == null,
      builder: (_) => preview(null),
    );
  }
  return showAppDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: image == null ? 440 : 560),
        child: Padding(
          padding: EdgeInsets.only(top: image == null ? AppSpacing.lg : 0),
          child: preview(
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: dialogContext.l10n.closePreview,
              color: image == null ? null : Colors.white,
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ),
        ),
      ),
    ),
  );
}

class ItemPreview extends StatefulWidget {
  const ItemPreview({
    super.key,
    required this.read,
    required this.onAdd,
    required this.onRemove,
    required this.onRemoveAll,
    required this.icon,
    this.image,
    this.fullImage,
    this.closeButton,
  });

  final ItemPreviewData Function() read;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onRemoveAll;
  final IconData icon;
  final Widget? image;
  final Widget? fullImage;
  final Widget? closeButton;

  @override
  State<ItemPreview> createState() => _ItemPreviewState();
}

class _ItemPreviewState extends State<ItemPreview> {
  /// Ejecuta la acción en la caja (que avisa y vibra) y relee el resultado.
  void _run(VoidCallback action) {
    action();
    if (mounted) setState(() {});
  }

  /// Unidades añadidas aquí: con cada una bota el carrito de la barra.
  int _added = 0;

  void _add() {
    final before = widget.read().quantity;
    _run(widget.onAdd);
    if (mounted && widget.read().quantity > before) setState(() => _added++);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.read();
    final photo = widget.image;
    final size = MediaQuery.sizeOf(context);
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (photo != null) _buildPhoto(context, photo, size),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      photo == null ? 0 : AppSpacing.lg,
                      20,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeading(context, data),
                        ..._buildDetails(context, data),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: _buildCartBar(context, data),
          ),
        ],
      ),
    );
  }

  /// Foto de borde a borde, cuadrada si cabe. Al tocarla se ve entera.
  Widget _buildPhoto(BuildContext context, Widget photo, Size size) {
    final close = widget.closeButton;
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: math.min(constraints.maxWidth, size.height * 0.55),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              button: true,
              image: true,
              label: context.l10n.salesPreviewViewPhoto,
              child: GestureDetector(
                onTap: () => _openPhoto(context, widget.fullImage ?? photo),
                child: photo,
              ),
            ),
            if (close == null)
              // Pestaña visible sobre cualquier foto
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: Colors.black38, width: 0.5),
                  ),
                ),
              )
            else
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: _onPhoto(close),
              ),
            Positioned(
              right: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: IgnorePointer(
                child: _onPhoto(
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(
                      Icons.fullscreen,
                      size: 22,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _onPhoto(Widget child) => Material(
    color: Colors.black45,
    shape: const CircleBorder(),
    clipBehavior: Clip.antiAlias,
    child: IconTheme.merge(
      data: const IconThemeData(color: Colors.white),
      child: child,
    ),
  );

  /// La foto entera, sin recortar, con zoom de dos dedos.
  void _openPhoto(BuildContext context, Widget photo) => showAppDialog<void>(
    context: context,
    builder: (dialogContext) => GestureDetector(
      onTap: () => Navigator.pop(dialogContext),
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(maxScale: 5, child: photo),
            Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: _onPhoto(
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  tooltip: dialogContext.l10n.closePreview,
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildHeading(BuildContext context, ItemPreviewData data) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final out = data.outOfStock;
    final available = data.available;
    final low = available != null && StockLevel.of(available) != StockLevel.ok;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sin foto no se deja un hueco gris: basta el icono
        if (widget.image == null) ...[
          IconBadge(widget.icon, size: 28),
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: AppSpacing.md,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.money(data.price),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (available == null)
                    const ServiceTag(fontSize: 14)
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 16,
                          color: out
                              ? colors.error
                              : low
                              ? AppColors.warning
                              : colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          out
                              ? context.l10n.outOfStock
                              : context.l10n.unitsRemaining(available),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: low ? FontWeight.bold : FontWeight.w500,
                            color: out
                                ? colors.error
                                : low
                                ? colors.onSurface
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        if (widget.image == null) ?widget.closeButton,
      ],
    );
  }

  List<Widget> _buildDetails(BuildContext context, ItemPreviewData data) {
    final colors = Theme.of(context).colorScheme;
    final promo = data.promoName;
    final promoActive = data.promoMissing <= 0;
    return [
      if (promo != null)
        _detail(
          Icons.local_offer_outlined,
          promo,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (promoActive) ...[
                const Icon(
                  Icons.check_circle,
                  size: 16,
                  color: AppColors.success,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                promoActive
                    ? context.l10n.offerApplied
                    : context.l10n.salesPreviewPromoMissing(data.promoMissing),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: promoActive ? colors.onSurface : colors.primary,
                ),
              ),
            ],
          ),
        ),
      for (final combo in data.combos)
        _detail(
          Icons.extension,
          '${context.l10n.comboBadge} ${combo.letter} · ${combo.name}',
          iconColor: colors.tertiary,
        ),
      for (final item in data.contents)
        _detail(Icons.widgets_outlined, '${item.quantity} × ${item.name}'),
    ];
  }

  Widget _detail(
    IconData icon,
    String text, {
    Color? iconColor,
    Widget? trailing,
  }) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: iconColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.sm),
          trailing,
        ],
      ],
    ),
  );

  /// «Añadir al carrito» que, con la primera unidad, se abre en una barra:
  /// − en un extremo, + en el otro y, en medio, cantidad y total.
  Widget _buildCartBar(BuildContext context, ItemPreviewData data) {
    final colors = Theme.of(context).colorScheme;
    final inCart = data.quantity > 0;
    final out = data.outOfStock;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    return AnimatedContainer(
      duration: duration,
      curve: Curves.easeOutCubic,
      height: _barHeight,
      decoration: BoxDecoration(
        color: out && !inCart
            ? colors.surfaceContainerHighest
            : inCart
            ? colors.primary.withValues(alpha: 0.12)
            : colors.primary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedSwitcher(
          duration: duration,
          switchInCurve: const Interval(0.3, 1, curve: Curves.easeOut),
          switchOutCurve: const Interval(0.7, 1, curve: Curves.easeOut),
          child: inCart
              ? _buildQuantity(context, data)
              : _buildAdd(context, data),
        ),
      ),
    );
  }

  Widget _buildAdd(BuildContext context, ItemPreviewData data) {
    final colors = Theme.of(context).colorScheme;
    final out = data.outOfStock;
    final color = out ? colors.onSurfaceVariant : colors.onPrimary;
    final style = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: color,
    );
    return Semantics(
      key: const ValueKey('add'),
      button: true,
      enabled: !out,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: out ? null : _add,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    out
                        ? Icons.remove_shopping_cart_outlined
                        : Icons.add_shopping_cart,
                    color: color,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    out ? context.l10n.outOfStock : context.l10n.addToCart,
                    style: style,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuantity(BuildContext context, ItemPreviewData data) {
    final colors = Theme.of(context).colorScheme;
    final normal = data.price * data.quantity;
    final last = data.quantity == 1;
    return Row(
      key: const ValueKey('quantity'),
      children: [
        // Con una sola unidad, quitarla saca el artículo del carrito
        _step(
          last ? Icons.delete_outline : Icons.remove,
          context.l10n.decreaseOneTooltip,
          () => _run(widget.onRemove),
          color: last ? colors.error : null,
          onLongPress: () => _run(widget.onRemoveAll),
          longPressName: context.l10n.salesPreviewRemoveAll,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CartCountIcon(
                    count: data.quantity,
                    label: context.l10n.cartItemsCount('${data.quantity}'),
                    trigger: _added,
                    showCount: false,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.unitCount(data.quantity),
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.1,
                              fontWeight: FontWeight.w600,
                              color: colors.onSurface,
                            ),
                          ),
                          // Con oferta, combo o descuento: lo que costaría
                          // sin ellos
                          if (normal - data.total > 0.005) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              context.money(normal),
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.1,
                                color: colors.onSurfaceVariant,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                        ],
                      ),
                      RollingNumber(
                        text: context.money(data.total),
                        value: data.total,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        // Sin más stock se ve apagado, pero responde: la caja avisa
        _step(
          Icons.add,
          context.l10n.increaseOneTooltip,
          _add,
          off: (data.available ?? 1) <= 0,
          filled: true,
        ),
      ],
    );
  }

  /// Botón cuadrado de un extremo de la barra.
  Widget _step(
    IconData icon,
    String name,
    VoidCallback action, {
    Color? color,
    bool off = false,
    bool filled = false,
    VoidCallback? onLongPress,
    String? longPressName,
  }) {
    final colors = Theme.of(context).colorScheme;
    final solid = filled && !off;
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Semantics(
        button: true,
        enabled: !off,
        label: name,
        onTap: action,
        onLongPress: onLongPress,
        onLongPressHint: longPressName,
        excludeSemantics: true,
        child: PressScale(
          scale: 0.9,
          child: Material(
            color: solid
                ? colors.primary
                : colors.surface.withValues(
                    alpha: off ? kLimitButtonOpacity : 1,
                  ),
            borderRadius: BorderRadius.circular(AppRadius.md),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: action,
              onLongPress: onLongPress,
              child: SizedBox(
                width: 64,
                height: _barHeight - 12,
                child: Icon(
                  icon,
                  size: 28,
                  color: solid
                      ? colors.onPrimary
                      : off
                      ? colors.onSurfaceVariant.withValues(
                          alpha: kLimitButtonOpacity,
                        )
                      : color ?? colors.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _barHeight = 64;
}
