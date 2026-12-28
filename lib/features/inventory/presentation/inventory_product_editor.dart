import 'package:keepinventory/core/shared_widgets/form_fields.dart';
import 'package:keepinventory/core/shared_widgets/pick_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepinventory/core/shared_widgets/adaptive_form.dart';
import 'package:keepinventory/core/shared_widgets/app_alerts.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../data/repositories/product_repository_impl.dart';
import '../../packs/data/datasources/pack_local_datasource.dart';
import '../../packs/data/repositories/pack_repository_impl.dart';
import '../../promotions/data/datasources/combo_local_datasource.dart';
import '../../promotions/data/repositories/combo_repository_impl.dart';
import '../domain/product.dart';
import '../../promotions/domain/promotion.dart';
import 'widgets/category_picker.dart';
import 'widgets/inventory_product_widgets.dart';
import 'widgets/promotion_picker.dart';
import 'widgets/product_form_dialog.dart';
import '../../../core/services/feedback_service.dart';

import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';
import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';

/// Altas, cambios y borrados de productos desde el Inventario, con sus
/// diálogos.
class InventoryProductEditor {
  InventoryProductEditor({
    this.beforeDelete,
    required this.repository,
    required this.promotions,
    required this.categories,
    required this.packedUnits,
    required this.reloadProducts,
    required this.discardPendingStock,
  });

  /// Animación de salida de la lista antes de borrar (opcional).
  final Future<void> Function(List<int> ids)? beforeDelete;
  final ProductRepositoryImpl repository;
  final Map<int, Promotion> Function() promotions;
  final Map<int, String> Function() categories;

  /// Unidades de cada producto dentro de packs montados.
  final Map<int, int> Function() packedUnits;
  final VoidCallback reloadProducts;
  final ValueChanged<int> discardPendingStock;

  Future<void> processAndSaveNewImage(
    BuildContext context,
    Product product,
    ImageSource source,
  ) async {
    final compressedBytes = await pickCompressedPhoto(context, source);
    if (compressedBytes == null) return;
    await repository.updateFields(product.id!, imageBytes: compressedBytes);
    reloadProducts();

    if (context.mounted) {
      AppAlerts.showSuccess(context, context.l10n.photoUpdated);
    }
  }

  Future<void> deleteProduct(BuildContext context, int id) async {
    discardPendingStock(id);
    await beforeDelete?.call([id]);
    await repository.deleteProduct(id);
    FeedbackService.delete();
    reloadProducts();

    if (context.mounted) {
      AppAlerts.showWarning(context, context.l10n.productDeleted);
    }
  }

  /// Nombres de los combos y packs que incluyen el producto.
  Future<List<String>> _usedIn(int productId) async {
    final combos = await ComboRepositoryImpl(ComboLocalDatasource())
        .getCombos();
    final packs = await PackRepositoryImpl(PackLocalDatasource()).getPacks();
    return [
      for (final c in combos)
        if (c.productIds.contains(productId)) c.name,
      for (final p in packs)
        if (p.items.any((i) => i.productId == productId)) p.name,
    ];
  }

  Future<void> showDeleteConfirmation(
    BuildContext context,
    Product product,
  ) async {
    final id = product.id!;
    // Avisa si el producto forma parte de packs o combos (se quitaría de ellos)
    final usedIn = await _usedIn(id);
    if (!context.mounted) return;
    showAppDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const DeleteWarningIcon(),
        title: Text(dialogContext.l10n.deleteProductTitle),
        // Nombra el producto: con la lista llena evita borrar el equivocado
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dialogContext.l10n.deleteProductConfirmNamed(product.name)),
            if (usedIn.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                dialogContext.l10n.deleteProductUsedIn(usedIn.join(', ')),
                style: TextStyle(
                  color: Theme.of(dialogContext).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              deleteProduct(context, id);
            },
            child: Text(dialogContext.l10n.delete),
          ),
        ],
      ),
    );
  }

  void showEditSingleFieldDialog(
    BuildContext context, {
    required String title,
    required String initialValue,
    required TextInputType keyboardType,
    required Future<void> Function(String) onSave,
    List<TextInputFormatter>? inputFormatters,
    String? symbol,
    String? Function(String value)? validator,
  }) {
    final controller = TextEditingController(text: initialValue)
      ..selection = TextSelection(
        baseOffset: 0,
        extentOffset: initialValue.length,
      );

    var saving = false;
    // El error se ve bajo el campo, sin cerrar el diálogo (como en el resto
    // de formularios)
    final error = ValueNotifier<String?>(null);
    controller.addListener(() => error.value = null);
    Future<void> save() async {
      if (saving) return;
      final problem = validator?.call(controller.text);
      if (problem != null) {
        error.value = problem;
        return;
      }
      saving = true;
      try {
        await onSave(controller.text);
      } finally {
        saving = false;
      }
    }

    InputDecoration decoration(String? errorText) => InputDecoration(
      labelText: context.l10n.newValue,
      errorText: errorText,
      errorMaxLines: 2,
    );

    showAppDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.editFieldTitle(title)),
        content: ValueListenableBuilder<String?>(
          valueListenable: error,
          builder: (_, errorText, _) => TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            decoration: symbol == null
                ? decoration(errorText)
                : decoration(errorText).withSymbol(symbol),
            autofocus: true,
            onSubmitted: (_) => save(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(onPressed: save, child: Text(dialogContext.l10n.save)),
        ],
      ),
    );
  }

  /// Panel de promoción (mismo estilo que el de categoría): tocar aplica.
  Future<void> showPromotionSelectDialog(
    BuildContext context,
    Product product,
  ) async {
    final current = product.promotionId;
    final pick = await pickPromotion(
      context,
      promotions: promotions().values.toList(),
      // Una promoción borrada no cuenta como actual
      currentId: promotions().containsKey(current) ? current : null,
    );
    if (pick == null || pick.promotion?.id == current) return;

    await repository.updateFields(
      product.id!,
      promotionId: pick.promotion?.id,
      clearPromotion: pick.promotion == null,
    );
    if (!context.mounted) return;
    reloadProducts();
    AppAlerts.showSuccess(context, context.l10n.promotionUpdated);
  }

  void editSingleImage(BuildContext context, Product product) {
    showAppSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(sheetContext.l10n.takeNewPhoto),
              onTap: () async {
                Navigator.pop(sheetContext);
                await processAndSaveNewImage(
                  context,
                  product,
                  ImageSource.camera,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(sheetContext.l10n.chooseGalleryPhoto),
              onTap: () async {
                Navigator.pop(sheetContext);
                await processAndSaveNewImage(
                  context,
                  product,
                  ImageSource.gallery,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void showProductFormDialog(
    BuildContext context, {
    Product? productToEdit,
    GlobalKey? origin,
  }) {
    AdaptiveForm.show(
      context,
      origin: origin,
      builder: (dialogContext) => ProductFormDialog(
        productToEdit: productToEdit,
        promotionsMap: promotions(),
        categoryNames: categories(),
        packedUnits: packedUnits()[productToEdit?.id] ?? 0,
        onSave: (productModel, isEditing) async {
          if (isEditing) {
            discardPendingStock(productModel.id!);
            await repository.updateProduct(productModel);
          } else {
            await repository.insertProduct(productModel);
          }
          if (!dialogContext.mounted) return;
          reloadProducts();
          AppAlerts.showSuccess(dialogContext, switch ((
            isEditing,
            productModel.isService,
          )) {
            (true, false) => dialogContext.l10n.productUpdated,
            (true, true) => dialogContext.l10n.serviceUpdated,
            (false, false) => dialogContext.l10n.productCreated,
            (false, true) => dialogContext.l10n.serviceCreated,
          });
        },
      ),
    );
  }

  void showProductFieldDialog(
    BuildContext context,
    Product product,
    InventoryProductField field,
  ) {
    late final String title;
    late final String initialValue;
    late final TextInputType keyboardType;
    List<TextInputFormatter>? formatters;
    String? suffix;

    switch (field) {
      case InventoryProductField.name:
        title = context.l10n.fieldName;
        initialValue = product.name;
        keyboardType = TextInputType.text;
      case InventoryProductField.units:
        title = context.l10n.fieldUnits;
        initialValue = product.units.toString();
        keyboardType = TextInputType.number;
        formatters = AppNumbers.integerInputFormatters;
      case InventoryProductField.price:
        title = context.l10n.fieldSalePrice;
        initialValue = context.amountInput(product.price);
        keyboardType = AppNumbers.decimalKeyboard;
        formatters = AppNumbers.decimalInputFormatters;
        suffix = '€';
      case InventoryProductField.cost:
        title = context.l10n.fieldAcquisitionCost;
        initialValue = context.amountInput(product.cost);
        keyboardType = AppNumbers.decimalKeyboard;
        formatters = AppNumbers.decimalInputFormatters;
        suffix = '€';
    }

    showEditSingleFieldDialog(
      context,
      title: title,
      initialValue: initialValue,
      keyboardType: keyboardType,
      inputFormatters: formatters,
      symbol: suffix,
      validator: (value) => _validateField(context, field, value),
      onSave: (value) => saveProductField(context, product, field, value),
    );
  }

  /// Error en línea del campo editado (null si el valor vale).
  String? _validateField(
    BuildContext context,
    InventoryProductField field,
    String value,
  ) {
    switch (field) {
      case InventoryProductField.name:
        return value.trim().isEmpty ? context.l10n.required : null;
      case InventoryProductField.units:
        final units = AppNumbers.parseInt(value);
        return units == null || units < 0
            ? context.l10n.invalidWholeNumber
            : null;
      case InventoryProductField.price:
      case InventoryProductField.cost:
        final amount = AppNumbers.parseDecimal(value);
        return amount == null || amount < 0 ? context.l10n.invalidNumber : null;
    }
  }

  Future<void> saveProductField(
    BuildContext context,
    Product product,
    InventoryProductField field,
    String value,
  ) async {
    late final String successMessage;
    final id = product.id!;

    switch (field) {
      case InventoryProductField.name:
        if (value.trim().isEmpty) return;
        await repository.updateFields(id, name: value.trim());
        if (!context.mounted) return;
        successMessage = context.l10n.nameUpdated;
      case InventoryProductField.units:
        final units = AppNumbers.parseInt(value);
        if (units == null || units < 0) return;
        discardPendingStock(id);
        await repository.updateFields(id, units: units);
        if (!context.mounted) return;
        successMessage = context.l10n.stockUpdated;
      case InventoryProductField.price:
        final price = AppNumbers.parseDecimal(value);
        if (price == null || price < 0) return;
        await repository.updateFields(id, price: price);
        if (!context.mounted) return;
        successMessage = context.l10n.salePriceUpdated;
      case InventoryProductField.cost:
        final cost = AppNumbers.parseDecimal(value);
        if (cost == null || cost < 0) return;
        await repository.updateFields(id, cost: cost);
        if (!context.mounted) return;
        successMessage = context.l10n.costUpdated;
    }

    Navigator.pop(context);
    reloadProducts();
    AppAlerts.showSuccess(context, successMessage);
  }

  Future<void> editCategory(BuildContext context, Product product) async {
    final pick = await pickCategory(context, currentId: product.categoryId);
    if (pick == null || !context.mounted) {
      if (context.mounted) reloadProducts();
      return;
    }

    await repository.updateFields(
      product.id!,
      categoryId: pick.category?.id,
      clearCategory: pick.category == null,
    );
    if (context.mounted) reloadProducts();
  }
}
