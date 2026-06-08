// ============================================
// USER MODEL
// ============================================
class User {
  final String id;
  final String username;
  final String fullName;
  final String role; // 'owner' or 'seller'
  final String phone;
  final String password;
  final bool isActive;
  final int createdAt;
  final int? lastLogin;

  User({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.phone,
    required this.password,
    required this.isActive,
    required this.createdAt,
    this.lastLogin,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      username: map['username'] ?? map['email'] ?? '',
      fullName: map['full_name'],
      role: map['role'],
      phone: map['phone'] ?? '',
      password: map['password'] ?? '',
      isActive: map['is_active'] == 1,
      createdAt: map['created_at'],
      lastLogin: map['last_login'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'role': role,
      'phone': phone,
      'password': password,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
      'last_login': lastLogin,
    };
  }
}

// ============================================
// PRODUCT MODEL
// ============================================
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
  final int createdAt;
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
      createdAt: map['created_at'],
      updatedAt: map['updated_at'],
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
}

// ============================================
// SALE MODEL
// ============================================
class Sale {
  final String id;
  final String transactionId;
  final String salespersonId;
  final String? customerName;
  final String? customerPhone;
  final String paymentMethod;
  final double totalAmount;
  final String? notes;
  final bool synced;
  final int createdAt;

  Sale({
    required this.id,
    required this.transactionId,
    required this.salespersonId,
    this.customerName,
    this.customerPhone,
    required this.paymentMethod,
    required this.totalAmount,
    this.notes,
    required this.synced,
    required this.createdAt,
  });

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'],
      transactionId: map['transaction_id'],
      salespersonId: map['salesperson_id'],
      customerName: map['customer_name'],
      customerPhone: map['customer_phone'],
      paymentMethod: map['payment_method'],
      totalAmount: (map['total_amount'] as num).toDouble(),
      notes: map['notes'],
      synced: map['synced'] == 1,
      createdAt: map['created_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'transaction_id': transactionId,
      'salesperson_id': salespersonId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'payment_method': paymentMethod,
      'total_amount': totalAmount,
      'notes': notes,
      'synced': synced ? 1 : 0,
      'created_at': createdAt,
    };
  }
}

// ============================================
// SALE ITEM MODEL
// ============================================
class SaleItem {
  final String id;
  final String saleId;
  final String productId;
  final int quantity;
  final double unitPriceAtSale;
  final String discountType;
  final double discountValue;
  final double subtotal;
  final double total;

  SaleItem({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.quantity,
    required this.unitPriceAtSale,
    required this.discountType,
    required this.discountValue,
    required this.subtotal,
    required this.total,
  });

  factory SaleItem.fromMap(Map<String, dynamic> map) {
    return SaleItem(
      id: map['id'],
      saleId: map['sale_id'],
      productId: map['product_id'],
      quantity: map['quantity'],
      unitPriceAtSale: (map['unit_price_at_sale'] as num).toDouble(),
      discountType: map['discount_type'],
      discountValue: (map['discount_value'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
      total: (map['total'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sale_id': saleId,
      'product_id': productId,
      'quantity': quantity,
      'unit_price_at_sale': unitPriceAtSale,
      'discount_type': discountType,
      'discount_value': discountValue,
      'subtotal': subtotal,
      'total': total,
    };
  }
}

// ============================================
// STOCK ADJUSTMENT MODEL
// ============================================
class StockAdjustment {
  final String id;
  final String productId;
  final int quantityChange;
  final int previousStock;
  final int newStock;
  final String reason;
  final String? notes;
  final String userId;
  final int createdAt;

  StockAdjustment({
    required this.id,
    required this.productId,
    required this.quantityChange,
    required this.previousStock,
    required this.newStock,
    required this.reason,
    this.notes,
    required this.userId,
    required this.createdAt,
  });

  factory StockAdjustment.fromMap(Map<String, dynamic> map) {
    return StockAdjustment(
      id: map['id'],
      productId: map['product_id'],
      quantityChange: map['quantity_change'],
      previousStock: map['previous_stock'],
      newStock: map['new_stock'],
      reason: map['reason'],
      notes: map['notes'],
      userId: map['user_id'],
      createdAt: map['created_at'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'product_id': productId,
      'quantity_change': quantityChange,
      'previous_stock': previousStock,
      'new_stock': newStock,
      'reason': reason,
      'notes': notes,
      'user_id': userId,
      'created_at': createdAt,
    };
  }
}
