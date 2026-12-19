import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/export/domain/export_period.dart';
import 'package:keepinventory/features/sales/domain/sale.dart';

Sale _sale(DateTime date, {String? fair}) =>
    Sale(date: date, totalAmount: 1, fairName: fair, items: const []);

void main() {
  final now = DateTime(2026, 12, 16, 10);

  test('this month covers the whole current month', () {
    const p = ExportPeriod.thisMonth();
    expect(p.contains(_sale(DateTime(2026, 12, 1)), now), isTrue);
    expect(p.contains(_sale(DateTime(2026, 12, 31, 23, 59)), now), isTrue);
    expect(p.contains(_sale(DateTime(2026, 11, 30, 23, 59)), now), isFalse);
    expect(p.fileTag(now, allTag: 'todo'), '2026-12');
  });

  test('last month in January is December of the year before', () {
    const p = ExportPeriod.lastMonth();
    final jan = DateTime(2027, 1, 5);
    expect(p.contains(_sale(DateTime(2026, 12, 20)), jan), isTrue);
    expect(p.contains(_sale(DateTime(2027, 1, 1)), jan), isFalse);
    expect(p.fileTag(jan, allTag: 'todo'), '2026-12');
  });

  test('a range includes both whole days, in any order', () {
    final p = ExportPeriod.range(DateTime(2026, 12, 15), DateTime(2026, 12, 1));
    expect(p.contains(_sale(DateTime(2026, 12, 1)), now), isTrue);
    expect(p.contains(_sale(DateTime(2026, 12, 15, 23, 30)), now), isTrue);
    expect(p.contains(_sale(DateTime(2026, 12, 16)), now), isFalse);
    expect(p.fileTag(now, allTag: 'todo'), '2026-12-01_2026-12-15');
  });

  test('a fair matches all of its days, ignoring case', () {
    const p = ExportPeriod.fair('Mercado de Navidad');
    expect(
      p.contains(_sale(DateTime(2025, 1, 1), fair: 'mercado de navidad'), now),
      isTrue,
    );
    expect(p.contains(_sale(DateTime(2026, 12, 1)), now), isFalse);
    expect(p.fileTag(now, allTag: 'todo'), 'Mercado_de_Navidad');
  });

  test('a day and everything', () {
    final day = ExportPeriod.day(DateTime(2026, 12, 2, 18));
    expect(day.contains(_sale(DateTime(2026, 12, 2, 23)), now), isTrue);
    expect(day.contains(_sale(DateTime(2026, 12, 3)), now), isFalse);
    expect(day.fileTag(now, allTag: 'todo'), '2026-12-02');
    expect(const ExportPeriod.all().fileTag(now, allTag: 'todo'), 'todo');
    expect(const ExportPeriod.thisYear().fileTag(now, allTag: 'x'), '2026');
  });

  test('safe file names', () {
    expect(safeFileName(' Feria: "Año" / 2026 '), 'Feria_Año_2026');
    expect(safeFileName('///'), '_');
  });

  test('this week runs Monday to Sunday', () {
    const p = ExportPeriod.thisWeek();
    // 16-12-2026 es miércoles: la semana va del lunes 14 al domingo 20
    expect(p.contains(_sale(DateTime(2026, 12, 14)), now), isTrue);
    expect(p.contains(_sale(DateTime(2026, 12, 20, 23, 59)), now), isTrue);
    expect(p.contains(_sale(DateTime(2026, 12, 13, 23, 59)), now), isFalse);
    expect(p.contains(_sale(DateTime(2026, 12, 21)), now), isFalse);
    expect(p.fileTag(now, allTag: 'todo'), '2026-12-14_2026-12-20');
  });
}
