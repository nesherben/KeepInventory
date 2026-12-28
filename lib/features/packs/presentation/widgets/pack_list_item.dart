import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/kebab_menu_button.dart';
import '../../../inventory/domain/inventory_view.dart';
import '../../../sales/presentation/widgets/sales_ui_utils.dart';
import '../../domain/pack.dart';
import '../../../inventory/domain/product.dart';

import 'package:keepinventory/core/services/feedback_service.dart';

/// Pack en la lista de gestión: imagen, nombre, precio y cuántos hay hechos
/// (ajuste rápido + / −). «Ver productos» despliega lo que lleva dentro.
class PackListItem extends StatefulWidget {
  final Pack pack;
  final Function(Pack) onEdit;
  final Function(Pack) onDelete;
  final Function(Pack, int) onQuickAdjust;

  /// Productos por id: precio por separado (ahorro) y stock de componentes.
  final Map<int, Product> products;

  const PackListItem({
    super.key,
    required this.pack,
    required this.onEdit,
    required this.onDelete,
    required this.onQuickAdjust,
    this.products = const {},
  });

  @override
  State<PackListItem> createState() => _PackListItemState();
}

class _PackListItemState extends State<PackListItem> {
  bool _open = false;

  /// Lo que costarían sus componentes sueltos.
  double get _separatePrice => widget.pack.items.fold(
    0.0,
    (t, i) => t + (widget.products[i.productId]?.price ?? 0) * i.quantity,
  );

  /// Cuántos packs más se pueden montar con el stock de los componentes; null =
  /// sin límite, solo lleva servicios (PACK-011).
  int? get _canAssemble {
    if (widget.pack.items.isEmpty) return 0;
    var max = -1;
    for (final item in widget.pack.items) {
      final product = widget.products[item.productId];
      if (product?.isService ?? false) continue;
      final units = product?.units ?? 0;
      final possible = item.quantity <= 0 ? 0 : units ~/ item.quantity;
      if (max < 0 || possible < max) max = possible;
    }
    return max < 0 ? null : max;
  }

  void _toggle() {
    FeedbackService.select();
    setState(() => _open = !_open);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pack = widget.pack;

    // Arriba se abre y se cierra; tocar los productos edita el pack
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: _toggle,
            // Lo anuncia «Ver productos»
            excludeFromSemantics: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 4, 8),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: buildPackImage(pack),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                pack.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            KebabMenuButton(
                              actions: [
                                KebabAction(
                                  icon: Icons.edit_outlined,
                                  label: context.l10n.edit,
                                  onTap: () => widget.onEdit(pack),
                                ),
                                KebabAction(
                                  icon: Icons.delete_outline,
                                  label: context.l10n.delete,
                                  destructive: true,
                                  onTap: () => widget.onDelete(pack),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FitAmount(
                                      context.money(pack.price),
                                      short: context.moneyShort(pack.price),
                                      style: TextStyle(
                                        color: colors.onSurface,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    _contentsToggle(context),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              QuantityStepper(
                                large: true,
                                label: '${pack.units}',
                                isEmpty: pack.units <= 0,
                                isLow:
                                    StockLevel.of(pack.units) == StockLevel.low,
                                onDecrement: pack.units > 0
                                    ? () => widget.onQuickAdjust(pack, -1)
                                    : null,
                                onIncrement: (_canAssemble ?? 1) > 0
                                    ? () => widget.onQuickAdjust(pack, 1)
                                    : null,
                                // La pantalla dice qué producto falta
                                onIncrementBlocked: () =>
                                    widget.onQuickAdjust(pack, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _open
                ? Semantics(
                    button: true,
                    onTapHint: context.l10n.edit,
                    child: InkWell(
                      onTap: () => widget.onEdit(pack),
                      child: _contents(context),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );
  }

  /// «Ver productos ⌄» / «Ocultar ⌃»: deja claro que la tarjeta se despliega.
  Widget _contentsToggle(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      expanded: _open,
      label: _open
          ? context.l10n.packHideContents(widget.pack.name)
          : context.l10n.packShowContents(widget.pack.name),
      onTap: _toggle,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _open
                    ? context.l10n.packHideProducts
                    : context.l10n.packShowProducts,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Icon(
                _open ? Icons.expand_less : Icons.expand_more,
                size: 18,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Productos de un pack, lo que queda de cada uno y para cuántos más da.
  Widget _contents(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 12, color: colors.onSurfaceVariant);
    final saving = _separatePrice - widget.pack.price;
    final canAssemble = _canAssemble;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(child: SectionLabel(context.l10n.packComponentsPerUnit)),
              if (saving > 0.005)
                Text(
                  context.l10n.comboSaving(context.amount(saving)),
                  style: muted,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final item in widget.pack.items) _component(context, item),
          const SizedBox(height: AppSpacing.xs),
          Text(
            canAssemble == null
                ? context.l10n.packAssembleUnlimited
                : canAssemble > 0
                ? context.l10n.packCanAssemble(canAssemble)
                : context.l10n.packCannotAssemble,
            style: (canAssemble ?? 1) > 0
                ? muted
                : muted.copyWith(color: colors.error),
          ),
        ],
      ),
    );
  }

  Widget _component(BuildContext context, PackItem item) {
    final colors = Theme.of(context).colorScheme;
    final product = widget.products[item.productId];
    final stock = product?.units ?? 0;
    final isService = product?.isService ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: FittedBox(
              child: SizedBox.square(
                dimension: 64,
                child: product != null
                    ? buildProductImage(product)
                    : Icon(
                        Icons.inventory,
                        size: 40,
                        color: colors.onSurfaceVariant,
                      ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${item.quantity} ×',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              item.productName ?? context.l10n.unknownDeleted,
              style: const TextStyle(fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // En rojo si no da para otro pack
          Text(
            isService
                ? context.l10n.itemTypeService
                : context.l10n.packComponentStock(stock),
            style: TextStyle(
              fontSize: 12,
              color: !isService && stock < item.quantity
                  ? colors.error
                  : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
