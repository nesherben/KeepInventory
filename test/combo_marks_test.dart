import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/promotions/domain/combo.dart';
import 'package:keepinventory/features/promotions/domain/combo_marks.dart';

// PROMO-010: letra de cada combo
void main() {
  Combo combo(int id, List<int> products) => Combo(
    id: id,
    name: 'Combo $id',
    price: 10,
    slots: [
      for (final p in products) ComboSlot(name: '$p', productIds: [p]),
    ],
  );

  test('A…Z y después AA, AB…', () {
    expect([0, 25, 26, 27, 52, 701, 702].map(comboLetter), [
      'A', 'Z', 'AA', 'AB', 'BA', 'ZZ', 'AAA', //
    ]);
  });

  test('por orden de creación, sea cual sea el de la lista', () {
    final marks = comboMarks([
      combo(9, [1]),
      combo(4, [2]),
    ]);
    expect(marks[4]!.letter, 'A');
    expect(marks[9]!.letter, 'B');
  });

  test('un producto lleva la letra de todos sus combos', () {
    final marks = comboMarksByProduct([
      combo(1, [10, 20]),
      combo(2, [10, 30]),
    ]);
    expect(ComboMark.letters(marks[10]!), 'A B');
    expect(ComboMark.letters(marks[20]!), 'A');
    expect(ComboMark.letters(marks[30]!), 'B');
    expect(ComboMark.describe(marks[10]!), 'A · Combo 1\nB · Combo 2');
  });

  test('más de tres se resumen', () {
    final marks = comboMarksByProduct([
      for (var i = 1; i <= 5; i++) combo(i, [10]),
    ]);
    expect(ComboMark.letters(marks[10]!), 'A B C +2');
  });

  test('un combo en pausa conserva su letra y no cambia la de los demás', () {
    final paused = Combo(
      id: 1,
      name: 'Pausa',
      price: 5,
      slots: const [
        ComboSlot(name: 'borrado', productIds: []),
        ComboSlot(name: 'x', productIds: [10]),
      ],
    );
    final marks = comboMarksByProduct([
      paused,
      combo(2, [10]),
    ], onlyComplete: true);
    expect(ComboMark.letters(marks[10]!), 'B');
  });
}
