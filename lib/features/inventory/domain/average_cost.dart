/// Coste medio ponderado al reponer (INV-014).
class AverageCost {
  const AverageCost._();

  /// Solo tiene sentido promediar si ya había stock, se añaden unidades y el
  /// coste cambia.
  static bool applies({
    required int oldUnits,
    required double oldCost,
    required int? newUnits,
    required double? newCost,
  }) =>
      newUnits != null &&
      newCost != null &&
      oldUnits > 0 &&
      newUnits > oldUnits &&
      (newCost - oldCost).abs() >= 0.005;

  /// Media de lo que había y lo añadido, en céntimos. [newCost] es el de las
  /// unidades nuevas.
  static double of({
    required int oldUnits,
    required double oldCost,
    required int newUnits,
    required double newCost,
  }) {
    final total = oldUnits * oldCost + (newUnits - oldUnits) * newCost;
    return (total / newUnits * 100).round() / 100;
  }
}
