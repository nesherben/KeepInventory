import 'combo.dart';

/// Letra que distingue un combo de los demás (A, B…) sin depender del color.
class ComboMark {
  const ComboMark({required this.letter, required this.name});

  final String letter;
  final String name;

  /// "A B C +2": las letras de [marks], como mucho tres.
  static String letters(List<ComboMark> marks) {
    final shown = marks.take(3).map((m) => m.letter).join(' ');
    return marks.length > 3 ? '$shown +${marks.length - 3}' : shown;
  }

  /// "A · Regalo papelería", un combo por línea.
  static String describe(List<ComboMark> marks) =>
      marks.map((m) => '${m.letter} · ${m.name}').join('\n');
}

/// A…Z y, si hay más de 26, AA, AB…
String comboLetter(int index) => index < 26
    ? String.fromCharCode(65 + index)
    : '${comboLetter(index ~/ 26 - 1)}${comboLetter(index % 26)}';

/// Letra de cada combo (por su id), en orden de creación. Hay que pasar
/// siempre todos los combos, también los que están en pausa, para que la
/// letra sea la misma en todas las pantallas.
Map<int, ComboMark> comboMarks(Iterable<Combo> combos) {
  final saved = combos.where((c) => c.id != null).toList()
    ..sort((a, b) => a.id!.compareTo(b.id!));
  return {
    for (final (i, c) in saved.indexed)
      c.id!: ComboMark(letter: comboLetter(i), name: c.name),
  };
}

/// Combos de cada producto, por orden de letra.
Map<int, List<ComboMark>> comboMarksByProduct(
  Iterable<Combo> combos, {
  bool onlyComplete = false,
}) {
  final marks = comboMarks(combos);
  final byId = {for (final c in combos) ?c.id: c};
  final result = <int, List<ComboMark>>{};
  for (final MapEntry(key: id, value: mark) in marks.entries) {
    final combo = byId[id]!;
    if (onlyComplete && !combo.isComplete) continue;
    for (final productId in combo.productIds) {
      (result[productId] ??= []).add(mark);
    }
  }
  return result;
}
