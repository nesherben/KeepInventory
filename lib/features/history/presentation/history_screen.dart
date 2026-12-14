import '../../../core/shared_widgets/app_side_rail.dart';

import 'package:flutter/material.dart';
import 'package:keepinventory/l10n/app_localizations_ext.dart';

import '../../../core/shared_widgets/app_alerts.dart';
import '../../../core/shared_widgets/app_ui.dart';
import '../../../core/shared_widgets/coach_marks.dart';
import '../data/datasources/history_local_datasource.dart';
import '../data/repositories/history_repository_impl.dart';
import '../domain/change_day_group.dart';
import '../domain/change_entry.dart';
import '../domain/change_log_filter.dart';
import '../domain/repositories/history_repository.dart';
import 'history_texts.dart';
import 'widgets/history_entry_sheet.dart';
import 'widgets/history_entry_tile.dart';
import 'widgets/history_filters_bar.dart';

import 'package:keepinventory/core/shared_widgets/list_motion.dart';

/// Historial de cambios de configuración: lista cronológica (lo más nuevo
/// arriba) agrupada por día, con búsqueda, filtros y detalle de cada entrada.
class HistoryChangesScreen extends StatefulWidget {
  const HistoryChangesScreen({super.key});

  @override
  State<HistoryChangesScreen> createState() => _HistoryChangesScreenState();
}

class _HistoryChangesScreenState extends State<HistoryChangesScreen> {
  // Entrada en cascada de los cambios (CORE-023)
  final _motion = ListMotion();

  final HistoryRepository _repository = HistoryRepositoryImpl(
    HistoryLocalDatasource(),
  );
  final _searchController = TextEditingController();

  List<ChangeEntry> _entries = [];
  ChangeLogFilter _filter = const ChangeLogFilter();
  HistoryDateRange _dateRange = HistoryDateRange.any;
  bool _isLoading = true;

  /// Falló la primera carga: se ve el error con «Reintentar» (CORE-032).
  bool _loadFailed = false;

  // Gesto de deslizar hacia la derecha para abrir el menú lateral
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  double? _startX;
  double? _startY;

  // Guía de la pantalla (mini tutorial): elementos que se iluminan
  final _filtersKey = GlobalKey();
  final _entryKey = GlobalKey();
  bool _guideTried = false;

  List<CoachStep> _guideSteps() => [
    CoachStep(target: _filtersKey, text: context.l10n.coachHistoryFilters),
    CoachStep(target: _entryKey, text: context.l10n.coachHistoryEntry),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    // Reintento tras un error: vuelve el indicador de carga
    if (_loadFailed) {
      setState(() {
        _loadFailed = false;
        _isLoading = true;
      });
    }
    final List<ChangeEntry> entries;
    try {
      entries = await _repository.getEntries();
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
      _entries = entries;
      _isLoading = false;
      _loadFailed = false;
    });
    // Sin cambios aún no hay nada que iluminar: la guía espera a tener alguno
    if (!_guideTried && entries.isNotEmpty) {
      _guideTried = true;
      CoachGuide.showOnce(context, 'history', _guideSteps);
    }
  }

  void _setDateRange(HistoryDateRange range) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final since = switch (range) {
      HistoryDateRange.any => null,
      HistoryDateRange.today => today,
      HistoryDateRange.week => today.subtract(const Duration(days: 6)),
      HistoryDateRange.month => today.subtract(const Duration(days: 29)),
    };
    setState(() {
      _dateRange = range;
      _filter = since == null
          ? _filter.copyWith(clearSince: true)
          : _filter.copyWith(since: since);
    });
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _filter = const ChangeLogFilter();
      _dateRange = HistoryDateRange.any;
    });
  }

  @override
  Widget build(BuildContext context) {
    _motion.sync([for (final e in _entries) e.id ?? e]);
    final visible = _filter.apply(_entries);
    final groups = groupChangesByDay(visible);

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
          title: Text(context.l10n.historyTitle),
          actions: [
            if (!_loadFailed)
              HelpButton(
                onPressed: () =>
                    CoachGuide.replay(context, 'history', _guideSteps),
              ),
            IconButton(
              tooltip: context.l10n.refreshTooltip,
              icon: const Icon(Icons.refresh),
              onPressed: _load,
            ),
          ],
        ),
        drawer: appDrawer(context),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loadFailed
            ? LoadErrorState(onRetry: _load)
            : _entries.isEmpty
            ? EmptyState(
                icon: Icons.history,
                title: context.l10n.historyEmptyTitle,
                message: context.l10n.historyEmptyMessage,
              )
            : Column(
                children: [
                  KeyedSubtree(
                    key: _filtersKey,
                    child: HistoryFiltersBar(
                      controller: _searchController,
                      filter: _filter,
                      dateRange: _dateRange,
                      onFilterChanged: (filter) =>
                          setState(() => _filter = filter),
                      onDateRangeChanged: _setDateRange,
                    ),
                  ),
                  Expanded(
                    child: groups.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off,
                            title: context.l10n.changesNoResults,
                            action: TextButton(
                              onPressed: _clearFilters,
                              child: Text(context.l10n.changesClearFilters),
                            ),
                          )
                        : ListView(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.sm,
                              AppSpacing.lg,
                              AppSpacing.xl +
                                  MediaQuery.viewPaddingOf(context).bottom,
                            ),
                            children: [
                              for (final group in groups) ...[
                                SectionLabel(
                                  context.historyDayLabel(group.day),
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.md,
                                    bottom: AppSpacing.sm,
                                  ),
                                ),
                                for (final entry in group.entries)
                                  _motion.item(
                                    id: entry.id ?? entry,
                                    index: _entries.indexOf(entry),
                                    child: HistoryEntryTile(
                                      key: entry == groups.first.entries.first
                                          ? _entryKey
                                          : null,
                                      entry: entry,
                                      onTap: () => showHistoryEntrySheet(
                                        context,
                                        entry: entry,
                                        all: _entries,
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
