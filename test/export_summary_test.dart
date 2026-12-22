import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/data/export_service.dart';
import 'package:keepinventory/features/export/domain/export_options.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/export/domain/export_summary.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';
import 'package:keepinventory/l10n/generated/app_localizations.dart';

Sale _sale(int id, double total, {String? fair, bool hidden = false}) => Sale(
  id: id,
  date: DateTime(2026, 12, id),
  totalAmount: total,
  fairName: fair,
  hidden: hidden,
  paymentMethod: PaymentMethod.cash,
  items: const [],
);

void main() {
  final now = DateTime(2026, 12, 20);
  final all = [
    _sale(1, 10, fair: 'Mercado'),
    _sale(2, 20.5, fair: 'Mercado'),
    _sale(3, 5, fair: 'Mercado', hidden: true),
    _sale(4, 7, fair: 'Rastro'),
    _sale(5, 3),
  ];

  test('counts the tickets and amount of the period, hidden left out', () {
    final s = ExportSummary.from(
      all,
      const ExportOptions(
        period: ExportPeriod.fair('Mercado'),
        includeHidden: false,
      ),
      now,
    );
    expect(s.tickets, 2);
    expect(s.total, 30.5);
    expect(s.hiddenExcluded, 1);
    expect(s.isEmpty, isFalse);
  });

  test('hidden tickets count when asked', () {
    final s = ExportSummary.from(
      all,
      const ExportOptions(
        period: ExportPeriod.fair('Mercado'),
        includeHidden: true,
      ),
      now,
    );
    expect(s.tickets, 3);
    expect(s.hiddenExcluded, 0);
  });

  test('a period without tickets is empty; inventory alone counts nothing', () {
    expect(
      ExportSummary.from(
        all,
        const ExportOptions(period: ExportPeriod.fair('Otra')),
        now,
      ).isEmpty,
      isTrue,
    );
    final inv = ExportSummary.from(all, const ExportOptions(sales: false), now);
    expect(inv.tickets, 0);
  });

  test('tickets per fair for the period sheet', () {
    expect(ExportSummary.ticketsByFair(all, includeHidden: false), {
      'Mercado': 2,
      'Rastro': 1,
    });
    expect(ExportSummary.ticketsByFair(all, includeHidden: true)['Mercado'], 3);
  });

  group('planned files', () {
    late AppLocalizations l;
    setUpAll(() async {
      l = await AppLocalizations.delegate.load(const Locale('es'));
    });

    test('EXP-006: "all" and inventory-only names carry the date', () {
      final day = DateTime(2026, 12, 19, 10);
      expect(
        ExportService.fileTag(const ExportOptions(), l, day),
        'todo_2026-12-19',
      );
      expect(
        ExportService.fileTag(const ExportOptions(sales: false), l, day),
        '2026-12-19',
      );
      expect(
        ExportService.fileTag(
          const ExportOptions(period: ExportPeriod.thisMonth()),
          l,
          day,
        ),
        '2026-12',
      );
    });

    test('tickets mode: one PDF named after the period', () {
      expect(
        ExportService.plannedFiles(
          const ExportOptions(
            mode: ExportMode.tickets,
            period: ExportPeriod.fair('Mercado'),
          ),
          l,
          now,
        ),
        ['KeepInventory_tickets_Mercado.pdf'],
      );
    });

    test('Excel is one file with its sheets; CSV one file per table', () {
      const xlsx = ExportOptions(format: ExportFormat.xlsx);
      expect(ExportService.plannedFiles(xlsx, l, now), hasLength(1));
      expect(ExportService.plannedParts(xlsx, l), [
        l.exportSheetSummary,
        l.exportSheetTickets,
        l.exportSheetLines,
        l.exportSheetInventory,
        l.exportSheetSimulator,
      ]);
      const csv = ExportOptions(format: ExportFormat.csv);
      expect(ExportService.plannedFiles(csv, l, now), hasLength(4));
      expect(ExportService.plannedParts(csv, l), isEmpty);
      // Con packs, una hoja o un archivo más (EXP-003), salvo sin inventario
      expect(ExportService.plannedParts(xlsx, l, hasPacks: true), [
        l.exportSheetSummary,
        l.exportSheetTickets,
        l.exportSheetLines,
        l.exportSheetInventory,
        l.exportSheetPacks,
        l.exportSheetSimulator,
      ]);
      expect(
        ExportService.plannedFiles(csv, l, now, hasPacks: true),
        hasLength(5),
      );
      expect(
        ExportService.plannedFiles(
          const ExportOptions(format: ExportFormat.csv, inventory: false),
          l,
          now,
          hasPacks: true,
        ),
        hasLength(3),
      );
    });

    test('nothing ticked plans nothing', () {
      expect(
        ExportService.plannedFiles(
          const ExportOptions(sales: false, inventory: false),
          l,
          now,
        ),
        isEmpty,
      );
    });
  });
}
