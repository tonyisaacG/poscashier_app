// lib/models/sale.dart

enum SaleType { Sale, ReturnSale }

enum PaymentType { Cash, Credit, Partial }

class Sale {
  final int? id;
  final SaleType type;
  final int? referenceId; // For return sales, links to original sale
  final DateTime? date;
  final String? customerName;
  final String? customerPhone;
  final double? totalAmount;
  final double? remainingAmount;
  final double? discount;
  final PaymentType paymentType;
  final String? notes;
  final String? imagePath;
  final DateTime? createdAt;
  final List<SaleDetail>? items;
  final List<SalePayment>? payments;

  Sale({
    this.id,
    this.type = SaleType.Sale,
    this.referenceId,
    this.date,
    this.customerName,
    this.customerPhone,
    this.totalAmount,
    this.remainingAmount,
    this.discount = 0,
    this.paymentType = PaymentType.Cash,
    this.notes,
    this.imagePath,
    this.createdAt,
    this.items,
    this.payments,
  });

  bool get isReturn => type == SaleType.ReturnSale;
  bool get isPaid => (remainingAmount ?? 0) <= 0;
  bool get isPartiallyPaid => (remainingAmount ?? 0) > 0 && (remainingAmount ?? 0) < (totalAmount ?? 0);
  double get paidAmount => (totalAmount ?? 0) - (remainingAmount ?? 0);

  Sale copyWith({
    int? id,
    SaleType? type,
    int? referenceId,
    DateTime? date,
    String? customerName,
    String? customerPhone,
    double? totalAmount,
    double? remainingAmount,
    double? discount,
    PaymentType? paymentType,
    String? notes,
    String? imagePath,
    DateTime? createdAt,
    List<SaleDetail>? items,
    List<SalePayment>? payments,
  }) {
    return Sale(
      id: id ?? this.id,
      type: type ?? this.type,
      referenceId: referenceId ?? this.referenceId,
      date: date ?? this.date,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      totalAmount: totalAmount ?? this.totalAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      discount: discount ?? this.discount,
      paymentType: paymentType ?? this.paymentType,
      notes: notes ?? this.notes,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
      payments: payments ?? this.payments,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'Id': id,
      'Type': type == SaleType.Sale ? 'Sale' : 'ReturnSale',
      if (referenceId != null) 'ReferenceId': referenceId,
      'Date': date?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'CustomerName': customerName,
      'CustomerPhone': customerPhone,
      'TotalAmount': totalAmount ?? 0,
      'RemainingAmount': remainingAmount ?? 0,
      'Discount': discount ?? 0,
      'PaymentType': paymentType == PaymentType.Cash
          ? 'Cash'
          : paymentType == PaymentType.Credit
              ? 'Credit'
              : 'Partial',
      'Notes': notes,
      'ImagePath': imagePath,
      if (createdAt != null) 'CreatedAt': createdAt!.toIso8601String(),
    };
  }

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['Id'] as int?,
      type: map['Type'] == 'ReturnSale' ? SaleType.ReturnSale : SaleType.Sale,
      referenceId: map['ReferenceId'] as int?,
      date: map['Date'] != null ? DateTime.parse(map['Date'] as String) : null,
      customerName: map['CustomerName'] as String?,
      customerPhone: map['CustomerPhone'] as String?,
      totalAmount: _toDouble(map['TotalAmount']),
      remainingAmount: _toDouble(map['RemainingAmount']),
      discount: _toDouble(map['Discount']),
      paymentType: map['PaymentType'] == 'Cash'
          ? PaymentType.Cash
          : map['PaymentType'] == 'Credit'
              ? PaymentType.Credit
              : PaymentType.Partial,
      notes: map['Notes'] as String?,
      imagePath: map['ImagePath'] as String?,
      createdAt: map['CreatedAt'] != null
          ? DateTime.parse(map['CreatedAt'] as String)
          : null,
      payments: map['Payments'] != null
          ? (map['Payments'] as List)
              .map((e) => SalePayment.fromMap(e))
              .toList()
          : null,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class SaleDetail {
  final int? id;
  final int? saleId;
  final int productId;
  final String? productName;
  final String? productBarcode;
  final double quantity;
  final double price;

  SaleDetail({
    this.id,
    this.saleId,
    required this.productId,
    this.productName,
    this.productBarcode,
    required this.quantity,
    required this.price,
  });

  double get total => quantity * price;

  SaleDetail copyWith({
    int? id,
    int? saleId,
    int? productId,
    String? productName,
    String? productBarcode,
    double? quantity,
    double? price,
  }) {
    return SaleDetail(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productBarcode: productBarcode ?? this.productBarcode,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'Id': id,
      if (saleId != null) 'SaleId': saleId,
      'ProductId': productId,
      'Quantity': quantity,
      'Price': price,
    };
  }

  factory SaleDetail.fromMap(Map<String, dynamic> map) {
    return SaleDetail(
      id: map['Id'] as int?,
      saleId: map['SaleId'] as int?,
      productId: map['ProductId'] as int,
      productName: map['ProductName'] as String?,
      productBarcode: map['ProductBarcode'] as String?,
      quantity: _toDouble(map['Quantity']),
      price: _toDouble(map['Price']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class SalePayment {
  final int? id;
  final int saleId;
  final DateTime date;
  final double amount;
  final String paymentMethod;
  final String? notes;
  final DateTime? createdAt;

  SalePayment({
    this.id,
    required this.saleId,
    required this.date,
    required this.amount,
    required this.paymentMethod,
    this.notes,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'Id': id,
      'SaleId': saleId,
      'Date': date.toIso8601String(),
      'Amount': amount,
      'PaymentMethod': paymentMethod,
      'Notes': notes,
      if (createdAt != null) 'CreatedAt': createdAt!.toIso8601String(),
    };
  }

  factory SalePayment.fromMap(Map<String, dynamic> map) {
    return SalePayment(
      id: map['Id'] as int?,
      saleId: map['SaleId'] as int,
      date: DateTime.parse(map['Date'] as String),
      amount: _toDouble(map['Amount']),
      paymentMethod: map['PaymentMethod'] as String,
      notes: map['Notes'] as String?,
      createdAt: map['CreatedAt'] != null
          ? DateTime.parse(map['CreatedAt'] as String)
          : null,
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}
