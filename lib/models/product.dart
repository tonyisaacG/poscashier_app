import 'sale.dart';

class Product {
  final int? id;
  final String barcode;
  final String name;
  final double quantity;
  final double costPrice;
  final double salePrice;
  final double minQuantity;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    this.id,
    required this.barcode,
    required this.name,
    this.quantity = 0,
    this.costPrice = 0,
    this.salePrice = 0,
    this.minQuantity = 0,
    this.createdAt,
    this.updatedAt,
  });

  // Calculate profit margin
  double get profitMargin => salePrice - costPrice;
  double get profitPercentage => 
      costPrice > 0 ? ((profitMargin / costPrice) * 100) : 0;

  // Check if stock is low
  bool get isLowStock => quantity <= minQuantity;

  // Convert to Map for database
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'Id': id,
      'Barcode': barcode,
      'Name': name,
      'Quantity': quantity,
      'CostPrice': costPrice,
      'SalePrice': salePrice,
      'MinQuantity': minQuantity,
      if (updatedAt != null) 'UpdatedAt': updatedAt!.toIso8601String(),
    };
  }

  // Create from Map
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['Id'],
      barcode: map['Barcode'] ?? '',
      name: map['Name'] ?? 'بدون اسم',
      quantity: _toDouble(map['Quantity']),
      costPrice: _toDouble(map['CostPrice']),
      salePrice: _toDouble(map['SalePrice']),
      minQuantity: _toDouble(map['MinQuantity']),
      createdAt: map['CreatedAt'] != null ? DateTime.parse(map['CreatedAt']) : null,
      updatedAt: map['UpdatedAt'] != null ? DateTime.parse(map['UpdatedAt']) : null,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // Convert to SaleDetail
  SaleDetail toSaleDetail() {
    return SaleDetail(
      productId: id ?? 0,
      productName: name,
      productBarcode: barcode,
      quantity: 1, // Default quantity is 1 when adding to sale
      price: salePrice,
    );
  }

  // Copy with method
  Product copyWith({
    int? id,
    String? barcode,
    String? name,
    double? quantity,
    double? costPrice,
    double? salePrice,
    double? minQuantity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      costPrice: costPrice ?? this.costPrice,
      salePrice: salePrice ?? this.salePrice,
      minQuantity: minQuantity ?? this.minQuantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          barcode == other.barcode;

  @override
  int get hashCode => id.hashCode ^ barcode.hashCode;
}
