import 'package:keepinventory/core/shared_widgets/form_fields.dart';

import '../../../../core/shared_widgets/adaptive_form.dart';

import 'package:keepinventory/core/shared_widgets/form_error_scroll.dart';

import 'package:keepinventory/core/shared_widgets/pick_photo.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/discard_changes_guard.dart';
import '../../../../core/shared_widgets/select_all_on_focus.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../inventory/presentation/widgets/product_picker_sheet.dart';

import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

// 💡 Importamos las alertas y tu paleta de colores

import '../../../inventory/domain/product.dart';
import '../../domain/pack.dart';

import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';


/// Formulario de alta y edición de un pack.
class PackFormDialog extends StatefulWidget {
  final Pack? existingPack;
  final List<Product> availableProducts;
  final Future<void> Function(Pack) onSave;

  const PackFormDialog({
    super.key,
    this.existingPack,
    required this.availableProducts,
    required this.onSave,
  });

  @override
  State<PackFormDialog> createState() => _PackFormDialogState();
}

class _PackFormDialogState extends State<PackFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late String packName;
  late double packPrice;
  late int packUnits;

  Uint8List? selectedImageBytes;
  String? oldImagePath;

  /// Código de barras (INV-015). En GitHub no se ve y se conserva tal cual.
  String? barcode;

  late Map<Product, int> selectedItems;

  @override
  void initState() {
    super.initState();
    packName = widget.existingPack?.name ?? '';
    packPrice = widget.existingPack?.price ?? 0.0;
    packUnits = widget.existingPack?.units ?? 1;

    selectedImageBytes = widget.existingPack?.imageBytes;
    barcode = widget.existingPack?.barcode;
    oldImagePath =
        (widget.existingPack?.imagePath != null &&
            File(widget.existingPack!.imagePath!).existsSync())
        ? widget.existingPack!.imagePath
        : null;

    selectedItems = {};
    if (widget.existingPack != null) {
      for (var item in widget.existingPack!.items) {
        try {
          final prod = widget.availableProducts.firstWhere(
            (p) => p.id == item.productId,
          );
          selectedItems[prod] = item.quantity;
        } catch (_) {}
      }
    }
  }

  /// Tras un intento fallido de guardar, los errores se recalculan al teclear.
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  /// Tras el primer intento fallido de guardar, los errores de los
  /// componentes se muestran en línea y se recalculan al corregir.
  bool _showComponentErrors = false;

  /// Stock del producto contando lo que ya está dentro del pack que se edita;
  /// null = servicio, sin límite (PACK-011).
  int? _available(Product product) {
    if (product.isService) return null;
    final pack = widget.existingPack;
    if (pack == null) return product.units;
    final inPack = pack.items
        .where((i) => i.productId == product.id)
        .fold(0, (total, i) => total + i.quantity);
    return product.units + inPack * pack.units;
  }

  /// Packs que da para hacer con los componentes elegidos (nulo sin límite:
  /// ninguno, o solo servicios).
  int? get _maxUnits {
    int? max;
    for (final entry in selectedItems.entries) {
      if (entry.value <= 0) continue;
      final available = _available(entry.key);
      if (available == null) continue;
      final possible = available ~/ entry.value;
      if (max == null || possible < max) max = possible;
    }
    return max;
  }

  /// Error de la lista de componentes (vacía o sin stock suficiente).
  String? get _componentsError {
    if (selectedItems.isEmpty) return context.l10n.packAddAtLeastOne;
    for (final entry in selectedItems.entries) {
      if (entry.value <= 0) continue;
      final available = _available(entry.key);
      if (available != null && entry.value * packUnits > available) {
        return context.l10n.packInsufficientStock(
          entry.key.name,
          packUnits.toString(),
        );
      }
    }
    return null;
  }

  /// Guardando: un doble toque no puede crear dos packs.
  bool _saving = false;

  Future<void> _savePack() async {
    if (_saving) return;
    // Mismo criterio en todos los formularios: los errores se ven en línea,
    // junto al campo o la lista afectada, nunca en un aviso flotante
    final fieldsOk = _formKey.currentState!.validate();
    final componentsOk = _componentsError == null;
    if (!fieldsOk || !componentsOk) {
      setState(() {
        _autovalidate = AutovalidateMode.onUserInteraction;
        _showComponentErrors = true;
      });
      scrollToFirstFormError(_formKey);
      return;
    }
    _formKey.currentState!.save();

    final packItemsList = selectedItems.entries
        .where((e) => e.value > 0)
        .map(
          (e) => PackItem(
            productId: e.key.id!,
            productName: e.key.name,
            quantity: e.value,
          ),
        )
        .toList();

    final newPack = Pack(
      id: widget.existingPack?.id,
      name: packName,
      price: packPrice,
      units: packUnits,
      imagePath: oldImagePath,
      imageBytes: selectedImageBytes,
      items: packItemsList,
      barcode: barcode,
    );

    setState(() => _saving = true);
    try {
      await widget.onSave(newPack);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickAndSetImage(
    ImageSource source,
    BuildContext sheetContext,
  ) async {
    Navigator.pop(sheetContext);
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    final bytes = await pickCompressedPhoto(context, source);
    if (bytes == null || !mounted) return;

    setState(() {
      selectedImageBytes = bytes;
      oldImagePath = null;
    });
  }

  Widget _buildImagePickerWidget() {
    return Semantics(
      button: true,
      label: selectedImageBytes == null && oldImagePath == null
          ? context.l10n.photoAdd
          : context.l10n.photoChange,
      child: GestureDetector(
        onTap: () async {
          showAppSheet(
            context: context,
            builder: (context) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.camera_alt),
                    title: Text(context.l10n.camera),
                    onTap: () => _pickAndSetImage(ImageSource.camera, context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: Text(context.l10n.gallery),
                    onTap: () => _pickAndSetImage(ImageSource.gallery, context),
                  ),
                ],
              ),
            ),
          );
        },
        child: Container(
          height: 85,
          width: 85,
          decoration: BoxDecoration(
            // 💡 Color dinámico para la caja de la imagen
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            image: selectedImageBytes != null
                ? DecorationImage(
                    image: MemoryImage(selectedImageBytes!),
                    fit: BoxFit.cover,
                  )
                : (oldImagePath != null
                      ? DecorationImage(
                          image: FileImage(File(oldImagePath!)),
                          fit: BoxFit.cover,
                        )
                      : null),
          ),
          child: (selectedImageBytes == null && oldImagePath == null)
              ? Icon(
                  Icons.add_a_photo,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant, // 💡 Color dinámico
                  size: 30,
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildPackDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(child: _buildImagePickerWidget()),
        const SizedBox(height: 16),
        _buildNameField(),
        // Hueco para que un error no se pegue a la etiqueta del siguiente
        const SizedBox(height: 20),
        Row(
          // Arriba: un error en un campo no baja al de al lado
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildPriceField()),
            const SizedBox(width: 10),
            Expanded(child: _buildUnitsField()),
          ],
        ),
      ],
    );
  }

  Widget _buildProductSelector(List<Product> availableOptions) {
    return Align(
      alignment: Alignment.centerLeft,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.add),
        label: Text(context.l10n.packAddProductButton),
        onPressed: availableOptions.isEmpty
            ? null
            : () async {
                final product = await showProductPicker(
                  context,
                  products: availableOptions,
                );
                if (product != null && mounted) {
                  setState(() => selectedItems[product] = 1);
                }
              },
      ),
    );
  }

  /// "Por separado 14,00 € · Ahorras 2,00 €" mientras se monta el pack.
  Widget _buildSavingHint() {
    if (selectedItems.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final separate = selectedItems.entries.fold<double>(
      0,
      (t, e) => t + e.key.price * e.value,
    );
    final saving = separate - packPrice;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(Icons.savings_outlined, size: 18, color: colors.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              context.l10n.packSeparatePrice(context.amount(separate)),
              style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
            ),
          ),
          if (packPrice > 0 && saving > 0.005)
            Text(
              context.l10n.comboSaving(context.amount(saving)),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }

  Widget _buildComponentsSection(
    List<Product> availableOptions,
    int parsedUnits, {
    required bool centerEmptyState,
    bool constrainList = true,
  }) {
    final emptyState = Text(
      context.l10n.packEmpty,
      style: TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        fontSize: 13,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionLabel(
          context.l10n.packComponents,
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        ),
        _buildProductSelector(availableOptions),
        if (_showComponentErrors && _componentsError != null)
          FormErrorAnchor(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _componentsError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        _buildSavingHint(),
        const SizedBox(height: 12),
        if (constrainList)
          Flexible(
            child: _buildComponentList(
              emptyState,
              parsedUnits,
              centerEmptyState,
            ),
          )
        else
          _buildComponentList(emptyState, parsedUnits, centerEmptyState),
      ],
    );
  }

  Widget _buildComponentList(
    Widget emptyState,
    int parsedUnits,
    bool centerEmptyState,
  ) {
    if (selectedItems.isEmpty) {
      return centerEmptyState
          ? Center(child: emptyState)
          : Padding(padding: const EdgeInsets.all(16), child: emptyState);
    }

    return ListView(
      shrinkWrap: true,
      physics: centerEmptyState
          ? const ClampingScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      children: _buildItemsList(parsedUnits: parsedUnits),
    );
  }

  /// Texto en vivo de nombre, precio y unidades (null = sin tocar).
  String? _nameText;
  String? _priceText;
  String? _unitsText;

  String get _initialPriceText {
    final price = widget.existingPack?.price ?? 0.0;
    return price > 0 ? context.amountInput(price) : '';
  }

  /// Hay datos que se perderían al salir: algo distinto de como se abrió
  /// (escribir y volver a dejarlo igual no cuenta).
  bool _hasChanges() {
    final pack = widget.existingPack;
    if (_nameText != null && _nameText != (pack?.name ?? '')) return true;
    if (_priceText != null && _priceText != _initialPriceText) return true;
    if (_unitsText != null && _unitsText != '${pack?.units ?? 1}') return true;
    if (selectedImageBytes != pack?.imageBytes) return true;
    if (barcode != pack?.barcode) return true;
    final initial = {
      for (final item in pack?.items ?? <PackItem>[])
        item.productId: item.quantity,
    };
    final current = {for (final e in selectedItems.entries) e.key.id: e.value};
    if (initial.length != current.length) return true;
    return current.entries.any((e) => initial[e.key] != e.value);
  }

  @override
  Widget build(BuildContext context) {
    // "Atrás" no pierde en silencio lo escrito; Cancelar sí descarta directo
    return DiscardChangesGuard(
      hasChanges: _hasChanges,
      child: _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = screenSize.width > screenSize.height;
    final availableOptions = widget.availableProducts
        .where((product) => !selectedItems.containsKey(product))
        .toList();
    final parsedUnits = int.tryParse(packUnits.toString()) ?? 1;

    // Móvil: panel a pantalla completa con los botones siempre visibles
    if (AdaptiveForm.isSingleColumn(context)) {
      return AdaptiveFormScaffold(
        title: widget.existingPack == null
            ? context.l10n.createPackTitle
            : context.l10n.editPackTitle,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: _saving ? null : _savePack,
            child: Text(
              widget.existingPack == null
                  ? context.l10n.save
                  : context.l10n.update,
            ),
          ),
        ],
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPackDetails(),
              const SizedBox(height: AppSpacing.xl),
              _buildComponentsSection(
                availableOptions,
                parsedUnits,
                centerEmptyState: false,
                constrainList: false,
              ),
            ],
          ),
        ),
      );
    }

    // Como AdaptiveFormScaffold: tocar un campo numérico selecciona su valor
    return SelectAllOnFocus(
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Theme.of(context).cardColor,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isLandscape ? 850 : screenSize.width * 0.90,
            maxHeight: screenSize.height * 0.85,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidate,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.existingPack == null
                        ? context.l10n.createPackTitle
                        : context.l10n.editPackTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: isLandscape
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 11,
                                child: _buildComponentsSection(
                                  availableOptions,
                                  parsedUnits,
                                  centerEmptyState: true,
                                ),
                              ),
                              const VerticalDivider(width: 24, thickness: 1),
                              Expanded(
                                flex: 9,
                                child: SingleChildScrollView(
                                  child: _buildPackDetails(),
                                ),
                              ),
                            ],
                          )
                        : SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildPackDetails(),
                                const SizedBox(height: AppSpacing.xl),
                                _buildComponentsSection(
                                  availableOptions,
                                  parsedUnits,
                                  centerEmptyState: false,
                                  constrainList: false,
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(context.l10n.cancel),
                      ),
                      // Igual que el resto de formularios: Guardar / Actualizar
                      FilledButton(
                        onPressed: _saving ? null : _savePack,
                        child: Text(
                          widget.existingPack == null
                              ? context.l10n.save
                              : context.l10n.update,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- MÉTODOS EXTRACTOS PARA EVITAR REPETIR CÓDIGO ---

  Widget _buildNameField() {
    return TextFormField(
      initialValue: packName,
      // Igual que el nombre del producto: foco al crear y mayúscula inicial
      autofocus: widget.existingPack == null,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: context.l10n.packName,
        isDense: true,
      ),
      validator: (value) =>
          value == null || value.trim().isEmpty ? context.l10n.required : null,
      onChanged: (value) => _nameText = value,
      onSaved: (value) => packName = value!.trim(),
    );
  }

  Widget _buildPriceField() {
    return TextFormField(
      initialValue: packPrice > 0 ? context.amountInput(packPrice) : '',
      decoration: InputDecoration(
        labelText: context.l10n.packPrice,
        errorMaxLines: 3,
      ).withSymbol('€'),
      keyboardType: AppNumbers.decimalKeyboard,
      inputFormatters: AppNumbers.decimalInputFormatters,
      validator: (value) {
        if (value == null || value.trim().isEmpty) return context.l10n.required;
        final price = AppNumbers.parseDecimal(value);
        return price == null || price < 0 ? context.l10n.invalidNumber : null;
      },
      onChanged: (value) => setState(() {
        _priceText = value;
        packPrice = AppNumbers.parseDecimal(value) ?? 0.0;
      }),
      onSaved: (value) => packPrice = AppNumbers.parseDecimal(value) ?? 0.0,
    );
  }

  Widget _buildUnitsField() {
    return UnitsFormField(
      label: context.l10n.packStartingStock,
      initialValue: '$packUnits',
      max: _maxUnits,
      validator: (value) {
        if (value == null || value.trim().isEmpty) return context.l10n.required;
        return AppNumbers.parseInt(value) == null
            ? context.l10n.invalidWholeNumber
            : null;
      },
      // Al escribir se recalcula al momento lo necesario de cada componente
      onChanged: (value) => setState(() {
        _unitsText = value;
        packUnits = AppNumbers.parseInt(value) ?? 0;
      }),
      onSaved: (value) => packUnits = AppNumbers.parseInt(value) ?? 1,
    );
  }

  List<Widget> _buildItemsList({required int parsedUnits}) {
    return selectedItems.keys.map((product) {
      final qtyPerPack = selectedItems[product]!;

      final effectiveAvailable = _available(product);
      final neededTotal = qtyPerPack * parsedUnits;

      return Card(
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: Theme.of(context).cardColor, // 💡 Fondo de tarjeta adaptativo
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
          ), // 💡 Borde adaptativo
        ),
        elevation: 0,
        child: ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          title: Text(
            product.name,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            effectiveAvailable == null
                ? context.l10n.packServiceDetails
                : context.l10n.packStockDetails(
                    effectiveAvailable.toString(),
                    neededTotal.toString(),
                  ),
            style: TextStyle(
              fontSize: 11,
              // 💡 Lógica de color dinámica
              color:
                  effectiveAvailable != null && neededTotal > effectiveAvailable
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Mismo contador "− n +" que el stock del inventario
              QuantityStepper(
                label: '$qtyPerPack',
                onDecrement: qtyPerPack > 1
                    ? () => setState(
                        () => selectedItems[product] = qtyPerPack - 1,
                      )
                    : null,
                onIncrement:
                    effectiveAvailable == null ||
                        ((qtyPerPack + 1) * parsedUnits) <= effectiveAvailable
                    ? () => setState(
                        () => selectedItems[product] = qtyPerPack + 1,
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: context.l10n.delete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error, // 💡 Rojo error
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    selectedItems.remove(product);
                  });
                },
              ),
            ],
          ),
        ),
      );
    }).toList();
  }
}
