import '../sale.dart';

/// Ventas, devoluciones y ferias.
abstract class SaleRepository {
  /// Guarda la venta y devuelve su número (id).
  Future<int> processSale(Sale sale);
  Future<List<Sale>> getSales();
  Future<void> processPartialRefund({
    required Sale originalSale,
    required Map<SaleItem, int> itemsToRefund,
    required Map<SalePackItem, int> packsToRefund,
    required bool restockAsComponents,
    required double customRefundAmount,
  });
  Future<void> updateFairNameForDate(String datePrefix, String? fairName);
  Future<List<String>> getAvailableFairs();
  Future<void> reassignFair(String fairName, String? newFairName);
  Future<int> countSalesForFair(String fairName);
  Future<void> deleteFair(String fairName);

  /// Cambia (o quita, con null) la feria de un solo ticket (SALES-028).
  Future<void> setSaleFair(int saleId, String? fairName);

  /// Oculta o vuelve a mostrar un ticket (SALES-023); no toca nada más.
  Future<void> setSaleHidden(int saleId, bool hidden);

  /// Corrige el método de pago de un ticket ya creado (SALES-026).
  Future<void> setSalePaymentMethod(int saleId, PaymentMethod method);
}
