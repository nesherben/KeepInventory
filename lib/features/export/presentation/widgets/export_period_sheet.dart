import 'package:flutter/material.dart';

import '../../../../core/shared_widgets/app_ui.dart';
import '../../../../core/shared_widgets/pull_to_close.dart';
import '../../../../l10n/app_localizations_ext.dart';
import '../../domain/export_period.dart';

/// Marca de «Rango de fechas…» elegido en la hoja.
const _rangeChoice = Object();

/// Hoja «Periodo» de la exportación (EXP-001): el día o la feria de origen
/// primero, los periodos fijos, «Rango de fechas…» y las ferias con su nº de
/// tickets. El elegido lleva una marca. Devuelve el periodo o null.
Future<ExportPeriod?> showExportPeriodSheet(
  BuildContext context, {
  required ExportPeriod current,
  required ExportPeriod? origin,
  required List<String> fairs,
  required Map<String, int> ticketsByFair,
  required String Function(ExportPeriod) describe,
}) async {
  final chosen = await showAppSheet<Object>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PeriodSheet(
      current: current,
      origin: origin,
      fairs: fairs,
      ticketsByFair: ticketsByFair,
      describe: describe,
    ),
  );
  if (chosen is ExportPeriod) return chosen;
  if (!identical(chosen, _rangeChoice) || !context.mounted) return null;
  final now = DateTime.now();
  final range = await showDateRangePicker(
    context: context,
    firstDate: DateTime(2000),
    lastDate: DateTime(now.year + 1, 12, 31),
    initialDateRange: current.kind == ExportPeriodKind.range
        ? DateTimeRange(start: current.start!, end: current.end!)
        : null,
  );
  return range == null ? null : ExportPeriod.range(range.start, range.end);
}

class _PeriodSheet extends StatelessWidget {
  const _PeriodSheet({
    required this.current,
    required this.origin,
    required this.fairs,
    required this.ticketsByFair,
    required this.describe,
  });

  final ExportPeriod current;
  final ExportPeriod? origin;
  final List<String> fairs;
  final Map<String, int> ticketsByFair;
  final String Function(ExportPeriod) describe;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    final rangeSelected = current.kind == ExportPeriodKind.range;

    Widget tile({
      required IconData icon,
      required String title,
      String? subtitle,
      required bool selected,
      required Object value,
    }) => ListTile(
      leading: Icon(icon, color: selected ? colors.primary : null),
      title: Text(
        title,
        style: TextStyle(fontWeight: selected ? FontWeight.w700 : null),
      ),
      subtitle: subtitle == null ? null : Text(subtitle),
      selected: selected,
      trailing: selected ? Icon(Icons.check, color: colors.primary) : null,
      onTap: () => Navigator.pop(context, value),
    );

    final origin = this.origin;
    // La feria de origen ya sale arriba: no se repite en la lista
    final otherFairs = [
      for (final f in fairs)
        if (origin?.kind != ExportPeriodKind.fair || origin?.fairName != f) f,
    ];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                0,
                AppSpacing.xl,
                AppSpacing.sm,
              ),
              child: Text(
                l10n.exportPeriodTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (origin != null)
                    tile(
                      icon: origin.kind == ExportPeriodKind.fair
                          ? Icons.storefront_outlined
                          : Icons.today_outlined,
                      title: describe(origin),
                      subtitle: origin.kind == ExportPeriodKind.fair
                          ? l10n.exportSummaryTickets(
                              ticketsByFair[origin.fairName] ?? 0,
                            )
                          : null,
                      selected: current == origin,
                      value: origin,
                    ),
                  for (final p in const [
                    ExportPeriod.all(),
                    ExportPeriod.thisWeek(),
                    ExportPeriod.thisMonth(),
                    ExportPeriod.lastMonth(),
                    ExportPeriod.thisYear(),
                  ])
                    tile(
                      icon: Icons.calendar_month_outlined,
                      title: describe(p),
                      selected: current == p,
                      value: p,
                    ),
                  tile(
                    icon: Icons.date_range_outlined,
                    title: rangeSelected
                        ? describe(current)
                        : l10n.exportPeriodRangeMore,
                    selected: rangeSelected,
                    value: _rangeChoice,
                  ),
                  SectionLabel(
                    l10n.exportPeriodFairs,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.xs,
                    ),
                  ),
                  if (otherFairs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: Text(
                        l10n.exportNoFairs,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ),
                  for (final fair in otherFairs)
                    tile(
                      icon: Icons.storefront_outlined,
                      title: fair,
                      subtitle: l10n.exportSummaryTickets(
                        ticketsByFair[fair] ?? 0,
                      ),
                      selected:
                          current.kind == ExportPeriodKind.fair &&
                          current.fairName == fair,
                      value: ExportPeriod.fair(fair),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
