import '../../../core/shared_widgets/app_side_rail.dart';
import '../../inventory/domain/barcode_generator.dart';
import '../../../core/shared_widgets/adaptive_form.dart';

import 'package:flutter/material.dart';

import '../../../core/shared_widgets/adaptive_card_list.dart';

import '../../../core/shared_widgets/coach_marks.dart';

import '../../../core/shared_widgets/app_ui.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../core/shared_widgets/app_alerts.dart';
import '../../../core/shared_widgets/name_picker_sheet.dart';

// Imports de la feature PACKS
import '../../inventory/data/repositories/product_repository_impl.dart';

import '../data/repositories/pack_repository_impl.dart';
import '../domain/pack.dart';
import '../data/datasources/pack_local_datasource.dart';

// Imports de la feature INVENTORY
import '../../inventory/domain/product.dart';
import '../../inventory/data/datasources/product_local_datasource.dart';

// Widget Composition
import 'widgets/pack_form_dialog.dart';
import 'widgets/pack_list_item.dart';
import '../../../core/services/feedback_service.dart';

import 'package:keepinventory/core/shared_widgets/list_motion.dart';

class PacksScreen extends StatefulWidget {
  const PacksScreen({super.key});

  @override
  State<PacksScreen> createState() => _PacksScreenState();
}

class _PacksScreenState extends State<PacksScreen> {
  // Instanciamos los repositorios necesarios
  final _packRepository = PackRepositoryImpl(PackLocalDatasource());

  // Entrada en cascada y salida al borrar (CORE-023)
  final _motion = ListMotion();
  final _productRepository = ProductRepositoryImpl(ProductLocalDatasource());

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  double? _startX;
  double? _startY;

  List<Pack> _packs = [];
  List<Product> _availableProducts = [];
  bool _isLoading = true;

  /// Falló la primera carga: se ve el error con «Reintentar» (CORE-032).
  bool _loadFailed = false;

  // 💡 Variable para el texto de búsqueda
  String _searchQuery = '';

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
        title: _packs.isEmpty ? l10n.coachPacksEmptyTitle : null,
        text: _packs.isEmpty ? l10n.coachPacksEmptyText : l10n.coachPacksAdd,
      ),
      if (_packs.isNotEmpty) _itemStep(),
    ];
  }

  /// Paso del primer pack de la lista.
  CoachStep _itemStep() =>
      CoachStep(target: _itemKey, text: context.l10n.coachPacksItem);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    // Sin indicador de carga al recargar: se conserva la posición del scroll
    // Reintento tras un error: vuelve el indicador de carga
    if (_loadFailed) {
      setState(() {
        _loadFailed = false;
        _isLoading = true;
      });
    }
    final List<Pack> packs;
    final List<Product> products;
    try {
      packs = await _packRepository.getPacks();
      products = await _productRepository.getProducts();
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
      _packs = packs;
      _availableProducts = products;
      _isLoading = false;
      _loadFailed = false;
    });
    // Vacía o con elementos: al pasar de una a otra se mira de nuevo
    final hasItems = _packs.isNotEmpty;
    if (_guideFor != hasItems) {
      _guideFor = hasItems;
      CoachGuide.showForContent(
        context,
        'packs',
        hasItems: hasItems,
        steps: _guideSteps,
        itemStep: _itemStep,
      );
    }
  }

  // --- AJUSTE RÁPIDO DE UNIDADES (+1 / -1) DIRECTO EN LA TARJETA ---
  Future<void> _quickAdjustStock(Pack pack, int delta) async {
    if (delta < 0) {
      if (pack.units <= 0) return;

      final updatedPack = Pack(
        id: pack.id,
        name: pack.name,
        price: pack.price,
        units: pack.units - 1,
        imagePath: pack.imagePath,
        imageBytes: pack.imageBytes,
        items: pack.items,
        barcode: pack.barcode,
      );

      await _packRepository.updatePack(pack, updatedPack);
      await _loadData();

      if (mounted) {
        AppAlerts.showInfo(context, context.l10n.packDismantled(pack.name));
      }
    } else if (delta > 0) {
      for (var item in pack.items) {
        Product? productInStock;
        try {
          productInStock = _availableProducts.firstWhere(
            (p) => p.id == item.productId,
          );
        } catch (_) {}

        if (productInStock == null || productInStock.units < item.quantity) {
          final missingQty = item.quantity - (productInStock?.units ?? 0);
          if (mounted) {
            AppAlerts.showError(
              context,
              context.l10n.packStockMissing(
                item.productName ?? context.l10n.unknownDeleted,
                missingQty.toString(),
              ),
            );
          }
          return;
        }
      }

      final updatedPack = Pack(
        id: pack.id,
        name: pack.name,
        price: pack.price,
        units: pack.units + 1,
        imagePath: pack.imagePath,
        imageBytes: pack.imageBytes,
        items: pack.items,
        barcode: pack.barcode,
      );

      await _packRepository.updatePack(pack, updatedPack);
      await _loadData();

      if (mounted) {
        AppAlerts.showSuccess(context, context.l10n.packAssembled(pack.name));
      }
    }
  }

  // --- DIÁLOGO DE CREACIÓN / EDICIÓN ---
  void _showPackDialog({Pack? existingPack, GlobalKey? origin}) async {
    if (_availableProducts.isEmpty) {
      if (mounted) {
        AppAlerts.showWarning(context, context.l10n.packNeedProducts);
      }
      return;
    }

    if (!mounted) return;

    AdaptiveForm.show(
      context,
      origin: origin,
      builder: (context) => PackFormDialog(
        existingPack: existingPack,
        availableProducts: _availableProducts,
        onSave: (newPack) async {
          if (existingPack == null) {
            await _packRepository.createPack(newPack);
          } else {
            await _packRepository.updatePack(existingPack, newPack);
          }

          if (context.mounted) {
            Navigator.pop(context);
            _loadData();
            AppAlerts.showSuccess(
              context,
              existingPack == null
                  ? context.l10n.packCreated
                  : context.l10n.packModified,
            );
          }
        },
      ),
    );
  }

  // El diálogo se cierra al responder y luego se borra: un doble toque en
  // "Eliminar" no puede borrar dos veces ni cerrar también la pantalla
  Future<void> _confirmDelete(Pack pack) async {
    final l10n = context.l10n;
    final ok = await confirmDeleteDialog(
      context,
      title: l10n.deletePackTitle,
      message: l10n.confirmDeletePack(pack.name, pack.units),
      cancelLabel: l10n.cancel,
      deleteLabel: l10n.delete,
    );
    if (!ok || !mounted) return;
    if (pack.id != null) await _motion.leave(context, [pack.id!]);
    await _packRepository.deletePack(pack);
    FeedbackService.delete();
    if (!mounted) return;
    _loadData();
    AppAlerts.showWarning(context, l10n.packDeleted);
  }

  @override
  Widget build(BuildContext context) {
    // 💡 Lógica de filtrado inteligente: Busca por nombre del pack O por nombre de sus componentes internos
    final filteredPacks = _packs.where((pack) {
      final query = _searchQuery.toLowerCase();

      // 1. ¿El pack coincide por su propio nombre?
      final matchesPackName = pack.name.toLowerCase().contains(query);

      // 2. ¿Algún producto dentro del pack coincide con la búsqueda?
      final matchesItemName = pack.items.any(
        (item) => (item.productName ?? '').toLowerCase().contains(query),
      );

      return matchesPackName ||
          matchesItemName ||
          ItemBarcode.sameCode(pack.barcode, _searchQuery);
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
          title: Text(context.l10n.packsTitle),
          actions: [
            if (!_loadFailed)
              HelpButton(
                onPressed: () =>
                    CoachGuide.replay(context, 'packs', _guideSteps),
              ),
          ],
        ),
        drawer: appDrawer(context),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
            ? LoadErrorState(onRetry: _loadData)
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
                        hintText: context.l10n.searchPacks,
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

                  // --- LISTADO DE PACKS ---
                  Expanded(
                    child: filteredPacks.isEmpty
                        ? EmptyState(
                            icon: Icons.card_giftcard_outlined,
                            title: _packs.isEmpty
                                ? context.l10n.packsEmpty
                                : context.l10n.packsNotFound,
                          )
                        : AdaptiveCardList(
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              16,
                              16,
                              96,
                            ), // hueco para el botón +
                            itemCount: filteredPacks.length,
                            itemBuilder: (context, index) {
                              final pack = filteredPacks[index];
                              _motion.sync([
                                for (final p in filteredPacks) ?p.id,
                              ]);

                              final item = PackListItem(
                                key: ValueKey(pack.id),
                                pack: pack,
                                onEdit: (pack) =>
                                    _showPackDialog(existingPack: pack),
                                onDelete: (pack) => _confirmDelete(pack),
                                onQuickAdjust: _quickAdjustStock,
                                products: {
                                  for (final p in _availableProducts)
                                    if (p.id != null) p.id!: p,
                                },
                              );
                              final keyed = index == 0
                                  ? KeyedSubtree(key: _itemKey, child: item)
                                  : item;
                              return pack.id == null
                                  ? keyed
                                  : _motion.item(
                                      id: pack.id!,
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
                // Sin texto visible: TalkBack lee el tooltip
                tooltip: context.l10n.createPackTitle,
                onPressed: () => _showPackDialog(origin: _targetKey),
                child: const Icon(Icons.add),
              ),
      ),
    );
  }
}
