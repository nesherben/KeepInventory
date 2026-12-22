import 'dart:typed_data'; // <-- IMPORTANTE: Necesario para usar Uint8List

/// Un componente de un pack y cuántas unidades lleva cada pack.
class PackItem {
  final int productId;
  final String? productName;
  final int quantity; // Cantidad que lleva 1 unidad del pack

  /// Coste actual de una unidad del producto (0 si no se ha leído de la BD).
  final double unitCost;

  PackItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    this.unitCost = 0,
  });
}

class Pack {
  final int? id;
  final String name;
  final double price;
  final int units; // <--- Stock de unidades montadas de este pack
  final String? imagePath;
  final Uint8List? imageBytes; // <-- NUEVO: Para el binario de la foto del pack
  final List<PackItem> items;

  /// Código de barras o QR opcional (INV-015); null = sin código.
  final String? barcode;

  Pack({
    this.id,
    required this.name,
    required this.price,
    this.units = 1,
    this.imagePath,
    this.imageBytes, // <-- NUEVO
    required this.items,
    this.barcode,
  });

  /// Lo que cuestan los productos que lleva una unidad del pack.
  double get unitCost => items.fold(0.0, (t, i) => t + i.unitCost * i.quantity);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Pack && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
