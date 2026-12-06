import '../../../core/config/app_flavor.dart';
import '../../../core/services/app_preferences.dart';
import 'sale.dart';

/// Método con el que el cliente paga una venta.
/// Es solo informativo (no procesa cobros): sirve para el ticket, para
/// devolver por el mismo método y para cuadrar la caja por categoría.
enum PaymentMethod {
  cash('cash'),

  /// Con el datáfono o lector del vendedor (la app no cobra).
  card('card'),
  paypal('paypal'),
  bizum('bizum'),

  /// Ventas anteriores a la v12 (sin método registrado). No seleccionable.
  unspecified(null);

  const PaymentMethod(this.dbValue);

  /// Valor guardado en la columna `sales.payment_method` (NULL = sin especificar).
  final String? dbValue;

  static const PaymentMethod defaultMethod = PaymentMethod.cash;

  /// Todos los métodos que se pueden registrar.
  static const List<PaymentMethod> selectable = [cash, card, paypal, bizum];

  /// Métodos que muestra la caja: en Play, efectivo (siempre) más los
  /// activados en Ajustes; en GitHub, todos (SALES-005).
  static List<PaymentMethod> get available {
    final chosen = AppPreferences.paymentMethods.value;
    if (!AppFlavor.isPlay || chosen == null) return selectable;
    return [
      for (final m in selectable)
        if (m == cash || chosen.contains(m.dbValue)) m,
    ];
  }

  /// Métodos que se muestran en un resumen: los disponibles en la caja más
  /// cualquier otro con importe distinto de 0, en el orden del enum.
  static List<PaymentMethod> shownIn(Map<PaymentMethod, double> totals) {
    final shown = available;
    return [
      for (final m in PaymentMethod.values)
        if (shown.contains(m) || (totals[m] ?? 0).abs() > 0.004) m,
    ];
  }

  /// NULL o valores desconocidos se tratan como "sin especificar".
  static PaymentMethod fromDb(Object? value) => selectable.firstWhere(
    (m) => m.dbValue == value,
    orElse: () => unspecified,
  );

  /// Suma el importe de las ventas por método, con todos los métodos
  /// presentes (0 si no hay ventas) y en el orden del enum.
  static Map<PaymentMethod, double> totalsOf(Iterable<Sale> sales) {
    final totals = {for (final m in PaymentMethod.values) m: 0.0};
    for (final sale in sales) {
      totals[sale.paymentMethod] =
          totals[sale.paymentMethod]! + sale.totalAmount;
    }
    return totals;
  }
}
