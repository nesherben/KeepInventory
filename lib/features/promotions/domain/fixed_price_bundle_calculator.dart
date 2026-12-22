/// Reparto de «N por X €» entre los productos del lote.
class FixedPriceBundleCalculator {
  const FixedPriceBundleCalculator._();

  /// Unidades de cada elemento que quedan FUERA de los lotes que se aplican
  /// (las más baratas, a precio normal): con 4 uds. y un lote de 3, queda 1.
  /// Un lote que no sale más barato que sus unidades sueltas no se aplica
  /// (ver [calculateItemTotals]), así que sus unidades también quedan fuera.
  static Map<T, int> uncoveredUnits<T>({
    required Map<T, int> quantities,
    required double Function(T item) priceOf,
    required int bundleSize,
    required double bundlePrice,
  }) {
    if (bundleSize <= 0) {
      throw ArgumentError.value(bundleSize, 'bundleSize', 'Must be positive');
    }
    final units = <T>[];
    for (final entry in quantities.entries) {
      for (var i = 0; i < entry.value; i++) {
        units.add(entry.key);
      }
    }
    // Mismo orden que en calculateItemTotals: los lotes cogen las más caras
    units.sort((a, b) => priceOf(b).compareTo(priceOf(a)));
    final covered = (units.length ~/ bundleSize) * bundleSize;
    final result = {for (final item in quantities.keys) item: 0};
    for (var index = 0; index < units.length; index++) {
      if (index < covered) {
        final start = index - index % bundleSize;
        final chunkPrice = units
            .sublist(start, start + bundleSize)
            .fold<double>(0, (t, u) => t + priceOf(u));
        // Mismo criterio que calculateItemTotals: el lote se aplica
        if (bundlePrice < chunkPrice) continue;
      }
      result[units[index]] = result[units[index]]! + 1;
    }
    return result;
  }

  static Map<T, double> calculateItemTotals<T>({
    required Map<T, int> quantities,
    required double Function(T item) priceOf,
    required int bundleSize,
    required double bundlePrice,
  }) {
    if (bundleSize <= 0) {
      throw ArgumentError.value(bundleSize, 'bundleSize', 'Must be positive');
    }

    final units = <T>[];
    for (final entry in quantities.entries) {
      for (var i = 0; i < entry.value; i++) {
        units.add(entry.key);
      }
    }
    units.sort((a, b) => priceOf(b).compareTo(priceOf(a)));

    final discountedUnitCount = (units.length ~/ bundleSize) * bundleSize;
    final bundleUnitPrice = bundlePrice / bundleSize;
    final totals = {for (final item in quantities.keys) item: 0.0};

    for (var index = 0; index < units.length; index++) {
      final item = units[index];
      var unitPrice = priceOf(item);
      if (index < discountedUnitCount) {
        // Un lote solo se aplica si sale más barato que sus unidades sueltas:
        // una oferta nunca encarece la compra
        final start = index - index % bundleSize;
        final chunkPrice = units
            .sublist(start, start + bundleSize)
            .fold<double>(0, (t, u) => t + priceOf(u));
        if (bundlePrice < chunkPrice) unitPrice = bundleUnitPrice;
      }
      totals[item] = totals[item]! + unitPrice;
    }

    return totals;
  }
}
