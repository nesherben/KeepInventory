import '../../data/datasources/sale_local_datasource.dart';
import '../../domain/sale.dart';
import '../../domain/repositories/sale_repository.dart';

/// [SaleRepository] sobre SQLite.
class SaleRepositoryImpl implements SaleRepository {
  final SaleLocalDatasource datasource;

  SaleRepositoryImpl(this.datasource);

  @override
  Future<int> processSale(Sale sale) async =>
      await datasource.processSale(sale);

  @override
  Future<List<Sale>> getSales() async => await datasource.getSales();

  @override
  Future<void> processPartialRefund({
    required Sale originalSale,
    required Map<SaleItem, int> itemsToRefund,
    required Map<SalePackItem, int> packsToRefund,
    required bool restockAsComponents,
    required double customRefundAmount,
  }) async {
    await datasource.processPartialRefund(
      originalSale: originalSale,
      itemsToRefund: itemsToRefund,
      packsToRefund: packsToRefund,
      restockAsComponents: restockAsComponents,
      customRefundAmount: customRefundAmount,
    );
  }

  @override
  Future<void> updateFairNameForDate(
    String datePrefix,
    String? fairName,
  ) async {
    await datasource.updateFairNameForDate(datePrefix, fairName);
  }

  @override
  Future<List<String>> getAvailableFairs() async =>
      await datasource.getAvailableFairs();

  @override
  Future<void> reassignFair(String fairName, String? newFairName) =>
      datasource.reassignFair(fairName, newFairName);

  @override
  Future<int> countSalesForFair(String fairName) =>
      datasource.countSalesForFair(fairName);

  @override
  Future<void> deleteFair(String fairName) => datasource.deleteFair(fairName);

  @override
  Future<void> setSaleFair(int saleId, String? fairName) =>
      datasource.setSaleFair(saleId, fairName);

  @override
  Future<void> setSaleHidden(int saleId, bool hidden) =>
      datasource.setSaleHidden(saleId, hidden);

  @override
  Future<void> setSalePaymentMethod(int saleId, PaymentMethod method) =>
      datasource.setSalePaymentMethod(saleId, method);
}
