class Budget {
  final String id;
  final String category;
  final double amount;

  Budget({required this.id, required this.category, required this.amount});

  factory Budget.fromMap(String id, Map<String, dynamic> data) {
    return Budget(
      id: id,
      category: data['category'] ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'amount': amount,
    };
  }
}
