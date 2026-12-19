import '../../sales/domain/sale.dart';

/// Tipo de periodo de las ventas que se exportan (EXP-001).
enum ExportPeriodKind {
  all,
  thisWeek,
  thisMonth,
  lastMonth,
  thisYear,
  range,
  fair,
  day,
}

/// Periodo de las ventas exportadas. Los relativos (este mes…) se calculan
/// con un `now` que se pasa, para poder probarlos.
class ExportPeriod {
  const ExportPeriod._(this.kind, {this.start, this.end, this.fairName});

  const ExportPeriod.all() : this._(ExportPeriodKind.all);

  /// De lunes a domingo de la semana en curso.
  const ExportPeriod.thisWeek() : this._(ExportPeriodKind.thisWeek);
  const ExportPeriod.thisMonth() : this._(ExportPeriodKind.thisMonth);
  const ExportPeriod.lastMonth() : this._(ExportPeriodKind.lastMonth);
  const ExportPeriod.thisYear() : this._(ExportPeriodKind.thisYear);

  /// Del día [first] al día [last], ambos completos.
  ExportPeriod.range(DateTime first, DateTime last)
    : this._(
        ExportPeriodKind.range,
        start: _day(first.isBefore(last) ? first : last),
        end: _day(first.isBefore(last) ? last : first),
      );

  /// Todos los tickets de una feria, de cualquier día.
  const ExportPeriod.fair(String name)
    : this._(ExportPeriodKind.fair, fairName: name);

  /// Los tickets de un día (los de un grupo de día del historial).
  ExportPeriod.day(DateTime day)
    : this._(ExportPeriodKind.day, start: _day(day), end: _day(day));

  final ExportPeriodKind kind;

  /// Primer y último día (incluidos) en rango y día.
  final DateTime? start;
  final DateTime? end;
  final String? fairName;

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Límites `[desde, hasta)` del periodo; null = sin límite (todo, feria).
  (DateTime, DateTime)? bounds(DateTime now) => switch (kind) {
    ExportPeriodKind.all || ExportPeriodKind.fair => null,
    ExportPeriodKind.thisWeek => (
      DateTime(now.year, now.month, now.day - (now.weekday - 1)),
      DateTime(now.year, now.month, now.day - (now.weekday - 1) + 7),
    ),
    ExportPeriodKind.thisMonth => (
      DateTime(now.year, now.month),
      DateTime(now.year, now.month + 1),
    ),
    ExportPeriodKind.lastMonth => (
      DateTime(now.year, now.month - 1),
      DateTime(now.year, now.month),
    ),
    ExportPeriodKind.thisYear => (DateTime(now.year), DateTime(now.year + 1)),
    ExportPeriodKind.range || ExportPeriodKind.day => (
      start!,
      DateTime(end!.year, end!.month, end!.day + 1),
    ),
  };

  /// La venta entra en el periodo.
  bool contains(Sale sale, DateTime now) {
    if (kind == ExportPeriodKind.fair) {
      final name = sale.fairName?.trim().toLowerCase();
      return name != null && name == fairName!.trim().toLowerCase();
    }
    final limits = bounds(now);
    if (limits == null) return true;
    return !sale.date.isBefore(limits.$1) && sale.date.isBefore(limits.$2);
  }

  /// Parte del nombre del archivo: «2026-12», «2026», «2026-12-01_2026-12-15»,
  /// el día o el nombre de la feria; [allTag] para «todo».
  String fileTag(DateTime now, {required String allTag}) {
    String ymd(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
    return switch (kind) {
      ExportPeriodKind.all => allTag,
      ExportPeriodKind.fair => safeFileName(fairName!),
      ExportPeriodKind.day => ymd(start!),
      ExportPeriodKind.range =>
        start == end ? ymd(start!) : '${ymd(start!)}_${ymd(end!)}',
      ExportPeriodKind.thisYear => '${now.year}',
      ExportPeriodKind.thisWeek => () {
        final (from, to) = bounds(now)!;
        return '${ymd(from)}_${ymd(to.subtract(const Duration(days: 1)))}';
      }(),
      _ => () {
        final from = bounds(now)!.$1;
        return '${from.year}-${_two(from.month)}';
      }(),
    };
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  @override
  bool operator ==(Object other) =>
      other is ExportPeriod &&
      other.kind == kind &&
      other.start == start &&
      other.end == end &&
      other.fairName == fairName;

  @override
  int get hashCode => Object.hash(kind, start, end, fairName);
}

/// Nombre apto para un archivo: letras (con tildes), números, `-` y `_`;
/// el resto pasa a `_`, sin repetir ni dejarlo en los extremos.
String safeFileName(String text) {
  final cleaned = text
      .trim()
      .replaceAll(RegExp(r'[^\p{L}\p{N}\-]+', unicode: true), '_')
      .replaceAll(RegExp('_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  return cleaned.isEmpty ? '_' : cleaned;
}
