import 'package:keepinventory/core/shared_widgets/form_fields.dart';

import '../../../core/shared_widgets/adaptive_form.dart';

import 'package:keepinventory/core/shared_widgets/form_error_scroll.dart';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../core/shared_widgets/app_alerts.dart';
import '../../../core/shared_widgets/app_ui.dart';
import '../../../core/shared_widgets/discard_changes_guard.dart';
import '../../inventory/domain/product.dart';
import '../../inventory/domain/product_category.dart';
import '../../inventory/presentation/widgets/product_picker_sheet.dart';
import '../data/datasources/combo_local_datasource.dart';
import '../data/repositories/combo_repository_impl.dart';
import '../domain/combo.dart';

import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';

/// Borrador editable de un hueco: un producto concreto o una categoría
/// ("cualquier camiseta"), y cuántas unidades lleva.
class _SlotDraft {
  _SlotDraft({this.productId, this.categoryId, this.quantity = 1});

  int? productId;
  int? categoryId;
  int quantity;

  bool get isEmpty => productId == null && categoryId == null;

  /// Para comparar con los huecos con que se abrió el formulario.
  String get signature => '$productId/$categoryId/$quantity';
}

/// Crear / editar un combo: nombre, productos (cada uno con su cantidad)
/// y precio, con el ahorro frente a comprar por separado en vivo.
/// Devuelve `true` al guardar.
class ComboFormScreen extends StatefulWidget {
  const ComboFormScreen({
    super.key,
    this.combo,
    required this.products,
    required this.otherCombos,
    this.categories = const [],
  });

  /// Categorías, para huecos "cualquier producto de…".
  final List<ProductCategory> categories;

  final Combo? combo;

  /// Productos activos.
  final List<Product> products;

  /// Resto de combos: un producto solo puede estar en uno.
  final List<Combo> otherCombos;

  @override
  State<ComboFormScreen> createState() => _ComboFormScreenState();
}

class _ComboFormScreenState extends State<ComboFormScreen> {
  final _repository = ComboRepositoryImpl(ComboLocalDatasource());
  final _name = TextEditingController();
  final _price = TextEditingController();
  late final List<_SlotDraft> _slots;
  late final Map<int, Product> _productsById;
  late final Map<int, String> _productCombo;
  bool _saving = false;
  bool _initialized = false;
  final _formKey = GlobalKey<FormState>();

  /// Tras el primer intento fallido, los errores se ven en línea y se
  /// recalculan al corregir (igual que en el resto de formularios).
  bool _showErrors = false;

  /// Estado con que se abrió, para saber si hay cambios sin guardar.
  late final List<String> _initialSlots;
  String _initialPrice = '';

  /// true si nombre, precio o huecos difieren de los iniciales (CORE-021).
  bool _hasChanges() {
    if (_name.text != (widget.combo?.name ?? '')) return true;
    if (_price.text != _initialPrice) return true;
    final current = [for (final s in _slots) s.signature];
    if (current.length != _initialSlots.length) return true;
    for (var i = 0; i < current.length; i++) {
      if (current[i] != _initialSlots[i]) return true;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    final combo = widget.combo;
    _name.text = combo?.name ?? '';
    _slots = combo == null
        ? [_SlotDraft(), _SlotDraft()]
        : [
            for (final s in combo.slots)
              _SlotDraft(
                productId: s.isCategory || s.productIds.isEmpty
                    ? null
                    : s.productIds.first,
                categoryId: s.categoryId,
                quantity: s.quantity,
              ),
          ];
    _initialSlots = [for (final s in _slots) s.signature];
    _productsById = {
      for (final p in widget.products)
        if (p.id != null) p.id!: p,
    };
    _productCombo = {
      for (final c in widget.otherCombos)
        for (final slot in c.slots)
          if (!slot.isCategory)
            for (final id in slot.productIds) id: c.name,
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // El precio se rellena con el formato local (necesita el contexto)
    if (!_initialized && widget.combo != null) {
      _price.text = context.amountInput(widget.combo!.price);
      _initialPrice = _price.text;
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  String? _categoryName(int? id) =>
      widget.categories.where((c) => c.id == id).firstOrNull?.name;

  /// Precio de referencia de un hueco: el del producto, o en una categoría
  /// el más caro (es lo que el combo usa primero en el carrito).
  double _slotPrice(_SlotDraft slot) {
    if (slot.categoryId != null) {
      return widget.products
          .where((p) => p.categoryId == slot.categoryId)
          .fold(0.0, (m, p) => p.price > m ? p.price : m);
    }
    return _productsById[slot.productId]?.price ?? 0.0;
  }

  /// Precio por separado: precio de cada hueco × cantidad.
  double get _separateTotal =>
      _slots.fold(0.0, (t, slot) => t + _slotPrice(slot) * slot.quantity);

  double? get _priceValue => AppNumbers.parseDecimal(_price.text);

  /// Error de la lista de huecos (pocos huecos o alguno sin producto).
  String? get _slotsError {
    if (_slots.length < 2) return context.l10n.comboErrorMinSlots;
    if (_slots.any((s) => s.isEmpty)) return context.l10n.comboErrorEmptySlot;
    return null;
  }

  Future<void> _pickProduct(_SlotDraft slot) async {
    final usedElsewhere = {
      for (final other in _slots)
        if (!identical(other, slot) && other.productId != null)
          other.productId!,
    };
    final pick = await showProductOrCategoryPicker(
      context,
      products: widget.products,
      categories: widget.categories,
      offerCategories: true,
      selectedId: slot.productId,
      selectedCategoryId: slot.categoryId,
      disabledReason: (p) {
        final otherCombo = _productCombo[p.id];
        if (otherCombo != null) {
          return context.l10n.comboProductInOtherCombo(otherCombo);
        }
        if (usedElsewhere.contains(p.id)) {
          return context.l10n.comboProductInOtherSlot;
        }
        return null;
      },
    );
    if (pick == null) return;
    setState(() {
      slot.productId = pick.product?.id;
      slot.categoryId = pick.category?.id;
    });
  }

  Future<bool> _confirm(String title, String message) async {
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.save),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final price = _priceValue;
    final fieldsOk = _formKey.currentState!.validate();
    if (!fieldsOk || _slotsError != null || price == null) {
      setState(() => _showErrors = true);
      scrollToFirstFormError(_formKey);
      return;
    }

    if (price >= _separateTotal &&
        !await _confirm(
          context.l10n.comboNoSavingTitle,
          context.l10n.comboNoSavingWarning,
        )) {
      return;
    }
    if (!mounted) return;

    // Gana el combo: se avisa de los productos con promoción propia
    final withPromo = {
      for (final s in _slots)
        for (final p in widget.products)
          if (p.promotionId != null &&
              (p.id == s.productId ||
                  (s.categoryId != null && p.categoryId == s.categoryId)))
            p.name,
    };
    if (withPromo.isNotEmpty &&
        !await _confirm(
          context.l10n.comboOwnPromoTitle,
          context.l10n.comboOwnPromoWarning(
            withPromo.join(', '),
            withPromo.length,
          ),
        )) {
      return;
    }
    if (!mounted) return;

    setState(() => _saving = true);
    try {
      await _repository.saveCombo(
        Combo(
          id: widget.combo?.id,
          name: name,
          price: price,
          slots: [
            for (final s in _slots)
              s.categoryId != null
                  ? ComboSlot(
                      name: _categoryName(s.categoryId) ?? '',
                      quantity: s.quantity,
                      productIds: [
                        for (final p in widget.products)
                          if (p.categoryId == s.categoryId) p.id!,
                      ],
                      categoryId: s.categoryId,
                    )
                  : ComboSlot(
                      name: _productsById[s.productId]?.name ?? '',
                      quantity: s.quantity,
                      productIds: [s.productId!],
                    ),
          ],
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    AppAlerts.showSuccess(context, context.l10n.comboSaved);
    Navigator.pop(context, true);
  }

  Widget _buildSlot(int index) {
    final slot = _slots[index];
    final colors = Theme.of(context).colorScheme;
    final product = _productsById[slot.productId];
    final categoryName = _categoryName(slot.categoryId);
    final title = categoryName != null
        ? context.l10n.comboSlotAnyOf(categoryName)
        : product?.name;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: () => _pickProduct(slot),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Icon(
                      categoryName != null
                          ? Icons.category_outlined
                          : Icons.inventory_2_outlined,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title ?? context.l10n.comboSlotNoProducts,
                            style: TextStyle(
                              color: title == null
                                  ? (_showErrors
                                        ? colors.error
                                        : colors.primary)
                                  : colors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (title != null)
                            Text(
                              context.money(_slotPrice(slot)),
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          QuantityStepper(
            label: '×${slot.quantity}',
            onIncrement: () => setState(() => slot.quantity++),
            onDecrement: slot.quantity > 1
                ? () => setState(() => slot.quantity--)
                : null,
          ),
          IconButton(
            tooltip: context.l10n.delete,
            icon: Icon(Icons.delete_outline, color: colors.error),
            onPressed: _slots.length > 2
                ? () => setState(() => _slots.removeAt(index))
                : null,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final separate = _separateTotal;
    final price = _priceValue;
    final saving = price == null ? null : separate - price;

    // Mismo formato que el formulario de promociones: diálogo con
    // Cancelar / Guardar abajo
    // Atrás / deslizar / tocar fuera con cambios pregunta antes de descartar
    return DiscardChangesGuard(
      hasChanges: _hasChanges,
      child: AdaptiveFormScaffold(
        title: widget.combo == null
            ? context.l10n.comboNewTitle
            : context.l10n.comboEditTitle,
        dialogWidth: 520,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(
              widget.combo == null ? context.l10n.save : context.l10n.update,
            ),
          ),
        ],
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            autovalidateMode: _showErrors
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  // Igual que el nombre del producto: foco al crear
                  autofocus: widget.combo == null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: context.l10n.comboNameLabel,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.l10n.comboErrorName
                      : null,
                ),
                const SizedBox(height: AppSpacing.xl),
                SectionLabel(
                  context.l10n.comboSlotsSection,
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                for (var i = 0; i < _slots.length; i++) _buildSlot(i),
                if (_showErrors && _slotsError != null)
                  FormErrorAnchor(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: AppSpacing.md,
                        bottom: AppSpacing.xs,
                      ),
                      child: Text(
                        _slotsError!,
                        style: TextStyle(color: colors.error, fontSize: 12),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => setState(() => _slots.add(_SlotDraft())),
                    icon: const Icon(Icons.add),
                    label: Text(context.l10n.comboSlotAdd),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _price,
                  keyboardType: AppNumbers.decimalKeyboard,
                  inputFormatters: AppNumbers.decimalInputFormatters,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: context.l10n.comboPriceLabel,
                  ).withSymbol('€'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.l10n.required;
                    }
                    final price = AppNumbers.parseDecimal(value);
                    return price == null || price < 0
                        ? context.l10n.invalidNumber
                        : null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      const IconBadge(Icons.extension),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          context.l10n.comboSeparateTotal(
                            context.amount(separate),
                          ),
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      ),
                      if (saving != null && saving > 0)
                        Text(
                          // Con huecos por categoría depende del producto elegido
                          _slots.any((s) => s.categoryId != null)
                              ? context.l10n.comboSavingUpTo(
                                  context.amount(saving),
                                )
                              : context.l10n.comboSaving(
                                  context.amount(saving),
                                ),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
