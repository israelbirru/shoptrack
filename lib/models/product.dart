class Product {
  final String id;
  final String sku;
  final String name;
  final String category;
  final double costPrice;
  final double sellingPrice;
  final int stock;
  final int lowStockThreshold;
  final String? imageUrl;
  final String? description;
  final bool isActive;
  final int createdAt; // Unix timestamp
  final int updatedAt;

  Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.costPrice,
    required this.sellingPrice,
    required this.stock,
    required this.lowStockThreshold,
    this.imageUrl,
    this.description,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isLowStock => stock > 0 && stock <= lowStockThreshold;
  bool get isOutOfStock => stock == 0;

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      sku: map['sku'],
      name: map['name'],
      category: map['category'],
      costPrice: (map['cost_price'] as num).toDouble(),
      sellingPrice: (map['selling_price'] as num).toDouble(),
      stock: map['stock'] as int,
      lowStockThreshold: map['low_stock_threshold'] as int,
      imageUrl: map['image_url'],
      description: map['description'],
      isActive: map['is_active'] == 1,
      createdAt: map['created_at'] as int,
      updatedAt: map['updated_at'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sku': sku,
      'name': name,
      'category': category,
      'cost_price': costPrice,
      'selling_price': sellingPrice,
      'stock': stock,
      'low_stock_threshold': lowStockThreshold,
      'image_url': imageUrl,
      'description': description,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Product copyWith({
    String? name,
    String? category,
    double? costPrice,
    double? sellingPrice,
    int? stock,
    int? lowStockThreshold,
    String? imageUrl,
    String? description,
    bool? isActive,
    int? updatedAt,
  }) {
    return Product(
      id: id,
      sku: sku,
      name: name ?? this.name,
      category: category ?? this.category,
      costPrice: costPrice ?? this.costPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      stock: stock ?? this.stock,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      imageUrl: imageUrl ?? this.imageUrl,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }
}
