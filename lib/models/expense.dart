class Expense {
  final int? id;
  final String type;
  final double amount;
  final String? notes;
  final DateTime date;
  final DateTime? createdAt;

  Expense({
    this.id,
    required this.type,
    required this.amount,
    this.notes,
    required this.date,
    this.createdAt,
  });

  // Convert Expense to Map (for SQLite)
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'Type': type,
      'Amount': amount,
      'Notes': notes,
      'Date': date.toIso8601String(),
      if (createdAt != null) 'CreatedAt': createdAt!.toIso8601String(),
    };
    if (id != null) map['Id'] = id;
    return map;
  }

  // Create Expense from Map
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['Id'],
      type: map['Type'],
      amount: (map['Amount'] as num).toDouble(),
      notes: map['Notes'],
      date: DateTime.parse(map['Date']),
      createdAt: map['CreatedAt'] != null ? DateTime.parse(map['CreatedAt']) : null,
    );
  }

  Expense copyWith({
    int? id,
    String? type,
    double? amount,
    String? notes,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
