// lib/models/purchase.dart

// ==================== ENUMS ====================

enum PaymentType { Cash, Credit, Partial }

extension PaymentTypeExtension on PaymentType {
  String get displayName {
    switch (this) {
      case PaymentType.Cash:
        return 'نقدي';
      case PaymentType.Credit:
        return 'آجل';
      case PaymentType.Partial:
        return 'جزئي';
    }
  }

  String get name {
    return toString().split('.').last;
  }

  static PaymentType fromString(String value) {
    return PaymentType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => PaymentType.Cash,
    );
  }
}

enum PurchaseType { Purchase, ReturnPurchase }

extension PurchaseTypeExtension on PurchaseType {
  String get name {
    switch (this) {
      case PurchaseType.Purchase:
        return 'Purchase';
      case PurchaseType.ReturnPurchase:
        return 'ReturnPurchase';
    }
  }

  static PurchaseType fromString(String value) {
    return value == 'ReturnPurchase'
        ? PurchaseType.ReturnPurchase
        : PurchaseType.Purchase;
  }
}

// ==================== PURCHASE MODEL ====================

class Purchase {
  final int? id;
  final DateTime date;
  final PurchaseType type;
  final int? referenceId; // For returns, references original purchase
  final String? supplierName;
  final String? supplierPhone;
  final double remainingAmount;
  final PaymentType paymentType;
  final String? notes;
  final String? imagePath;
  final double discount;
  final DateTime? createdAt;
  final List<PurchaseDetail> items;

  Purchase({
    this.id,
    required this.date,
    this.supplierName,
    this.supplierPhone,
    required this.paymentType,
    required this.remainingAmount,
    this.notes,
    this.imagePath,
    bool? isReturn,
    PurchaseType? type,
    this.referenceId,
    this.discount = 0.0,
    this.createdAt,
    List<PurchaseDetail>? items,
  })  : type = type ??
            (isReturn == true
                ? PurchaseType.ReturnPurchase
                : PurchaseType.Purchase),
        items = items ?? [];

  // Getters
  bool get isReturn => type == PurchaseType.ReturnPurchase;
  bool get isPaid => remainingAmount <= 0;
  bool get isPartiallyPaid =>
      remainingAmount > 0 && remainingAmount < totalAmount;

  // Calculate total amount from items
  double get totalAmount {
    if (items.isEmpty) return 0.0;
    final subtotal = items.fold(0.0, (sum, item) => sum + (item.quantity * item.price));
    final result = subtotal - discount;
    return (result.isNaN || result.isInfinite) ? 0.0 : result;
  }

  // Get total amount before discount
  double get subtotal {
    return items.fold(0.0, (sum, item) => sum + item.total);
  }

  // Get paid amount
  double get paidAmount => totalAmount - remainingAmount;

  // From Database Map
  factory Purchase.fromMap(Map<String, dynamic> map) {
    return Purchase(
      id: (map['Id'] ?? map['id']) as int?,
      date: map['Date'] != null ? DateTime.parse(map['Date']) : DateTime.now(),
      type: map['Type'] != null
          ? PurchaseTypeExtension.fromString(map['Type'])
          : PurchaseType.Purchase,
      referenceId: (map['ReferenceId'] ?? map['reference_id']) as int?,
      supplierName: map['SupplierName'] ?? map['supplier_name'],
      supplierPhone: map['SupplierPhone'] ?? map['supplier_phone'],
      remainingAmount:
          _toDouble(map['RemainingAmount'] ?? map['remaining_amount']),
      paymentType: PaymentTypeExtension.fromString(
          map['PaymentType'] ?? map['payment_type'] ?? 'Cash'),
      notes: map['Notes'] ?? map['notes'],
      imagePath: map['ImagePath'] ?? map['image_path'],
      discount: _toDouble(map['Discount'] ?? map['discount']),
      createdAt:
          map['CreatedAt'] != null ? DateTime.parse(map['CreatedAt']) : null,
    );
  }

  // To Database Map
  Map<String, dynamic> toMap() {
    return {
      'Id': id,
      'Type': type.name,
      'ReferenceId': referenceId,
      'Date': date.toIso8601String(),
      'SupplierName': supplierName,
      'SupplierPhone': supplierPhone,
      'TotalAmount': totalAmount, // Using the getter
      'RemainingAmount': remainingAmount,
      'Discount': discount,
      'PaymentType': paymentType.name,
      'Notes': notes,
      'ImagePath': imagePath,
    };
  }

  // Helper to convert any number to double
  static double _toDouble(dynamic value) {
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // Copy with
  Purchase copyWith({
    int? id,
    DateTime? date,
    String? supplierName,
    String? supplierPhone,
    double? remainingAmount,
    PaymentType? paymentType,
    String? notes,
    String? imagePath,
    bool? isReturn,
    PurchaseType? type,
    int? referenceId,
    double? discount,
    DateTime? createdAt,
    List<PurchaseDetail>? items,
  }) {
    return Purchase(
      id: id ?? this.id,
      date: date ?? this.date,
      supplierName: supplierName ?? this.supplierName,
      supplierPhone: supplierPhone ?? this.supplierPhone,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      paymentType: paymentType ?? this.paymentType,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      type: type ??
          (isReturn != null
              ? (isReturn ? PurchaseType.ReturnPurchase : PurchaseType.Purchase)
              : this.type),
      referenceId: referenceId ?? this.referenceId,
      discount: discount ?? this.discount,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }

  @override
  String toString() {
    return 'Purchase{id: $id, date: $date, type: ${type.name}, supplier: $supplierName, total: $totalAmount, remaining: $remainingAmount}';
  }
}

// ==================== PURCHASE DETAIL MODEL ====================

class PurchaseDetail {
  final int? id;
  final int? purchaseId;
  final int productId;
  final String productName;
  final String? productBarcode;
  final double quantity;
  final double price;
  final String? notes;

  PurchaseDetail({
    this.id,
    this.purchaseId,
    required this.productId,
    required this.productName,
    this.productBarcode,
    required this.quantity,
    required this.price,
    this.notes,
  });

  // Calculate line total
  double get total => quantity * price;

  // From Database Map
  factory PurchaseDetail.fromMap(Map<String, dynamic> map) {
    return PurchaseDetail(
      id: map['Id'] as int?,
      purchaseId: map['PurchaseId'] as int?,
      productId: (map['ProductId'] as int?) ?? 0,
      productName: map['ProductName'] as String? ?? 'منتج غير معروف',
      productBarcode: map['ProductBarcode'] as String?,
      quantity: _toDouble(map['Quantity']),
      price: _toDouble(map['Price']),
      notes: map['Notes'] as String?,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // To Database Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'Id': id,
      if (purchaseId != null) 'PurchaseId': purchaseId,
      'ProductId': productId,
      'Quantity': quantity,
      'Price': price,
    };
  }

  // Copy with
  PurchaseDetail copyWith({
    int? id,
    int? purchaseId,
    int? productId,
    String? productName,
    String? productBarcode,
    double? quantity,
    double? price,
    String? notes,
  }) {
    return PurchaseDetail(
      id: id ?? this.id,
      purchaseId: purchaseId ?? this.purchaseId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productBarcode: productBarcode ?? this.productBarcode,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'PurchaseDetail{id: $id, product: $productName, qty: $quantity, price: $price, total: $total}';
  }
}

// ==================== PURCHASE PAYMENT MODEL ====================

class PurchasePayment {
  final int? id;
  final int purchaseId;
  final DateTime date;
  final double amount;
  final String paymentMethod;
  final String? notes;
  final DateTime? createdAt;

  PurchasePayment({
    this.id,
    required this.purchaseId,
    required this.date,
    required this.amount,
    this.paymentMethod = 'Cash',
    this.notes,
    this.createdAt,
  });

  // From Database Map
  factory PurchasePayment.fromMap(Map<String, dynamic> map) {
    return PurchasePayment(
      id: map['Id'] as int?,
      purchaseId: map['PurchaseId'] as int,
      date: DateTime.parse(map['Date']),
      amount: (map['Amount'] as num).toDouble(),
      paymentMethod: map['PaymentMethod'] as String? ?? 'Cash',
      notes: map['Notes'] as String?,
      createdAt:
          map['CreatedAt'] != null ? DateTime.parse(map['CreatedAt']) : null,
    );
  }

  // To Database Map
  Map<String, dynamic> toMap() {
    return {
      'Id': id,
      'PurchaseId': purchaseId,
      'Date': date.toIso8601String(),
      'Amount': amount,
      'PaymentMethod': paymentMethod,
      'Notes': notes,
    };
  }

  @override
  String toString() {
    return 'PurchasePayment{id: $id, purchaseId: $purchaseId, amount: $amount, method: $paymentMethod, date: $date}';
  }
}
