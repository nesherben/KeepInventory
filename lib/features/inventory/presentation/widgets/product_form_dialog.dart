import '../../../../core/services/feedback_service.dart';

import 'package:keepinventory/core/shared_widgets/form_error_scroll.dart';

import 'dart:io';

import 'package:keepinventory/core/shared_widgets/form_fields.dart';
import 'package:keepinventory/core/shared_widgets/pick_photo.dart';

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../../core/shared_widgets/service_tag.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/average_cost.dart';
import '../../domain/product.dart';
import '../../data/product_model.dart';
import '../../../promotions/domain/promotion.dart';
import 'category_picker.dart';
import '../../../../core/shared_widgets/discard_changes_guard.dart';
import '../../../../core/shared_widgets/adaptive_form.dart';

import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';


/// Formulario de alta y edición de un producto.
class ProductFormDialog extends StatefulWidget {
  final Product? productToEdit;
  final Map<int, Promotion> promotionsMap;

  /// Nombres de las categorías por id (para mostrar la actual).
  final Map<int, String> categoryNames;

  /// Unidades del producto que ya están dentro de packs montados.
  final int packedUnits;

  /// Guarda el producto; el diálogo se cierra solo después.
  final Future<void> Function(ProductModel product, bool isEditing) onSave;

  const ProductFormDialog({
    super.key,
    this.productToEdit,
    required this.promotionsMap,
    required this.onSave,
    this.categoryNames = const {},
    this.packedUnits = 0,
  });

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  /// Nueva tras «Guardar y otro»: recrea los campos, ya vacíos.
  var _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();

  @override
  void dispose() {
    _nameFocus.dispose();
    super.dispose();
  }

  late String _name;
  late int _units;

  /// Servicio: sin stock, se vende sin límite (INV-016).
  bool _isService = false;
  late double _price;
  late double _cost;
  int? _selectedPromotionId;
  int? _categoryId;

  /// Categoría de partida: la del producto o la mantenida al guardar otro.
  int? _initialCategoryId;
  String? _categoryName;
  Uint8List? _selectedImageBytes;
  String? _oldImagePath;

  /// Código de barras (INV-015). En GitHub no se ve y se conserva tal cual.
  String? _barcode;

  /// Precio y coste mientras se escriben (para el margen en vivo).
  double? _livePrice;
  double? _liveCost;
  bool _saving = false;

  /// Texto en vivo de nombre, precio, coste y unidades (null = sin tocar).
  String? _nameText;
  String? _priceText;
  String? _costText;
  String? _unitsText;

  /// Texto con que se rellena un importe al abrir ('' si es 0).
  String _amountText(double? value) =>
      value == null || value == 0.0 ? '' : context.amountInput(value);

  /// Unidades con que se abre el formulario: vacías en un alta y en un
  /// servicio, que no tiene (al pasarlo a producto hay que escribirlas).
  String get _initialUnitsText {
    final p = widget.productToEdit;
    return p == null || p.isService ? '' : '${p.units}';
  }

  /// true si algo difiere de como se abrió el formulario (CORE-021).
  bool _hasChanges() {
    final p = widget.productToEdit;
    bool changed(String? live, String initial) =>
        live != null && live != initial;
    return changed(_nameText, p?.name ?? '') ||
        changed(_priceText, _amountText(p?.price)) ||
        changed(_costText, _amountText(p?.cost)) ||
        changed(_unitsText, _initialUnitsText) ||
        _isService != (p?.isService ?? false) ||
        _categoryId != _initialCategoryId ||
        _selectedPromotionId != p?.promotionId ||
        _selectedImageBytes != p?.imageBytes ||
        _barcode != p?.barcode;
  }

  /// Tras el primer intento fallido de guardar, los errores se recalculan al
  /// teclear (no se quedan pegados hasta volver a pulsar Guardar).
  AutovalidateMode _autovalidate = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    final p = widget.productToEdit;
    _name = p?.name ?? '';
    _units = p?.units ?? 0;
    _isService = p?.isService ?? false;
    _price = p?.price ?? 0.0;
    _cost = p?.cost ?? 0.0;
    _selectedPromotionId = p?.promotionId;
    _categoryId = _initialCategoryId = p?.categoryId;
    _categoryName = widget.categoryNames[p?.categoryId];
    _selectedImageBytes = p?.imageBytes;
    _oldImagePath = p?.imagePath;
    _barcode = p?.barcode;
    _livePrice = p?.price;
    _liveCost = p?.cost;
  }

  Future<void> _pickAndCompressImage() async {
    final source = await _showImageSourcePicker();
    if (source != null) await _processImage(source);
  }

  Future<ImageSource?> _showImageSourcePicker() {
    return showAppSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(sheetContext.l10n.camera),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(sheetContext.l10n.gallery),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _processImage(ImageSource source) async {
    final compressed = await pickCompressedPhoto(context, source);
    if (compressed == null || !mounted) return;

    setState(() {
      _selectedImageBytes = compressed;
      _oldImagePath = null;
    });
  }

  /// Promediar el coste nuevo con el del stock anterior (INV-014).
  bool _average = true;

  /// Unidades escritas ahora mismo (null si no son un número).
  int? get _liveUnits => _unitsText == null
      ? widget.productToEdit?.units
      : AppNumbers.parseInt(_unitsText!);

  bool get _canAverage {
    final p = widget.productToEdit;
    return p != null &&
        !_isService &&
        AverageCost.applies(
          oldUnits: p.units,
          oldCost: p.cost,
          newUnits: _liveUnits,
          newCost: _liveCost,
        );
  }

  /// El coste que se va a guardar: el escrito, o la media si toca.
  double? get _effectiveCost {
    if (!_average || !_canAverage) return _liveCost;
    final p = widget.productToEdit!;
    return AverageCost.of(
      oldUnits: p.units,
      oldCost: p.cost,
      newUnits: _liveUnits!,
      newCost: _liveCost!,
    );
  }

  Widget _buildAverageSwitch() {
    if (!_canAverage) return const SizedBox.shrink();
    final p = widget.productToEdit!;
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      value: _average,
      title: Text(context.l10n.productAverageCostToggle),
      subtitle: Text(
        _average
            ? context.l10n.productAverageCostResult(
                p.units,
                _liveUnits! - p.units,
                context.amount(_effectiveCost!),
                context.amount(p.cost),
                context.amount(_liveCost!),
              )
            : context.l10n.productAverageCostOff,
      ),
      onChanged: (v) => setState(() => _average = v),
    );
  }

  ProductModel _createProductModel() {
    return ProductModel(
      id: widget.productToEdit?.id,
      name: _name,
      units: _isService ? 0 : _units,
      isService: _isService,
      price: _price,
      cost: _average && _canAverage ? _effectiveCost! : _cost,
      imagePath: _oldImagePath,
      imageBytes: _selectedImageBytes,
      promotionId: _selectedPromotionId,
      categoryId: _categoryId,
      barcode: _barcode,
    );
  }

  Future<void> _pickCategory() async {
    final pick = await pickCategory(context, currentId: _categoryId);
    if (pick == null || !mounted) return;
    setState(() {
      _categoryId = pick.category?.id;
      _categoryName = pick.category?.name;
    });
  }

  Future<void> _saveProduct({bool addAnother = false}) async {
    if (_saving) return;
    final form = _formKey.currentState!;
    if (!form.validate()) {
      setState(() => _autovalidate = AutovalidateMode.onUserInteraction);
      scrollToFirstFormError(_formKey);
      return;
    }
    form.save();

    final isEditing = widget.productToEdit != null;
    setState(() => _saving = true);
    try {
      await widget.onSave(_createProductModel(), isEditing);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    if (addAnother) {
      _startAnother();
    } else {
      Navigator.pop(context);
    }
  }

  /// Deja el formulario listo para otro producto (INV-013): todo vacío menos
  /// la categoría, y el cursor en el nombre.
  void _startAnother() {
    setState(() {
      _formKey = GlobalKey<FormState>();
      _autovalidate = AutovalidateMode.disabled;
      _name = '';
      _units = 0;
      _isService = false;
      _price = 0;
      _cost = 0;
      _nameText = _priceText = _costText = _unitsText = null;
      _livePrice = _liveCost = null;
      _selectedPromotionId = null;
      _selectedImageBytes = null;
      _oldImagePath = null;
      _barcode = null;
      _initialCategoryId = _categoryId;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final form = _formKey.currentContext;
      if (form == null || !form.mounted) return;
      Scrollable.maybeOf(form)?.position.jumpTo(0);
      _nameFocus.requestFocus();
    });
  }

  /// Vacío → "Requerido"; no numérico o negativo → "número no válido".
  String? _validateNumber(String? value, {bool integer = false}) {
    if (value == null || value.trim().isEmpty) return context.l10n.required;
    final parsed = integer
        ? AppNumbers.parseInt(value)?.toDouble()
        : AppNumbers.parseDecimal(value);
    if (parsed == null || parsed < 0) {
      return integer
          ? context.l10n.invalidWholeNumber
          : context.l10n.invalidNumber;
    }
    return null;
  }

  /// "Margen por unidad: 2,50 € (42 %)" en vivo; en rojo si hay pérdidas.
  Widget _buildMarginHint() {
    final price = _livePrice;
    final cost = _effectiveCost;
    if (price == null || cost == null || price <= 0) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    final margin = price - cost;
    final loss = margin < 0;
    final hint = Row(
      children: [
        Icon(
          loss ? Icons.trending_down : Icons.trending_up,
          size: 18,
          color: loss ? colors.error : colors.primary,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            loss
                ? context.l10n.productFormLoss(context.amount(-margin))
                : context.l10n.productFormMargin(
                    context.amount(margin),
                    context.percent(margin / price * 100),
                  ),
            style: TextStyle(
              fontSize: 13,
              color: loss ? colors.error : colors.onSurfaceVariant,
              fontWeight: loss ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
    return Padding(padding: const EdgeInsets.only(top: 6), child: hint);
  }

  /// «Producto | Servicio», con lo que implica cada uno (INV-016).
  Widget _buildTypeSelector() {
    final colors = Theme.of(context).colorScheme;
    final lost = widget.productToEdit?.units ?? 0;
    final leavesService =
        !_isService && (widget.productToEdit?.isService ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: context.l10n.itemTypeLabel,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                icon: const Icon(Icons.inventory_2_outlined),
                label: Text(context.l10n.itemTypeProduct),
              ),
              ButtonSegment(
                value: true,
                icon: const Icon(serviceIcon),
                label: Text(context.l10n.itemTypeService),
              ),
            ],
            selected: {_isService},
            onSelectionChanged: (v) {
              FeedbackService.select();
              setState(() => _isService = v.first);
            },
          ),
        ),
        if (_isService) ...[
          const SizedBox(height: 8),
          Text(
            context.l10n.itemServiceHint,
            style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
          ),
          if (lost > 0) ...[
            const SizedBox(height: 4),
            _typeWarning(context.l10n.itemServiceUnitsLost(lost)),
          ],
        ],
        if (leavesService && widget.packedUnits > 0) ...[
          const SizedBox(height: 8),
          _typeWarning(
            context.l10n.itemServiceToProductPacks(widget.packedUnits),
          ),
        ],
      ],
    );
  }

  Widget _typeWarning(String text) => Row(
    children: [
      const Icon(
        Icons.warning_amber_rounded,
        size: 18,
        color: AppColors.warning,
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );

  Widget _buildImagePicker() {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Semantics(
        button: true,
        label: _selectedImageBytes == null && _oldImagePath == null
            ? context.l10n.photoAdd
            : context.l10n.photoChange,
        child: GestureDetector(
          onTap: _pickAndCompressImage,
          child: Container(
            height: 100,
            width: 100,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              image: _selectedImageBytes != null
                  ? DecorationImage(
                      image: MemoryImage(_selectedImageBytes!),
                      fit: BoxFit.cover,
                    )
                  : (_oldImagePath != null
                        ? DecorationImage(
                            image: FileImage(File(_oldImagePath!)),
                            fit: BoxFit.cover,
                          )
                        : null),
            ),
            child: _selectedImageBytes == null && _oldImagePath == null
                ? Icon(
                    Icons.add_a_photo,
                    size: 40,
                    color: colors.onSurfaceVariant,
                  )
                : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.productToEdit != null;
    final isSheet = AdaptiveForm.isSingleColumn(context);
    final isLandscape =
        MediaQuery.of(context).size.width > MediaQuery.of(context).size.height;
    // Móvil: campos a todo el ancho. Tablet apaisada: dos columnas.
    const dialogWidth = 760.0;
    final fieldWidth = isSheet
        ? double.infinity
        : isLandscape
        ? (dialogWidth - 12) / 2
        : dialogWidth;

    Widget field(Widget child) => SizedBox(width: fieldWidth, child: child);
    // A todo el ancho también con dos columnas
    Widget wide(Widget child) =>
        SizedBox(width: isSheet ? double.infinity : dialogWidth, child: child);

    // Atrás / deslizar / tocar fuera con cambios pregunta antes de descartar
    return DiscardChangesGuard(
      hasChanges: _hasChanges,
      child: AdaptiveFormScaffold(
        title: switch ((isEditing, _isService)) {
          (true, false) => context.l10n.productFormEditTitle,
          (true, true) => context.l10n.serviceFormEditTitle,
          (false, false) => context.l10n.productFormNewTitle,
          (false, true) => context.l10n.serviceFormNewTitle,
        },
        dialogWidth: dialogWidth,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          if (!isEditing)
            OutlinedButton(
              onPressed: _saving ? null : () => _saveProduct(addAnother: true),
              child: Text(context.l10n.saveAndAddAnother),
            ),
          FilledButton(
            onPressed: _saving ? null : _saveProduct,
            child: Text(isEditing ? context.l10n.update : context.l10n.save),
          ),
        ],
        child: Form(
          key: _formKey,
          autovalidateMode: _autovalidate,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            // Hueco para que un error no se pegue a la etiqueta del siguiente
            runSpacing: 20,
            // Orden de uso: nombre → precio → coste (margen) → unidades.
            // "Siguiente" en el teclado salta de campo; el último guarda.
            children: [
              wide(_buildImagePicker()),
              wide(_buildTypeSelector()),
              field(
                TextFormField(
                  initialValue: _name,
                  focusNode: _nameFocus,
                  autofocus: !isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: _isService
                        ? context.l10n.serviceName
                        : context.l10n.productName,
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? context.l10n.required
                      : null,
                  onChanged: (v) => _nameText = v,
                  onSaved: (v) => _name = v!.trim(),
                ),
              ),
              field(
                CategoryField(
                  categoryName: _categoryName,
                  onTap: _pickCategory,
                ),
              ),
              // Precio y coste juntos: se ven los dos con el teclado abierto
              wide(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            initialValue: _amountText(_price),
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: context.l10n.salePrice,
                              errorMaxLines: 3,
                            ).withSymbol('€'),
                            keyboardType: AppNumbers.decimalKeyboard,
                            inputFormatters: AppNumbers.decimalInputFormatters,
                            validator: _validateNumber,
                            onChanged: (v) => setState(() {
                              _priceText = v;
                              _livePrice = AppNumbers.parseDecimal(v);
                            }),
                            onSaved: (v) =>
                                _price = AppNumbers.parseDecimal(v)!,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            initialValue: _amountText(_cost),
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: context.l10n.acquisitionCost,
                              errorMaxLines: 3,
                            ).withSymbol('€'),
                            keyboardType: AppNumbers.decimalKeyboard,
                            inputFormatters: AppNumbers.decimalInputFormatters,
                            validator: _validateNumber,
                            onChanged: (v) => setState(() {
                              _costText = v;
                              _liveCost = AppNumbers.parseDecimal(v);
                            }),
                            onSaved: (v) => _cost = AppNumbers.parseDecimal(v)!,
                          ),
                        ),
                      ],
                    ),
                    _buildMarginHint(),
                  ],
                ),
              ),
              if (!_isService)
                field(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      UnitsFormField(
                        label: context.l10n.unitsInStock,
                        // Al volver de «Servicio» se recupera lo escrito
                        initialValue: _unitsText ?? _initialUnitsText,
                        textInputAction: TextInputAction.done,
                        validator: (v) => _validateNumber(v, integer: true),
                        onChanged: (v) => setState(() => _unitsText = v),
                        onSaved: (v) => _units = AppNumbers.parseInt(v)!,
                        onFieldSubmitted: (_) => _saveProduct(),
                      ),
                      _buildAverageSwitch(),
                    ],
                  ),
                ),
              field(
                DropdownButtonFormField<int?>(
                  initialValue: _selectedPromotionId,
                  // Como el resto de menús (CORE-039)
                  borderRadius: BorderRadius.circular(16),
                  dropdownColor: Theme.of(context).colorScheme.surface,
                  decoration: InputDecoration(
                    labelText: context.l10n.appliedPromotion,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(context.l10n.noPromotion),
                    ),
                    ...widget.promotionsMap.values.map(
                      (p) => DropdownMenuItem(value: p.id, child: Text(p.name)),
                    ),
                  ],
                  onChanged: (v) {
                    FeedbackService.select();
                    setState(() => _selectedPromotionId = v);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
