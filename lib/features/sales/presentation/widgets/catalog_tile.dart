import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/auto_scroll_text.dart';
import '../../../../core/shared_widgets/service_tag.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../inventory/domain/inventory_view.dart';

/// Ficha del catálogo del TPV (productos y packs).
///
/// Toque = añadir al carrito; pulsación larga = vista previa. Cuando está en
/// el carrito muestra borde primario, contador y botón de quitar (pulsación
/// larga en él = quitar todas las unidades).
class CatalogTile extends StatelessWidget {
  const CatalogTile({
    super.key,
    required this.image,
    required this.name,
    required this.price,
    required this.stock,
    required this.quantityInCart,
    required this.onTap,
    required this.onLongPress,
    required this.onRemove,
    required this.onRemoveAll,
    this.comboLabel,
    this.highlight = false,
  });

  final Widget image;
  final String name;
  final double price;

  /// Unidades disponibles; null = servicio, sin stock (SALES-030).
  final int? stock;
  final int quantityInCart;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRemove;
  final VoidCallback onRemoveAll;

  /// Si forma parte de un combo, etiqueta de la insignia ("Combo").
  final String? comboLabel;

  /// Resaltado: completa un combo que ya está a medias en el carrito.
  final bool highlight;

  bool get _inCart => quantityInCart > 0;
  bool get _outOfStock => (stock ?? 1) <= 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final tile = Material(
      color: _inCart
          ? Color.alphaBlend(
              colors.primary.withValues(alpha: 0.08),
              theme.cardColor,
            )
          : theme.cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: _inCart
              ? colors.primary
              : highlight
              ? colors.tertiary
              : theme.dividerColor,
          width: _inCart || highlight ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _buildImage(context)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 6, 2, 0),
                    child: AutoScrollText(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 34,
                    child: Row(
                      children: [
                        const SizedBox(width: 4),
                        Expanded(
                          // El precio se abrevia y reduce antes que cortarse
                          child: FitAmount(
                            context.money(price),
                            short: context.moneyShort(price),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        // Hueco del botón de quitar, que va encima
                        if (_inCart) const SizedBox(width: 34),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_inCart)
              Positioned(
                right: 0,
                bottom: 0,
                child: _buildRemoveButton(context, colors),
              ),
          ],
        ),
      ),
    );

    // Se hunde un poco al pulsar (CORE-023)
    if (!_outOfStock) return PressScale(child: tile);

    // Agotado: en gris y atenuado (sigue permitiendo la vista previa)
    return Opacity(
      opacity: 0.55,
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0, //
          0.2126, 0.7152, 0.0722, 0, 0, //
          0.2126, 0.7152, 0.0722, 0, 0, //
          0, 0, 0, 1, 0,
        ]),
        child: tile,
      ),
    );
  }

  Widget _buildImage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final stock = this.stock;
    final lowStock = stock != null && StockLevel.of(stock) == StockLevel.low;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: colors.surfaceContainerHighest, child: image),
          // Stock disponible, o el icono de servicio
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: lowStock
                    ? AppColors.warning
                    : colors.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (stock == null)
                    Icon(
                      serviceIcon,
                      size: 14,
                      color: colors.primary,
                      semanticLabel: context.l10n.itemTypeService,
                    )
                  else ...[
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 11,
                      color: lowStock
                          ? Colors.black87
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '$stock',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: lowStock ? Colors.black87 : colors.onSurface,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Forma parte de un combo: icono y su letra; «Combo» solo para TalkBack
          if (comboLabel != null)
            Positioned(
              bottom: 6,
              left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.extension, size: 11, color: colors.tertiary),
                    const SizedBox(width: 3),
                    Text(
                      comboLabel!,
                      semanticsLabel: '${context.l10n.comboBadge} $comboLabel',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Unidades en el carrito
          if (_inCart)
            Positioned(
              top: 6,
              left: 6,
              child: _PopIn(
                trigger: quantityInCart,
                child: Container(
                  constraints: const BoxConstraints(minWidth: 26),
                  height: 26,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: colors.surface, width: 2),
                  ),
                  child: Text(
                    '$quantityInCart',
                    style: TextStyle(
                      color: colors.onPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Círculo pequeño con zona de toque de 48 dp: un toque a su lado no puede
  /// añadir una unidad cuando se quería quitar.
  Widget _buildRemoveButton(BuildContext context, ColorScheme colors) {
    return Semantics(
      button: true,
      label: context.l10n.decreaseOneTooltip,
      child: InkResponse(
        radius: 24,
        onTap: onRemove,
        onLongPress: onRemoveAll,
        child: SizedBox.square(
          dimension: 48,
          child: Align(
            alignment: const Alignment(0.55, 0.55),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: colors.errorContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.remove,
                size: 18,
                color: colors.onErrorContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// El contador de la ficha brota al añadir la primera unidad y bota con cada
/// una de las siguientes (SALES-019).
class _PopIn extends StatefulWidget {
  const _PopIn({required this.trigger, required this.child});

  final int trigger;
  final Widget child;

  @override
  State<_PopIn> createState() => _PopInState();
}

class _PopInState extends State<_PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  @override
  void didUpdateWidget(_PopIn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger > oldWidget.trigger) _play();
  }

  void _play() {
    if (mounted && !MediaQuery.disableAnimationsOf(context)) {
      _pop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.5), weight: 35),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.5,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 65,
      ),
    ]).animate(_pop),
    child: widget.child,
  );
}
