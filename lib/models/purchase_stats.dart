class PurchaseStats {
  final int totalCount;
  final double totalAmount;
  final double remainingAmount;
  final int creditCount;
  final double averagePurchase;
  final DateTime? lastUpdated;

  PurchaseStats({
    required this.totalCount,
    required this.totalAmount,
    required this.remainingAmount,
    required this.creditCount,
    required this.averagePurchase,
    this.lastUpdated,
  });

  factory PurchaseStats.fromMap(Map<String, dynamic> map) {
    return PurchaseStats(
      totalCount: (map['totalCount'] ?? 0) as int,
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      remainingAmount: (map['remainingAmount'] ?? 0).toDouble(),
      creditCount: (map['creditCount'] ?? 0) as int,
      averagePurchase: (map['averagePurchase'] ?? 0).toDouble(),
      lastUpdated: map['lastUpdated'] != null 
          ? DateTime.parse(map['lastUpdated'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalCount': totalCount,
      'totalAmount': totalAmount,
      'remainingAmount': remainingAmount,
      'creditCount': creditCount,
      'averagePurchase': averagePurchase,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }

  // Helper getters
  double get paidAmount => totalAmount - remainingAmount;
  double get paidPercentage => totalAmount > 0 
      ? (paidAmount / totalAmount).clamp(0.0, 1.0) 
      : 0.0;
  
  double get remainingPercentage => 1.0 - paidPercentage;
  
  // Copy with
  PurchaseStats copyWith({
    int? totalCount,
    double? totalAmount,
    double? remainingAmount,
    int? creditCount,
    double? averagePurchase,
    DateTime? lastUpdated,
  }) {
    return PurchaseStats(
      totalCount: totalCount ?? this.totalCount,
      totalAmount: totalAmount ?? this.totalAmount,
      remainingAmount: remainingAmount ?? this.remainingAmount,
      creditCount: creditCount ?? this.creditCount,
      averagePurchase: averagePurchase ?? this.averagePurchase,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
