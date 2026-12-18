import '../../../core/shared_widgets/app_side_rail.dart';
import '../../../core/shared_widgets/coach_marks.dart';
import '../../../core/shared_widgets/adaptive_card_list.dart';
import '../../inventory/presentation/widgets/product_picker_sheet.dart';
import '../../../core/shared_widgets/adaptive_form.dart';
import 'widgets/offer_card.dart';
import '../../inventory/presentation/widgets/category_picker.dart';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/shared_widgets/kebab_menu_button.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/shared_widgets/app_ui.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../core/shared_widgets/app_alerts.dart'; // 💡 Sistema de alertas en cola
import '../../../core/shared_widgets/name_picker_sheet.dart';

import '../data/repositories/promotion_repository_impl.dart';
import '../domain/promotion.dart';
import '../data/datasources/promotion_local_datasource.dart';
import '../../inventory/data/datasources/product_local_datasource.dart';
import '../../inventory/data/repositories/product_repository_impl.dart';
import '../../inventory/data/datasources/category_local_datasource.dart';
import '../../inventory/data/repositories/category_repository_impl.dart';
import '../../inventory/domain/product_category.dart';
import '../../inventory/domain/product.dart';
import '../data/datasources/combo_local_datasource.dart';
import '../data/repositories/combo_repository_impl.dart';
import '../domain/combo.dart';
import '../domain/combo_marks.dart';
import 'combo_form_screen.dart';
import 'promotion_form_dialog.dart';
import '../../../core/services/feedback_service.dart';

import 'package:keepinventory/core/shared_widgets/list_motion.dart';
import 'package:keepinventory/core/shared_widgets/app_dialogs.dart';
import 'package:keepinventory/core/shared_widgets/pull_to_close.dart';

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  // Entrada en cascada y salida al borrar (CORE-023)
  final _promoMotion = ListMotion();
  final _comboMotion = ListMotion();

  final _repository = PromotionRepositoryImpl(PromotionLocalDatasource());
  final _comboRepository = ComboRepositoryImpl(ComboLocalDatasource());
  final _productRepository = ProductRepositoryImpl(ProductLocalDatasource());

  // Llave y variables para el gesto global de deslizamiento
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  double? _startX;
  double? _startY;

  List<Promotion> _promotions = [];
  bool _isLoading = true;

  /// Falló la primera carga: se ve el error con «Reintentar» (CORE-032).
  bool _loadFailed = false;
  String _searchQuery = ''; // 💡 Variable para el buscador

  /// 0 = promociones, 1 = combos.
  int _tab = 0;
  List<Combo> _combos = [];
  List<Product> _products = [];
  List<ProductCategory> _categories = [];

  // Guía de la pantalla (mini tutorial): elementos que se iluminan
  final _targetKey = GlobalKey();
  final _itemKey = GlobalKey();
  bool? _guideFor;

  /// Pasos de la guía: sin datos invita a crear el primero.
  List<CoachStep> _guideSteps() {
    final l10n = context.l10n;
    return [
      CoachStep(
        target: _targetKey,
        title: (_promotions.isEmpty && _combos.isEmpty)
            ? l10n.coachPromosEmptyTitle
            : null,
        text: (_promotions.isEmpty && _combos.isEmpty)
            ? l10n.coachPromosEmptyText
            : l10n.coachPromosAdd,
      ),
      if (_promotions.isNotEmpty || _combos.isNotEmpty) _itemStep(),
    ];
  }

  /// Paso de la primera oferta de la lista.
  CoachStep _itemStep() =>
      CoachStep(target: _itemKey, text: context.l10n.coachPromosItem);

  @override
  void initState() {
    super.initState();
    _loadPromotions();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPromotions() async {
    // Sin indicador de carga al recargar: se conserva la posición del scroll
    // Reintento tras un error: vuelve el indicador de carga
    if (_loadFailed) {
      setState(() {
        _loadFailed = false;
        _isLoading = true;
      });
    }
    final List<Promotion> promotions;
    final List<Combo> combos;
    final List<Product> products;
    final List<ProductCategory> categories;
    try {
      promotions = await _repository.getPromotions();
      combos = await _comboRepository.getCombos();
      products = await _productRepository.getProducts();
      categories = await CategoryRepositoryImpl(CategoryLocalDatasource())
          .getCategories();
    } catch (e, stack) {
      reportLoadError(e, stack);
      if (!mounted) return;
      if (_isLoading) {
        setState(() {
          _isLoading = false;
          _loadFailed = true;
        });
      } else {
        // Ya había datos: se conservan y solo se avisa (CORE-032)
        AppAlerts.showError(context, context.l10n.loadErrorReload);
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _promotions = promotions;
      _combos = combos;
      _products = products;
      _categories = categories;
      _isLoading = false;
      _loadFailed = false;
    });
    // Vacía o con elementos: al pasar de una a otra se mira de nuevo
    final hasItems = _promotions.isNotEmpty || _combos.isNotEmpty;
    if (_guideFor != hasItems) {
      _guideFor = hasItems;
      CoachGuide.showForContent(
        context,
        'promos',
        hasItems: hasItems,
        steps: _guideSteps,
        itemStep: _itemStep,
      );
    }
  }

  // --- Combos ---

  Future<void> _openComboForm({Combo? combo, GlobalKey? origin}) async {
    final saved = await AdaptiveForm.show<bool>(
      context,
      origin: origin,
      builder: (_) => ComboFormScreen(
        combo: combo,
        products: _products,
        otherCombos: _combos.where((c) => c.id != combo?.id).toList(),
        categories: _categories,
      ),
    );
    if (saved == true) _loadPromotions();
  }

  // El diálogo se cierra al responder y luego se borra (sin doble borrado)
  Future<void> _confirmDeleteCombo(Combo combo) async {
    final l10n = context.l10n;
    final ok = await confirmDeleteDialog(
      context,
      title: l10n.comboDeleteTitle,
      message: l10n.comboDeleteConfirm(combo.name),
      cancelLabel: l10n.cancel,
      deleteLabel: l10n.delete,
    );
    if (!ok || !mounted) return;
    await _comboMotion.leave(context, [combo.id!]);
    await _comboRepository.deleteCombo(combo.id!);
    FeedbackService.delete();
    if (!mounted) return;
    _loadPromotions();
    AppAlerts.showWarning(context, l10n.comboDeleted);
  }

  Widget _buildComboList() {
    final byId = {for (final p in _products) p.id: p};
    final combos = _combos
        .where((c) => c.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
    if (combos.isEmpty) {
      return EmptyState(
        icon: Icons.extension_outlined,
        title: _combos.isEmpty
            ? context.l10n.combosEmpty
            : context.l10n.promotionsNotFound,
      );
    }
    final marks = comboMarks(_combos);
    _comboMotion.sync([for (final c in combos) ?c.id]);
    return AdaptiveCardList(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: combos.length,
      itemBuilder: (context, index) {
        final combo = combos[index];
        final separate = combo.separatePrice((id) => byId[id]?.price ?? 0);
        final saving = separate - combo.price;
        final slots = combo.slots
            .map((s) {
              final label = s.isCategory
                  ? context.l10n.comboSlotAnyOf(s.name)
                  : s.name;
              return s.quantity > 1 ? '${s.quantity} × $label' : label;
            })
            .join(' + ');
        final card = OfferCard(
          icon: Icons.extension,
          mark: marks[combo.id]?.letter,
          title: combo.name,
          lines: ['$slots · ${context.money(combo.price)}'],
          // Con huecos por categoría el ahorro depende del producto elegido
          highlight: saving > 0
              ? (combo.slots.any((s) => s.isCategory)
                    ? context.l10n.comboSavingUpTo(context.amount(saving))
                    : context.l10n.comboSaving(context.amount(saving)))
              : null,
          onTap: () => _openComboForm(combo: combo),
          actions: [
            KebabAction(
              icon: Icons.edit_outlined,
              label: context.l10n.edit,
              onTap: () => _openComboForm(combo: combo),
            ),
            KebabAction(
              icon: Icons.delete_outline,
              label: context.l10n.delete,
              destructive: true,
              onTap: () => _confirmDeleteCombo(combo),
            ),
          ],
        );
        return combo.id == null
            ? card
            : _comboMotion.item(id: combo.id!, index: index, child: card);
      },
    );
  }

  /// Tras crear una promoción: ¿a qué productos se aplica?
  Future<void> _askWhereToApply(Promotion promo) async {
    final l10n = context.l10n;
    final choice = await showAppSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l10n.promotionAssignTitle(promo.name),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.category_outlined),
              title: Text(l10n.promotionAssignCategory),
              onTap: () => Navigator.pop(context, 'category'),
            ),
            ListTile(
              leading: const Icon(Icons.checklist),
              title: Text(l10n.promotionAssignProducts),
              onTap: () => Navigator.pop(context, 'products'),
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(l10n.promotionAssignLater),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'category') await _applyToCategory(promo);
    if (choice == 'products') await _chooseProducts(promo);
  }

  /// Marca con casillas los productos que llevan la promoción (los que se
  /// desmarcan se quedan sin promoción).
  Future<void> _chooseProducts(Promotion promo) async {
    final initial = {
      for (final p in _products)
        if (p.promotionId == promo.id) p.id!,
    };
    final selected = await showProductMultiPicker(
      context,
      products: _products,
      initiallySelected: initial,
      title: context.l10n.promotionAssignTitle(promo.name),
    );
    if (selected == null || !mounted) return;
    for (final id in selected.difference(initial)) {
      await _productRepository.updateFields(id, promotionId: promo.id);
    }
    for (final id in initial.difference(selected)) {
      await _productRepository.updateFields(id, clearPromotion: true);
    }
    if (!mounted) return;
    AppAlerts.showSuccess(
      context,
      context.l10n.promotionAppliedToProducts(selected.length),
    );
    _loadPromotions();
  }

  /// Pone la promoción a todos los productos de una categoría (una vez;
  /// después cada producto se puede cambiar por separado).
  Future<void> _applyToCategory(Promotion promo) async {
    final pick = await pickCategory(
      context,
      title: context.l10n.categoryChooseTitle,
    );
    final category = pick?.category;
    if (category == null || !mounted) return;
    final count = _products.where((p) => p.categoryId == category.id).length;
    final l10n = context.l10n;
    final ok = await showAppDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.promotionApplyConfirmTitle),
        content: Text(
          l10n.promotionApplyConfirm(count, promo.name, category.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.apply),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final changed = await _productRepository.setPromotionForCategory(
      category.id,
      promo.id!,
    );
    if (!mounted) return;
    AppAlerts.showSuccess(
      context,
      l10n.promotionAppliedToCategory(changed, category.name),
    );
    _loadPromotions();
  }

  void _showPromotionFormDialog({
    Promotion? promotionToEdit,
    GlobalKey? origin,
  }) {
    final isEditing = promotionToEdit != null;
    AdaptiveForm.show(
      context,
      origin: origin,
      builder: (dialogContext) => PromotionFormDialog(
        promotion: promotionToEdit,
        onSave: (promotion) async {
          Promotion saved = promotion;
          if (isEditing) {
            await _repository.updatePromotion(promotion);
          } else {
            final id = await _repository.insertPromotion(promotion);
            saved = Promotion(
              id: id,
              name: promotion.name,
              type: promotion.type,
              threshold: promotion.threshold,
              discountValue: promotion.discountValue,
            );
          }
          if (!mounted) return;
          _loadPromotions();
          // Recién creada: no se aplica a nada hasta asignarla
          if (!isEditing) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _askWhereToApply(saved),
            );
          }
          AppAlerts.showSuccess(
            context,
            isEditing
                ? context.l10n.promotionUpdatedSuccess
                : context.l10n.promotionCreated,
          );
        },
      ),
    );
  }

  // --- DIÁLOGO DE CONFIRMACIÓN DE BORRADO ---
  Future<void> _confirmDelete(Promotion promotion) async {
    final l10n = context.l10n;
    final ok = await confirmDeleteDialog(
      context,
      title: l10n.deletePromotionTitle,
      message: l10n.confirmDeletePromotion(promotion.name),
      cancelLabel: l10n.cancel,
      deleteLabel: l10n.delete,
    );
    if (!ok || !mounted) return;
    await _promoMotion.leave(context, [promotion.id!]);
    await _repository.deletePromotion(promotion.id!);
    FeedbackService.delete();
    if (!mounted) return;
    _loadPromotions();
    AppAlerts.showWarning(context, l10n.promotionDeleted);
  }

  @override
  Widget build(BuildContext context) {
    // 💡 Filtrado instantáneo por texto
    final filteredPromotions = _promotions.where((promo) {
      return promo.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Listener(
      onPointerDown: (event) {
        _startX = event.position.dx;
        _startY = event.position.dy;
      },
      onPointerMove: (event) {
        if (_startX == null || _startY == null) return;
        final dx = event.position.dx - _startX!;
        final dy = event.position.dy - _startY!;

        // Gesto horizontal hacia la derecha de más de 50px sin desviación vertical excesiva
        if (!CoachMarks.isShowing && dx > 50 && dy.abs() < 30) {
          _startX = null;
          _startY = null;
          _scaffoldKey.currentState?.openDrawer();
        }
      },
      onPointerUp: (_) {
        _startX = null;
        _startY = null;
      },
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(context.l10n.navPromotions),
          actions: [
            if (!_loadFailed)
              HelpButton(
                onPressed: () =>
                    CoachGuide.replay(context, 'promos', _guideSteps),
              ),
          ],
        ),
        drawer: appDrawer(context),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
            ? LoadErrorState(onRetry: _loadPromotions)
            : Column(
                children: [
                  // --- 💡 BARRA DE BÚSQUEDA ---
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: context.l10n.searchPromotion,
                        prefixIcon: const Icon(Icons.search, size: 20),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: context.l10n.clearSearchTooltip,
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        fillColor: Theme.of(context).cardColor,
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<int>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment(
                            value: 0,
                            icon: const Icon(Icons.local_offer_outlined),
                            label: Text(context.l10n.promotionsTab),
                          ),
                          ButtonSegment(
                            value: 1,
                            icon: const Icon(Icons.extension_outlined),
                            label: Text(context.l10n.combosTab),
                          ),
                        ],
                        selected: {_tab},
                        onSelectionChanged: (v) {
                          FeedbackService.select();
                          setState(() => _tab = v.first);
                        },
                      ),
                    ),
                  ),

                  // --- LISTADO DE PROMOCIONES ---
                  if (_tab == 1)
                    Expanded(child: _buildComboList())
                  else
                    Expanded(
                      child: filteredPromotions.isEmpty
                          ? EmptyState(
                              icon: Icons.local_offer_outlined,
                              title: _promotions.isEmpty
                                  ? context.l10n.promotionsEmpty
                                  : context.l10n.promotionsNotFound,
                            )
                          : AdaptiveCardList(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                16,
                                16,
                                96,
                              ),
                              itemCount: filteredPromotions.length,
                              itemBuilder: (context, index) {
                                final promo = filteredPromotions[index];
                                final isBundle =
                                    promo.type == 'bundle_fixed_price';

                                final count = _products
                                    .where((p) => p.promotionId == promo.id)
                                    .length;
                                final card = OfferCard(
                                  icon: isBundle ? Icons.layers : Icons.percent,
                                  iconColor: AppColors.warning,
                                  title: promo.name,
                                  lines: [
                                    isBundle
                                        ? context.l10n.promotionBundleSummary(
                                            promo.threshold.toString(),
                                            context.amount(promo.discountValue),
                                          )
                                        : context.l10n.promotionPercentSummary(
                                            context.percent(
                                              promo.discountValue,
                                              maxDecimals: 2,
                                            ),
                                            promo.threshold.toString(),
                                          ),
                                    context.l10n.promotionProductsCount(count),
                                  ],
                                  onTap: () => _showPromotionFormDialog(
                                    promotionToEdit: promo,
                                  ),
                                  actions: [
                                    KebabAction(
                                      icon: Icons.edit_outlined,
                                      label: context.l10n.edit,
                                      onTap: () => _showPromotionFormDialog(
                                        promotionToEdit: promo,
                                      ),
                                    ),
                                    KebabAction(
                                      icon: Icons.checklist,
                                      label:
                                          context.l10n.promotionAssignProducts,
                                      onTap: () => _chooseProducts(promo),
                                    ),
                                    KebabAction(
                                      icon: Icons.category_outlined,
                                      label:
                                          context.l10n.promotionApplyToCategory,
                                      onTap: () => _applyToCategory(promo),
                                    ),
                                    KebabAction(
                                      icon: Icons.delete_outline,
                                      label: context.l10n.delete,
                                      destructive: true,
                                      onTap: () => _confirmDelete(promo),
                                    ),
                                  ],
                                );
                                _promoMotion.sync([
                                  for (final p in filteredPromotions) ?p.id,
                                ]);
                                final keyed = index == 0
                                    ? KeyedSubtree(key: _itemKey, child: card)
                                    : card;
                                return promo.id == null
                                    ? keyed
                                    : _promoMotion.item(
                                        id: promo.id!,
                                        index: index,
                                        child: keyed,
                                      );
                              },
                            ),
                    ),
                ],
              ),
        floatingActionButton: _loadFailed
            ? null
            : FloatingActionButton(
                key: _targetKey,
                // Sin texto visible: TalkBack lee el tooltip de la pestaña actual
                tooltip: _tab == 1
                    ? context.l10n.comboNewTitle
                    : context.l10n.promotionFormNewTitle,
                onPressed: () => _tab == 1
                    ? _openComboForm(origin: _targetKey)
                    : _showPromotionFormDialog(origin: _targetKey),
                child: const Icon(Icons.add),
              ),
      ),
    );
  }
}
