import 'dart:typed_data'; // <-- IMPORTANTE: Necesario para Uint8List

import '../domain/product.dart';

/// Producto tal como se guarda en la tabla `products`.
class ProductModel extends Product {
  ProductModel({
    super.id,
    required super.name,
    required super.units,
    required super.price,
    required super.cost,
    super.imagePath,
    super.imageBytes, // <-- NUEVO
    super.promotionId,
    super.isActive,
    super.categoryId,
    super.barcode,
    super.isService,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      units: map['units'] as int,
      price: (map['price'] as num).toDouble(),
      cost: (map['cost'] as num).toDouble(),
      imagePath: map['image_path'] as String?,
      imageBytes: map['image_bytes'] as Uint8List?,
      promotionId: map['promotion_id'] as int?,
      isActive: (map['is_active'] as int? ?? 1) == 1, // Lee de SQLite
      categoryId: map['category_id'] as int?,
      barcode: map['barcode'] as String?,
      isService: (map['is_service'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      // Un servicio no tiene stock: así nunca suma en el almacén (INV-016)
      'units': isService ? 0 : units,
      'price': price,
      'cost': cost,
      'image_path': imagePath,
      'image_bytes': imageBytes, // <--- ¿Estás seguro de que aquí dice exactamente 'image_bytes'?
      'promotion_id': promotionId,
      'is_active': isActive ? 1 : 0,
      'category_id': categoryId,
      'barcode': barcode,
      'is_service': isService ? 1 : 0,
    };
  }
}
