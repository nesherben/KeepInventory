import 'package:flutter/material.dart';
import 'package:keepinventory/core/shared_widgets/app_ui.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../inventory/domain/product_category.dart';

/// Buscador, lector y categorías encima del catálogo de la caja.
class SalesCatalogHeader extends StatelessWidget {
  const SalesCatalogHeader({
    super.key,
    required this.isProductTab,
    required this.productSearchController,
    required this.packSearchController,
    required this.productSearchQuery,
    required this.packSearchQuery,
    required this.categories,
    required this.categoryFilter,
    required this.onProductSearchChanged,
    required this.onPackSearchChanged,
    required this.onCategoryChanged,
    this.onScan,
    this.onSubmitted,
    this.scanKey,
  });

  final bool isProductTab;
  final TextEditingController productSearchController;
  final TextEditingController packSearchController;
  final String productSearchQuery;
  final String packSearchQuery;
  final List<ProductCategory> categories;
  final int? categoryFilter;
  final ValueChanged<String> onProductSearchChanged;
  final ValueChanged<String> onPackSearchChanged;
  final ValueChanged<int?> onCategoryChanged;

  /// Abre la cámara para escanear (null = sin botón).
  final VoidCallback? onScan;

  /// Intro en el buscador (lector de códigos que escribe como teclado).
  final ValueChanged<String>? onSubmitted;

  /// Clave del botón de escanear (guía de la caja).
  final GlobalKey? scanKey;

  @override
  Widget build(BuildContext context) {
    final controller = isProductTab
        ? productSearchController
        : packSearchController;
    final query = isProductTab ? productSearchQuery : packSearchQuery;
    final onSearchChanged = isProductTab
        ? onProductSearchChanged
        : onPackSearchChanged;

    final searchField = Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          Expanded(child: _field(context, controller, query, onSearchChanged)),
          if (onScan != null) ...[
            const SizedBox(width: AppSpacing.sm),
            IconButton.filledTonal(
              key: scanKey,
              tooltip: context.l10n.scanButton,
              onPressed: onScan,
              icon: const Icon(Icons.qr_code_scanner),
            ),
          ],
        ],
      ),
    );

    return _withCategories(context, searchField);
  }

  Widget _field(
    BuildContext context,
    TextEditingController controller,
    String query,
    ValueChanged<String> onSearchChanged,
  ) {
    return TextField(
      controller: controller,
      onChanged: onSearchChanged,
      onSubmitted: onSubmitted,
      // Tocar fuera (un producto, el carrito) suelta el foco: así el
      // teclado no vuelve a abrirse al cerrar cada diálogo
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      decoration: InputDecoration(
        hintText: isProductTab
            ? context.l10n.searchProducts
            : context.l10n.searchPacksOrComponents,
        prefixIcon: const Icon(Icons.search, size: 20),
        suffixIcon: query.isEmpty
            ? null
            : IconButton(
                tooltip: context.l10n.clearSearchTooltip,
                icon: const Icon(Icons.close, size: 18),
                onPressed: () {
                  controller.clear();
                  onSearchChanged('');
                },
              ),
        fillColor: Theme.of(context).cardColor,
      ),
    );
  }

  Widget _withCategories(BuildContext context, Widget searchField) {
    if (!isProductTab || categories.isEmpty) return searchField;

    Widget chip(int? id, String label) => Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      // El margen vertical también se puede tocar: el chip va ajustado para
      // que el marco siga su contorno (SALES-020)
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onCategoryChanged(id),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          // Marco que pulsa al elegir la categoría (CORE-023)
          child: SelectionGlow(
            selected: categoryFilter == id,
            borderRadius: AppRadius.sm,
            child: ChoiceChip(
              label: Text(label),
              selected: categoryFilter == id,
              showCheckmark: false,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              side: categoryFilter == id
                  ? const BorderSide(color: Colors.transparent)
                  : null,
              onSelected: (_) => onCategoryChanged(id),
            ),
          ),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        searchField,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 0, 4, 4),
          child: Row(
            children: [
              chip(null, context.l10n.categoryAll),
              for (final category in categories)
                chip(category.id, category.name),
            ],
          ),
        ),
      ],
    );
  }
}
