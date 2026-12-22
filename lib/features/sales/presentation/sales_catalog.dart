import '../../inventory/data/datasources/category_local_datasource.dart';
import '../../inventory/data/datasources/product_local_datasource.dart';
import '../../inventory/data/repositories/category_repository_impl.dart';
import '../../inventory/data/repositories/product_repository_impl.dart';
import '../../inventory/domain/product.dart';
import '../../inventory/domain/product_category.dart';
import '../../packs/data/datasources/pack_local_datasource.dart';
import '../../packs/data/repositories/pack_repository_impl.dart';
import '../../packs/domain/pack.dart';
import '../../promotions/data/datasources/combo_local_datasource.dart';
import '../../promotions/data/datasources/promotion_local_datasource.dart';
import '../../promotions/data/repositories/combo_repository_impl.dart';
import '../../promotions/data/repositories/promotion_repository_impl.dart';
import '../../promotions/domain/combo.dart';
import '../../promotions/domain/combo_marks.dart';
import '../../promotions/domain/promotion.dart';

/// Todo lo que la caja necesita para vender, leído de una vez.
class SalesCatalog {
  const SalesCatalog._({
    required this.products,
    required this.packs,
    required this.promotions,
    required this.combos,
    required this.comboMarks,
    required this.categories,
  });

  final List<Product> products;
  final List<Pack> packs;
  final Map<int, Promotion> promotions;

  /// Solo los completos: a medias no se pueden vender.
  final List<Combo> combos;

  /// Letra de los combos de cada producto, la misma que en Ofertas.
  final Map<int, List<ComboMark>> comboMarks;

  /// Solo categorías con algún producto a la venta.
  final List<ProductCategory> categories;

  static Future<SalesCatalog> load() async {
    final products = await ProductRepositoryImpl(ProductLocalDatasource())
        .getProducts();
    final packs = await PackRepositoryImpl(PackLocalDatasource()).getPacks();
    final promotions = await PromotionRepositoryImpl(PromotionLocalDatasource())
        .getPromotions();
    final combos = await ComboRepositoryImpl(ComboLocalDatasource())
        .getCombos();
    final categories = await CategoryRepositoryImpl(CategoryLocalDatasource())
        .getCategories();
    final used = {for (final p in products) p.categoryId};
    return SalesCatalog._(
      products: products,
      packs: packs,
      promotions: {for (final p in promotions) p.id!: p},
      combos: combos.where((c) => c.isComplete).toList(),
      comboMarks: comboMarksByProduct(combos, onlyComplete: true),
      categories: categories.where((c) => used.contains(c.id)).toList(),
    );
  }
}
