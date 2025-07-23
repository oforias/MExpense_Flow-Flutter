import 'package:cloud_firestore/cloud_firestore.dart';

class Income {
  final String? id;
  final String description;
  final String? category;
  final double? amount;
  final DateTime? date;

  Income(
      {this.id,
      required this.description,
      this.category,
      this.amount,
      this.date});

  factory Income.fromFirestore(Map<String, dynamic> data) {
    return Income(
      id: data['id'],
      description: data['description'] ?? '',
      category: data['category'],
      amount: (data['amount'] ?? 0).toDouble(),
      date: (data['date'] is Timestamp)
          ? (data['date'] as Timestamp).toDate()
          : (data['date'] is String ? DateTime.tryParse(data['date']) : null),
    );
  }

  factory Income.fromMap(String id, Map<String, dynamic> data) {
    return Income(
      id: id,
      description: data['description'] ?? '',
      category: data['category'],
      amount: (data['amount'] ?? 0).toDouble(),
      date: (data['date'] is Timestamp)
          ? (data['date'] as Timestamp).toDate()
          : (data['date'] is String ? DateTime.tryParse(data['date']) : null),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'category': category,
      'amount': amount,
      'date': date?.toIso8601String(),
    };
  }
}
