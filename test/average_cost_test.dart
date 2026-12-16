import 'package:flutter_test/flutter_test.dart';
import 'package:keepinventory/features/inventory/domain/average_cost.dart';

void main() {
  bool applies(int oldUnits, int? units, double? cost) => AverageCost.applies(
    oldUnits: oldUnits,
    oldCost: 2,
    newUnits: units,
    newCost: cost,
  );

  test('media ponderada en céntimos (INV-014)', () {
    expect(
      AverageCost.of(oldUnits: 10, oldCost: 2, newUnits: 30, newCost: 3.5),
      3.0,
    );
    expect(
      AverageCost.of(oldUnits: 2, oldCost: 1, newUnits: 3, newCost: 2),
      1.33,
    );
  });

  test('solo al subir unidades y cambiar el coste, con stock previo', () {
    expect(applies(10, 30, 3.5), isTrue);
    expect(applies(10, 10, 3.5), isFalse);
    expect(applies(10, 5, 3.5), isFalse);
    expect(applies(10, 30, 2), isFalse);
    expect(applies(0, 30, 3.5), isFalse);
    expect(applies(10, null, 3.5), isFalse);
    expect(applies(10, 30, null), isFalse);
  });
}
