import '../../../core/shared_widgets/app_side_rail.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../core/services/feedback_service.dart';
import '../../../core/shared_widgets/app_alerts.dart';
import '../../../core/shared_widgets/app_ui.dart';


// --- IMPORTS MODULARES ---
// Sales
import '../data/repositories/sale_repository_imp.dart';
import 'cart_session.dart';
import '../domain/insufficient_stock_exception.dart';
import '../domain/manual_line_discount.dart';
import '../domain/sale_catalog_filter.dart';
import '../domain/sale_from_cart_factory.dart';
import '../data/datasources/sale_local_datasource.dart';

// Inventory (Products)
import '../../inventory/domain/product_category.dart';
import '../../inventory/domain/product.dart';

// Packs
import '../../packs/domain/pack.dart';

// Promotions
import '../../promotions/domain/promotion.dart';
import '../../promotions/domain/combo.dart';
import '../../promotions/domain/combo_marks.dart';

// Widget Composition
import 'shown_tab_listener.dart';
import 'widgets/cart_items_list_widget.dart';
import 'widgets/payment_method_widgets.dart';
import '../../../core/shared_widgets/app_back_scope.dart';
import '../../../core/shared_widgets/coach_marks.dart';
import 'widgets/cash_change_sheet.dart';
import 'sales_catalog.dart';
import 'widgets/cart_item_previews.dart';
import 'widgets/confirm_cart_change.dart';
import 'widgets/sales_body.dart';
import 'widgets/sales_catalog_tabs.dart';
import 'widgets/sales_checkout_button.dart';
import 'widgets/sales_cart_total_summary.dart';
import 'widgets/sales_catalog_header.dart';
import 'widgets/cart_fly.dart';
import '../domain/payment_method.dart';
import '../domain/sale_cart.dart';

import '../../../core/shared_widgets/drawer_swipe.dart';

/// Caja: catálogo, carrito y cobro. Las reglas del carrito están en [SaleCart].
class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  /// Pestaña que ocupa más de media pantalla.
  int _shownTab = 0;

  /// Carrito desplegable (móvil): se recoge al ir a un producto.
  final _cartSheetController = DraggableScrollableController();

  /// Altura del carrito plegado (fracción); la calcula [SalesBody].
  double _cartMinSize = 0.12;
  int? _focusedProductId;
  int _focusRequest = 0;
  Timer? _focusTimer;

  final _saleRepository = SaleRepositoryImpl(SaleLocalDatasource());

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _productSearchController =
      TextEditingController();
  final TextEditingController _packSearchController = TextEditingController();

  List<Product> _products = [];
  List<Pack> _packs = [];

  /// Botón de escanear, para la guía de la caja (SALES-025).
  final _scanKey = GlobalKey();
  Map<int, Promotion> _promotionsMap = {};
  List<Combo> _combos = [];

  /// Letra de los combos de cada producto, la misma que en Ofertas.
  Map<int, List<ComboMark>> _comboMarks = {};

  /// Categorías del catálogo y filtro elegido (null = todas).
  List<ProductCategory> _categories = [];
  int? _categoryFilter;
  bool _isLoading = true;

  /// Falló la primera carga: se ve el error con «Reintentar» (CORE-032).
  bool _loadFailed = false;

  String _productSearchQuery = '';
  String _packSearchQuery = '';

  // Guía de la pantalla (mini tutorial): elementos que se iluminan
  final _tabsKey = GlobalKey();
  final _headerKey = GlobalKey();
  final _totalKey = GlobalKey();
  final _itemKey = GlobalKey();
  bool? _guideFor;

  /// Contenido, descuentos y total: las reglas viven en [SaleCart].
  final SaleCart _cart = SaleCart();

  // Método de pago del cliente (solo informativo). Vuelve a efectivo tras cada venta.
  // Vuelo al carrito (SALES-019): último toque, destino y bote del contador
  final GlobalKey _cartCountKey = GlobalKey();
  Offset? _lastPointer;
  final ValueNotifier<int> _cartBounce = ValueNotifier(0);

  PaymentMethod _selectedMethod = PaymentMethod.defaultMethod;

  /// Método elegido; si se ocultó en Ajustes mientras tanto, efectivo.
  PaymentMethod get _paymentMethod =>
      PaymentMethod.available.contains(_selectedMethod)
      ? _selectedMethod
      : PaymentMethod.defaultMethod;
  set _paymentMethod(PaymentMethod method) => _selectedMethod = method;

  /// Ya se recuperó el carrito de la sesión (hasta entonces no se guarda nada,
  /// para no pisarlo con el carrito vacío del primer build).
  bool _cartRestored = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    // La cabecera cambia al pasar la mitad del deslizamiento, sin esperar a
    // que la animación termine (SALES-020), con vibración breve (CORE-023)
    listenShownTab(_tabController, (tab) {
      if (!mounted) return;
      FeedbackService.select();
      setState(() => _shownTab = tab);
    });

    _loadData();
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    _cartBounce.dispose();
    _cartSheetController.dispose();
    _tabController.dispose();
    _productSearchController.dispose();
    _packSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // Sin indicador de carga al recargar: se conserva la posición del scroll
    // Nunca lanza: tras cobrar, un fallo aquí no puede parecer uno del cobro
    // Reintento tras un error: vuelve el indicador de carga
    if (_loadFailed) {
      setState(() {
        _loadFailed = false;
        _isLoading = true;
      });
    }
    final SalesCatalog catalog;
    try {
      catalog = await SalesCatalog.load();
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
      _products = catalog.products;
      _packs = catalog.packs;
      _promotionsMap = catalog.promotions;
      _combos = catalog.combos;
      _comboMarks = catalog.comboMarks;
      _categories = catalog.categories;
      if (!_categories.any((c) => c.id == _categoryFilter)) {
        _categoryFilter = null;
      }
      _remapCart();
      _isLoading = false;
      _loadFailed = false;
    });
    // Vacía o con elementos: al pasar de una a otra se mira de nuevo
    final hasItems = _products.isNotEmpty;
    if (_guideFor != hasItems) {
      _guideFor = hasItems;
      CoachGuide.showForContent(
        context,
        'sales',
        hasItems: hasItems,
        steps: _guideSteps,
        itemStep: _itemStep,
      );
    }
  }


  /// Paso del primer producto del catálogo.
  CoachStep _itemStep() =>
      CoachStep(target: _itemKey, text: context.l10n.coachSalesItem);

  /// Pasos de la guía: sin productos invita a crear el primero en Inventario.
  List<CoachStep> _guideSteps() {
    final l10n = context.l10n;
    if (_products.isEmpty) {
      return [
        CoachStep(
          target: _tabsKey,
          title: l10n.coachSalesEmptyTitle,
          text: l10n.coachSalesEmptyText,
        ),
      ];
    }
    return [
      CoachStep(target: _tabsKey, text: l10n.coachSalesTabs),
      CoachStep(target: _headerKey, text: l10n.coachSalesCatalog),
      _itemStep(),
      CoachStep(target: _totalKey, text: l10n.coachSalesTotal),
    ];
  }

  /// Pone el carrito al día con el catálogo recién cargado: la primera vez
  /// desde la sesión (volver a la caja tras abrir otra pantalla) y las
  /// siguientes desde el propio carrito.
  void _remapCart() {
    final session = _cartRestored ? null : CartSession.instance;
    _cart.loadCatalog(
      products: _products,
      packs: _packs,
      promotions: _promotionsMap,
      combos: _combos,
      productQuantities: session?.products,
      packQuantities: session?.packs,
      lineDiscounts: session?.lineDiscounts,
      adjustmentFactor: session?.adjustmentFactor,
    );
    if (session != null) _paymentMethod = session.paymentMethod;
    _cartRestored = true;
  }

  /// Guarda el carrito en la sesión (en memoria) para recuperarlo al volver.
  void _saveCartSession() {
    if (!_cartRestored) return;
    CartSession.instance
      ..products = _cart.productQuantities
      ..packs = _cart.packQuantities
      ..lineDiscounts = Map.of(_cart.lineDiscounts)
      ..adjustmentFactor = _cart.adjustmentFactor
      ..paymentMethod = _paymentMethod;
  }

  /// Pinta un cambio del carrito y avisa de lo que se ha llevado por delante:
  /// el total acordado o descuentos que ahora cubre una oferta.
  void _showCartChange(CartChange change) {
    setState(() {});
    if (change.agreedTotalDropped) {
      AppAlerts.showInfo(context, context.l10n.agreedTotalResetByChange);
    }
    for (final product in change.droppedDiscounts) {
      AppAlerts.showInfo(
        context,
        context.l10n.lineDiscountDroppedByPromo(product.name),
      );
    }
  }

  /// Respuesta común al intentar añadir algo: true si entró.
  bool _finishAdd(
    CartChange change, {
    required String noStockMessage,
    required VoidCallback feedback,
  }) {
    if (!change.applied) {
      FeedbackService.limit();
      AppAlerts.showError(context, noStockMessage, sound: AlertSound.none);
      return false;
    }
    feedback();
    _flyToCart();
    _showCartChange(change);
    return true;
  }

  /// Añade una unidad; false si no queda stock (SALES-002). [feedback] es la
  /// respuesta al toque (la del escáner es la de éxito, SALES-025).
  bool _addToCart(
    Product product, {
    VoidCallback feedback = FeedbackService.tap,
  }) {
    final change = _cart.addProduct(product);
    final added = _finishAdd(
      change,
      noStockMessage: context.l10n.noMoreProductStock,
      feedback: feedback,
    );
    if (change.lastUnit) {
      AppAlerts.showWarning(
        context,
        context.l10n.stockLastUnit(product.name),
        duration: const Duration(seconds: 2),
      );
    }
    return added;
  }

  /// Una ficha vuela del último toque al icono del carrito, que bota al
  /// llegar. Solo visual: la unidad ya se añadió (SALES-019).
  void _flyToCart() {
    final from = _lastPointer;
    final box = _cartCountKey.currentContext?.findRenderObject() as RenderBox?;
    final overlay = Overlay.maybeOf(context);
    if (from == null ||
        box == null ||
        !box.attached ||
        overlay == null ||
        MediaQuery.disableAnimationsOf(context)) {
      _cartBounce.value++;
      return;
    }
    flyToCart(
      overlay,
      from: from,
      to: box.localToGlobal(box.size.center(Offset.zero)),
      onArrive: () {
        if (mounted) _cartBounce.value++;
      },
    );
  }

  void _removeFromCart(Product product) =>
      _finishRemove(_cart.removeProduct(product), FeedbackService.tap);

  void _removeAllFromCart(Product product) => _finishRemove(
    _cart.removeProduct(product, all: true),
    FeedbackService.delete,
    message: context.l10n.productRemovedFromCart(product.name),
  );

  void _finishRemove(
    CartChange change,
    VoidCallback feedback, {
    String? message,
  }) {
    if (!change.applied) return;
    feedback();
    if (message != null) AppAlerts.showInfo(context, message);
    _showCartChange(change);
  }

  bool _addPackToCart(
    Pack pack, {
    VoidCallback feedback = FeedbackService.tap,
  }) => _finishAdd(
    _cart.addPack(pack),
    noStockMessage: context.l10n.noMorePackStock,
    feedback: feedback,
  );


  void _removePackFromCart(Pack pack) =>
      _finishRemove(_cart.removePack(pack), FeedbackService.tap);

  void _removeAllPackFromCart(Pack pack) => _finishRemove(
    _cart.removePack(pack, all: true),
    FeedbackService.delete,
    message: context.l10n.packRemovedFromCart(pack.name),
  );

  void _showProductPreview(Product product) {
    // Dentro del panel no vuela nada al carrito: solo bota el contador
    _lastPointer = null;
    showCartProductPreview(
      context,
      product,
      cart: _cart,
      actions: _productActions,
      // Funciones: una recarga con la ficha abierta cambia los mapas
      promotions: () => _promotionsMap,
      comboMarks: () => _comboMarks,
    );
  }

  void _showPackPreview(Pack pack) {
    _lastPointer = null;
    showCartPackPreview(context, pack, cart: _cart, actions: _packActions);
  }

  Widget _buildCartTotalSummary({required double fontSize}) {
    return KeyedSubtree(
      key: _totalKey,
      child: SalesCartTotalSummary(
        // Base SIN descuentos: al fijar un total acordado se borran
        baseTotal: _cart.baseTotal,
        total: _cart.total,
        itemCount: _cart.itemCount,
        fontSize: fontSize,
        hasAdjustment: _cart.hasAdjustment,
        savings: _cart.pricing.discountTotal,
        onTotalAdjusted: _applyAgreedTotal,
        onReset: () => setState(_cart.clearAgreedTotal),
      ),
    );
  }

  /// Fija el total acordado. Si hay descuentos de línea, se pide quitarlos
  /// primero (el factor se calcula sobre el total SIN descuentos).
  Future<void> _applyAgreedTotal(double agreedTotal) async {
    if (_cart.baseTotal <= 0) return;
    final applied = _cart.pricing.appliedDiscounts;
    if (applied.isNotEmpty) {
      final ok = await confirmCartChange(
        context,
        title: context.l10n.lineDiscountClearTitle,
        body: context.l10n.lineDiscountClearBody(
          applied.length,
          context.amount(_cart.pricing.discountTotal),
        ),
        confirmLabel: context.l10n.lineDiscountClearConfirm,
      );
      if (!ok || !mounted) return;
    }
    setState(() => _cart.setAgreedTotal(agreedTotal));
  }

  /// Aplica (o quita, si [discount] es null) el descuento manual de una línea.
  /// Si había un total acordado, se pide quitarlo antes.
  Future<void> _setLineDiscount(
    Product product,
    ManualLineDiscount? discount,
  ) async {
    final id = product.id;
    if (id == null) return;
    if (discount == null) {
      setState(() => _cart.setLineDiscount(id, null));
      return;
    }
    if (_cart.hasAdjustment) {
      final ok = await confirmCartChange(
        context,
        title: context.l10n.agreedTotalClearTitle,
        body: context.l10n.agreedTotalClearBody,
        confirmLabel: context.l10n.agreedTotalClearConfirm,
      );
      if (!ok || !mounted) return;
    }
    setState(() => _cart.setLineDiscount(id, discount));
  }

  /// Lleva al producto en el catálogo (desde el aviso de combo a medias):
  /// pestaña Productos, sin búsqueda que lo oculte, carrito recogido, scroll
  /// hasta él y resaltado unos segundos.
  void _locateProduct(Product product) {
    final hidden = !SaleCatalogFilter.filterProducts(
      _products,
      _productSearchQuery,
      categoryId: _categoryFilter,
    ).any((p) => p.id == product.id);
    setState(() {
      if (hidden) {
        _productSearchController.clear();
        _productSearchQuery = '';
        _categoryFilter = null;
      }
      _focusedProductId = product.id;
      _focusRequest++;
    });
    if (_tabController.index != 0) _tabController.animateTo(0);
    _collapseCart();
    _focusTimer?.cancel();
    _focusTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _focusedProductId = null);
    });
  }

  /// Recoge el carrito desplegable; false si ya estaba recogido (CORE-025).
  bool _collapseCart() {
    if (!_cartSheetController.isAttached ||
        _cartSheetController.size <= _cartMinSize + 0.01) {
      return false;
    }
    _cartSheetController.animateTo(
      _cartMinSize,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
    return true;
  }

  Widget _buildCartItems() => CartItemsListWidget(
    cart: _cart.products,
    catalog: _products,
    onAddToCart: _addToCart,
    onLocateProduct: _locateProduct,
    onShowProduct: _showProductPreview,
    onShowPack: _showPackPreview,
    cartPacks: _cart.packs,
    promotionsMap: _promotionsMap,
    pricing: _cart.pricing,
    onRemoveFromCart: _removeFromCart,
    onRemoveAllFromCart: _removeAllFromCart,
    onRemovePackFromCart: _removePackFromCart,
    onRemoveAllPackFromCart: _removeAllPackFromCart,
    lineDiscounts: _cart.lineDiscounts,
    onLineDiscountChanged: _setLineDiscount,
  );

  Widget _buildPaymentMethodSelector() => PaymentMethodSelector(
    selected: _paymentMethod,
    onChanged: (method) => setState(() => _paymentMethod = method),
  );

  /// Evita que un doble toque en "Cobrar" registre la venta dos veces.
  bool _processing = false;

  Future<void> _processSale() async {
    if (_processing || _cart.isEmpty) return;
    setState(() => _processing = true);
    try {
      await _registerSale();
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _registerSale() async {
    final sale = SaleFromCartFactory.create(
      date: DateTime.now(),
      products: _cart.products,
      packs: _cart.packs,
      promotions: _promotionsMap,
      combos: _combos,
      paymentMethod: _paymentMethod,
      adjustmentFactor: _cart.adjustmentFactor,
      lineDiscounts: _cart.lineDiscounts,
    );

    final int saleId;
    try {
      saleId = await _saleRepository.processSale(sale);
    } on InsufficientStockException catch (e) {
      // Otro cambio (sync, copia restaurada…) bajó el stock: se recarga el
      // catálogo para que el carrito se corrija con las existencias reales
      if (mounted) {
        AppAlerts.showError(context, context.l10n.saleStockChanged(e.name));
        await _loadData();
      }
      return;
    } catch (e, stack) {
      // La transacción se deshace entera: el carrito se conserva
      reportLoadError(e, stack);
      if (mounted) AppAlerts.showError(context, context.l10n.saleFailed);
      return;
    }
    final method = _paymentMethod;
    // Venta hecha: check con rebote, vibración y sonido (SALES-018)
    FeedbackService.success();
    if (mounted) SuccessBurst.show(context);

    setState(() {
      _cart.clear();
      _paymentMethod = PaymentMethod.defaultMethod;
    });

    await _loadData();

    if (!mounted) return;
    AppAlerts.showSuccess(
      context,
      context.l10n.saleRegistered(
        saleId.toString(),
        context.amount(sale.totalAmount),
        method.label(context),
      ),
      // Ya sonó la venta (FeedbackService.success)
      sound: AlertSound.none,
    );
    // Carrito plegado: el catálogo queda listo para la siguiente venta
    _collapseCart();
  }

  /// Buscador y, en Productos, chips de categoría.
  Widget _buildCatalogHeader() {
    return KeyedSubtree(
      key: _headerKey,
      child: SalesCatalogHeader(
        isProductTab: _shownTab == 0,
        productSearchController: _productSearchController,
        packSearchController: _packSearchController,
        productSearchQuery: _productSearchQuery,
        packSearchQuery: _packSearchQuery,
        categories: _categories,
        categoryFilter: _categoryFilter,
        onProductSearchChanged: (value) =>
            setState(() => _productSearchQuery = value),
        onPackSearchChanged: (value) =>
            setState(() => _packSearchQuery = value),
        onCategoryChanged: (categoryId) {
          if (categoryId != _categoryFilter) FeedbackService.select();
          setState(() => _categoryFilter = categoryId);
        },
        scanKey: _scanKey,
      ),
    );
  }

  Widget _buildCheckoutButton({required bool large, bool compact = false}) =>
      SalesCheckoutButton(
        isEmpty: _cart.isEmpty,
        total: _cart.total,
        paymentMethod: _paymentMethod,
        processing: _processing,
        onCheckout: _processSale,
        onCashChange: _openCashChange,
        large: large,
        compact: compact,
      );

  /// Calculadora de vueltas; si se pulsa COBRAR dentro, cobra directamente.
  Future<void> _openCashChange() async {
    final checkout = await showCashChangeSheet(context, total: _cart.total);
    if (checkout && mounted) await _processSale();
  }

  late final _productActions = SaleItemActions<Product>(
    add: _addToCart,
    remove: _removeFromCart,
    removeAll: _removeAllFromCart,
    preview: _showProductPreview,
  );

  late final _packActions = SaleItemActions<Pack>(
    add: _addPackToCart,
    remove: _removePackFromCart,
    removeAll: _removeAllPackFromCart,
    preview: _showPackPreview,
  );

  /// Catálogo ya filtrado. [width]: el ancho real que ocupa.
  Widget _buildCatalogTabs({
    required double width,
    required int minColumns,
    required double bottomPadding,
  }) => SalesCatalogTabs(
    controller: _tabController,
    products: SaleCatalogFilter.filterProducts(
      _products,
      _productSearchQuery,
      categoryId: _categoryFilter,
    ),
    packs: SaleCatalogFilter.filterPacks(_packs, _packSearchQuery),
    catalogHasNoProducts: _products.isEmpty,
    catalogHasNoPacks: _packs.isEmpty,
    cart: _cart,
    comboMarks: _comboMarks,
    focusedProductId: _focusedProductId,
    focusRequest: _focusRequest,
    firstItemKey: _itemKey,
    productActions: _productActions,
    packActions: _packActions,
    crossAxisCount: SalesCatalogTabs.columnsFor(width, min: minColumns),
    bottomPadding: bottomPadding,
  );

  @override
  Widget build(BuildContext context) {
    final bool shortScreen = MediaQuery.sizeOf(context).height < 500;

    // El carrito vive en memoria (CartSession): se recupera al volver a la caja
    _saveCartSession();
    return AppBackScope(
      onBack: _collapseCart,
      child: DrawerSwipe(
        scaffoldKey: _scaffoldKey,
        canOpen: () => _tabController.index == 0,
        // Recuerda el último toque: origen del vuelo al carrito
        child: Listener(
          onPointerDown: (event) => _lastPointer = event.position,
          child: Scaffold(
            key: _scaffoldKey,
            drawerEnableOpenDragGesture: _tabController.index == 0,
            appBar: AppBar(
              title: Text(context.l10n.salesTitle),
              actions: [
                if (!_loadFailed)
                  HelpButton(
                    onPressed: () =>
                        CoachGuide.replay(context, 'sales', _guideSteps),
                  ),
              ],
              // Mismas pestañas que Ofertas o Documentos; siguen al
              // deslizamiento del catálogo (la vibración la pone el listener)
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(56),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: AppTabs<int>(
                    key: _tabsKey,
                    // En pantallas bajas (móvil en horizontal) sin icono:
                    // deja más alto al catálogo y al carrito
                    showIcons: !shortScreen,
                    tabs: [
                      AppTab(
                        0,
                        context.l10n.salesProductsTab,
                        Icons.inventory_2_outlined,
                      ),
                      AppTab(
                        1,
                        context.l10n.salesPacksTab,
                        Icons.card_giftcard_outlined,
                      ),
                    ],
                    selected: _shownTab,
                    onChanged: _tabController.animateTo,
                  ),
                ),
              ),
            ),
            drawer: appDrawer(context),
            body: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _loadFailed
                ? LoadErrorState(onRetry: _loadData)
                : SalesBody(
                    cart: _cart,
                    header: _buildCatalogHeader(),
                    catalog: _buildCatalogTabs,
                    totalSummary: _buildCartTotalSummary(fontSize: 22),
                    cartItems: _buildCartItems(),
                    paymentMethodSelector: _buildPaymentMethodSelector(),
                    checkoutButton: _buildCheckoutButton,
                    cartSheetController: _cartSheetController,
                    onCartMinSize: (size) => _cartMinSize = size,
                    itemCountKey: _cartCountKey,
                    itemCountBounce: _cartBounce,
                  ),
          ),
        ),
      ),
    );
  }
}
