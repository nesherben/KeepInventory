import '../../../core/shared_widgets/app_side_rail.dart';
import '../../../core/shared_widgets/adaptive_form.dart';
import '../../../core/shared_widgets/name_picker_sheet.dart';

import 'package:flutter/material.dart';
import 'package:keepinventory/core/utils/app_numbers.dart';

import '../../../core/shared_widgets/coach_marks.dart';

import '../../../core/shared_widgets/app_ui.dart';

import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../core/shared_widgets/app_alerts.dart';

// Imports de la feature SALES
import '../data/repositories/sale_repository_imp.dart';
import '../domain/sale.dart';
import '../data/datasources/sale_local_datasource.dart';
import 'sale_history_group.dart';
import '../../export/domain/export_options.dart';
import '../../export/domain/export_period.dart';
import '../../export/presentation/export_screen.dart';
import 'widgets/change_payment_sheet.dart';
import 'widgets/archived_tickets_toggle.dart';
import 'widgets/partial_refund_dialog.dart';
import 'widgets/sale_history_group_card.dart';
import '../../../core/services/feedback_service.dart';

import 'package:keepinventory/core/shared_widgets/list_motion.dart';

import '../../../core/shared_widgets/drawer_swipe.dart';

/// Tickets: agrupados por feria o día, búsqueda, devoluciones y ocultos.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Entrada en cascada de los grupos (CORE-023)
  final _motion = ListMotion();

  // Instanciamos SOLO el repositorio de ventas
  final _saleRepository = SaleRepositoryImpl(SaleLocalDatasource());

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;

  /// Falló la primera carga: se ve el error con «Reintentar» (CORE-032).
  bool _loadFailed = false;
  List<Sale> _sales = [];
  String _searchQuery = '';

  /// «Mostrar ocultos» (SALES-023): solo dura mientras se está en la pantalla.
  bool _showHidden = false;

  /// Días y ferias que el usuario ha abierto o cerrado (SALES-010); el resto
  /// sigue la regla de [_isExpanded]. Solo dura mientras se está en la pantalla.
  final Map<String, bool> _expanded = {};

  /// Lo mismo durante una búsqueda: se olvida al cambiar el texto.
  final Map<String, bool> _searchExpanded = {};

  /// Tablet: ticket cuyo detalle se ve en el panel de la derecha.
  int? _selectedSaleId;

  /// Ancho mínimo (del contenido) para mostrar lista y detalle a la vez.
  static const _twoPaneMinWidth = 900.0;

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
        title: _sales.isEmpty ? l10n.coachTicketsEmptyTitle : null,
        text: _sales.isEmpty
            ? l10n.coachTicketsEmptyText
            : l10n.coachTicketsSearch,
      ),
      if (_sales.isNotEmpty) _itemStep(),
    ];
  }

  /// Paso del primer día de tickets.
  CoachStep _itemStep() =>
      CoachStep(target: _itemKey, text: context.l10n.coachTicketsItem);

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSales() async {
    // Sin indicador de carga al recargar: se conserva la posición del scroll
    // Reintento tras un error: vuelve el indicador de carga
    if (_loadFailed) {
      setState(() {
        _loadFailed = false;
        _isLoading = true;
      });
    }
    final List<Sale> sales;
    try {
      sales = await _saleRepository.getSales();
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
    sales.sort((a, b) => b.date.compareTo(a.date));

    if (!mounted) return;
    setState(() {
      _sales = sales;
      _isLoading = false;
      _loadFailed = false;
    });
    // Vacía o con elementos: al pasar de una a otra se mira de nuevo
    final hasItems = _sales.isNotEmpty;
    if (_guideFor != hasItems) {
      _guideFor = hasItems;
      CoachGuide.showForContent(
        context,
        'tickets',
        hasItems: hasItems,
        steps: _guideSteps,
        itemStep: _itemStep,
      );
    }
  }

  void _showPartialRefundDialog(Sale sale) {
    AdaptiveForm.show<void>(
      context,
      builder: (_) => PartialRefundDialog(
        sale: sale,
        onConfirm:
            ({
              required itemsToRefund,
              required packsToRefund,
              required restockAsComponents,
              required customRefundAmount,
            }) async {
              try {
                await _saleRepository.processPartialRefund(
                  originalSale: sale,
                  itemsToRefund: itemsToRefund,
                  packsToRefund: packsToRefund,
                  restockAsComponents: restockAsComponents,
                  customRefundAmount: customRefundAmount,
                );
              } catch (e, stack) {
                // La transacción se deshace entera: ni stock ni importes
                reportLoadError(e, stack);
                if (!mounted) return;
                AppAlerts.showError(context, context.l10n.refundFailed);
                await _loadSales();
                return;
              }
              await _loadSales();

              if (!mounted) return;
              AppAlerts.showSuccess(context, context.l10n.refundSuccess);
            },
      ),
    );
  }

  /// Panel de ferias: buscador arriba, tocar una feria la asigna al momento;
  /// si lo escrito no existe, "Crear «X»". Cada feria se puede borrar de la
  /// lista con su papelera.
  ///
  /// Grupo de un día ([currentFairName] vacío): se asigna a ese día.
  /// Grupo de feria: el cambio afecta a TODOS sus tickets, de cualquier día.
  void _showAssignFairDialog(String datePrefix, String currentFairName) async {
    final existingFairs = await _saleRepository.getAvailableFairs();
    if (!mounted) return;
    var deletedAny = false;
    final l10n = context.l10n;

    final chosen = await showNamePickerSheet(
      context,
      title: l10n.assignFairTitle,
      searchHint: l10n.fairSearchOrCreate,
      names: existingFairs,
      createLabel: l10n.fairCreate,
      current: currentFairName,
      currentLabel: l10n.fairCurrent,
      removeLabel: l10n.fairRemove,
      deleteTooltip: l10n.fairDeleteTitle,
      icon: Icons.event_outlined,
      onDelete: (sheetContext, fair) async {
        final deleted = await _deleteFair(sheetContext, fair);
        deletedAny |= deleted;
        return deleted;
      },
    );

    if (chosen == null || chosen == currentFairName) {
      if (deletedAny) await _loadSales();
      return;
    }
    final newFair = chosen.isEmpty ? null : chosen;
    if (currentFairName.isNotEmpty) {
      // Grupo de feria: todos sus tickets, sean del día que sean
      await _saleRepository.reassignFair(currentFairName, newFair);
    } else {
      await _saleRepository.updateFairNameForDate(datePrefix, newFair);
    }
    await _loadSales();
    if (!mounted) return;
    AppAlerts.showSuccess(
      context,
      chosen.isEmpty
          ? context.l10n.fairUnassigned
          : context.l10n.salesGroupedFair(chosen),
    );
  }

  /// Pregunta y borra una feria del catálogo (sus tickets quedan sin feria).
  Future<bool> _deleteFair(BuildContext sheetContext, String fair) async {
    final count = await _saleRepository.countSalesForFair(fair);
    if (!sheetContext.mounted) return false;
    final l10n = sheetContext.l10n;
    final ok = await confirmDeleteDialog(
      sheetContext,
      title: l10n.fairDeleteTitle,
      message: count > 0
          ? l10n.fairDeleteConfirmUsed(count, fair)
          : l10n.fairDeleteConfirmEmpty(fair),
      cancelLabel: l10n.cancel,
      deleteLabel: l10n.delete,
    );
    if (!ok) return false;
    await _saleRepository.deleteFair(fair);
    FeedbackService.delete();
    if (mounted) AppAlerts.showWarning(context, l10n.fairDeleted);
    return true;
  }

  /// Oculta o vuelve a mostrar un ticket. Solo cambia la marca: se actualiza
  /// en la lista sin recargar y los totales no cambian (siguen contando).
  Future<void> _toggleHidden(Sale sale) async {
    final id = sale.id;
    if (id == null) return;
    final hide = !sale.hidden;
    try {
      await _saleRepository.setSaleHidden(id, hide);
    } catch (e, stack) {
      reportLoadError(e, stack);
      if (mounted) AppAlerts.showError(context, context.l10n.historyHideFailed);
      return;
    }
    if (!mounted) return;
    setState(() {
      _sales = [for (final s in _sales) s.id == id ? s.withHidden(hide) : s];
    });
    // El aviso ya suena solo (AlertSound)
    AppAlerts.showSuccess(
      context,
      hide ? context.l10n.historyTicketHidden : context.l10n.historyTicketShown,
    );
  }

  /// Corrige el método de pago de un ticket (SALES-026): se actualiza en la
  /// lista sin recargar, y con él el desglose de su día o feria.
  Future<void> _changePayment(Sale sale) async {
    final id = sale.id;
    if (id == null) return;
    FeedbackService.tap();
    final method = await showChangePaymentSheet(context, sale);
    if (method == null || !mounted) return;
    try {
      await _saleRepository.setSalePaymentMethod(id, method);
    } catch (e, stack) {
      reportLoadError(e, stack);
      if (mounted) {
        AppAlerts.showError(context, context.l10n.ticketPaymentChangeFailed);
      }
      return;
    }
    if (!mounted) return;
    setState(() {
      _sales = [
        for (final s in _sales) s.id == id ? s.withPaymentMethod(method) : s,
      ];
    });
    AppAlerts.showSuccess(context, context.l10n.ticketPaymentChanged);
  }

  /// Interruptor «Mostrar ocultos» al lado del buscador: marcado mientras se
  /// ven, con el número de ocultos (SALES-023).
  Widget _hiddenToggle(int count) {
    return ArchivedTicketsToggle(
      count: count,
      selected: _showHidden,
      tooltip: _showHidden
          ? context.l10n.historyHideHidden
          : context.l10n.historyShowHidden,
      onPressed: () {
        FeedbackService.toggle();
        setState(() => _showHidden = !_showHidden);
      },
    );
  }

  /// Abre «Exportar datos» con el periodo de este grupo (su feria o su día)
  /// y solo ventas. Los ocultos entran siempre por defecto (EXP-002), se
  /// vean o no en la lista, para que el cierre del día cuadre.
  void _exportGroup(SaleHistoryGroup group) {
    FeedbackService.tap();
    ExportScreen.open(
      context,
      initial: ExportOptions(
        inventory: false,
        period: group.isFair
            ? ExportPeriod.fair(group.fairName)
            : ExportPeriod.day(DateTime.parse(group.datePrefix)),
      ),
    );
  }

  /// Solo el grupo más reciente sale abierto. Al buscar salen todos: lo
  /// encontrado no puede quedar escondido.
  bool _isExpanded(SaleHistoryGroup group, int index) => _searchQuery.isEmpty
      ? _expanded[group.key] ?? index == 0
      : _searchExpanded[group.key] ?? true;

  void _setExpanded(SaleHistoryGroup group, bool expanded) => setState(
    () => (_searchQuery.isEmpty ? _expanded : _searchExpanded)[group.key] =
        expanded,
  );

  void _setSearch(String query) => setState(() {
    _searchQuery = query;
    _searchExpanded.clear();
  });

  /// Tablet: lista de tickets a la izquierda y detalle del seleccionado a la
  /// derecha (devolver sin perder de vista la lista).
  Widget _buildTwoPanes(List<SaleHistoryGroup> groups) {
    final visible = [for (final g in groups) ...g.sales];
    final selected = visible.firstWhere(
      (s) => s.id == _selectedSaleId,
      orElse: () => visible.first,
    );
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: ListView.builder(
            padding: AppSpacing.navSafe(context, const EdgeInsets.all(16)),
            itemCount: groups.length,
            itemBuilder: (context, index) => SaleHistoryGroupCard(
              key: index == 0 ? _itemKey : null,
              group: groups[index],
              onAssignFair: _showAssignFairDialog,
              onRefund: _showPartialRefundDialog,
              onToggleHidden: _toggleHidden,
              onChangePayment: _changePayment,
              onExport: _exportGroup,
              expanded: _isExpanded(groups[index], index),
              onExpandedChanged: (v) => _setExpanded(groups[index], v),
              selectedSaleId: selected.id,
              onSelectSale: (sale) => setState(() => _selectedSaleId = sale.id),
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          flex: 6,
          child: ListView(
            padding: AppSpacing.navSafe(
              context,
              const EdgeInsets.all(AppSpacing.xl),
            ),
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    context.l10n.ticketTitle(selected.id.toString()),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
                  ),
                  if (selected.hidden) const HiddenTicketTag(),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${MaterialLocalizations.of(context).formatMediumDate(selected.date)}'
                ' · ${context.money(selected.totalAmount)}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              SaleTicketDetail(
                sale: selected,
                onRefund: () => _showPartialRefundDialog(selected),
                onToggleHidden: () => _toggleHidden(selected),
                onChangePayment: () => _changePayment(selected),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = filterAndGroupSales(
      _sales,
      _searchQuery,
      showHidden: _showHidden,
    );
    final hiddenCount = _sales.where((s) => s.hidden).length;
    final hasHidden = hiddenCount > 0;

    return DrawerSwipe(
      scaffoldKey: _scaffoldKey,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Text(context.l10n.refundTitleHistory),
          actions: [
            if (!_loadFailed)
              HelpButton(
                onPressed: () =>
                    CoachGuide.replay(context, 'tickets', _guideSteps),
              ),
            IconButton(
              tooltip: context.l10n.refreshTooltip,
              icon: const Icon(Icons.refresh),
              onPressed: _loadSales,
            ),
          ],
        ),
        drawer: appDrawer(context),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
            ? LoadErrorState(onRetry: _loadSales)
            : Column(
                children: [
                  // --- BARRA DE BÚSQUEDA ---
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            key: _targetKey,
                            controller: _searchController,
                            onChanged: _setSearch,
                            decoration: InputDecoration(
                              hintText: context.l10n.searchHistory,
                              prefixIcon: const Icon(Icons.search, size: 20),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      tooltip: context.l10n.clearSearchTooltip,
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                        _setSearch('');
                                      },
                                    )
                                  : null,
                              fillColor: Theme.of(context).cardColor,
                            ),
                          ),
                        ),
                        // Interruptor de ocultos junto al buscador, solo si
                        // hay alguno: así también recuerda que existen
                        if (hasHidden) ...[
                          const SizedBox(width: AppSpacing.sm),
                          _hiddenToggle(hiddenCount),
                        ],
                      ],
                    ),
                  ),

                  // --- LISTADO DE HISTORIAL ---
                  Expanded(
                    child: groups.isEmpty
                        ? (_searchQuery.isEmpty && hasHidden && !_showHidden
                              // Hay tickets, pero todos ocultos: no es una
                              // búsqueda sin resultados (SALES-023)
                              ? EmptyState(
                                  icon: Icons.archive_outlined,
                                  title: context.l10n.historyAllHidden,
                                  action: FilledButton.tonalIcon(
                                    icon: const Icon(Icons.unarchive_outlined),
                                    label: Text(context.l10n.historyShowHidden),
                                    onPressed: () {
                                      FeedbackService.toggle();
                                      setState(() => _showHidden = true);
                                    },
                                  ),
                                )
                              : EmptyState(
                                  icon: Icons.receipt_long_outlined,
                                  title: _sales.isEmpty
                                      ? context.l10n.salesHistoryEmpty
                                      : context.l10n.historyNoResults,
                                ))
                        : MediaQuery.sizeOf(context).width >= _twoPaneMinWidth
                        ? _buildTwoPanes(groups)
                        : ListView.builder(
                            padding: AppSpacing.navSafe(
                              context,
                              const EdgeInsets.all(16),
                            ),
                            itemCount: groups.length,
                            itemBuilder: (context, index) {
                              _motion.sync([for (final g in groups) g.key]);
                              return _motion.item(
                                id: groups[index].key,
                                index: index,
                                child: SaleHistoryGroupCard(
                                  key: index == 0 ? _itemKey : null,
                                  group: groups[index],
                                  onAssignFair: _showAssignFairDialog,
                                  onRefund: _showPartialRefundDialog,
                                  onToggleHidden: _toggleHidden,
                                  onChangePayment: _changePayment,
                                  onExport: _exportGroup,
                                  expanded: _isExpanded(groups[index], index),
                                  onExpandedChanged: (v) =>
                                      _setExpanded(groups[index], v),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
