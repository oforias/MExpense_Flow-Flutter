import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/income.dart'; // Make sure this model exists

class IncomeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addIncome({
    required String description,
    required double amount,
    required String category,
    required DateTime date,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db.collection('users').doc(uid).collection('income').add({
      'description': description,
      'amount': amount,
      'category': category,
      'timestamp': Timestamp.fromDate(date),
    });
  }

  Stream<QuerySnapshot> getIncome() {
    final uid = _auth.currentUser?.uid;
    return _db
        .collection('users')
        .doc(uid)
        .collection('income')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<List<Income>> getAllIncome(String userId) async {
    final snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('income')
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Income.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<double> getTotalIncome(String userId) async {
    final income = await getAllIncome(userId);
    return income.fold<double>(0.0, (sum, item) => sum + (item.amount ?? 0));
  }

  Future<Map<String, double>> getMonthlyIncome(String userId) async {
    final snapshot =
        await _db.collection('users').doc(userId).collection('income').get();
    final Map<String, double> monthlyTotals = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final date = (data['timestamp'] as Timestamp).toDate();
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      final amount = (data['amount'] as num).toDouble();
      monthlyTotals[key] = (monthlyTotals[key] ?? 0) + amount;
    }
    return monthlyTotals;
  }

  Future<Map<String, Map<String, double>>> getMonthlyIncomeByCategory(
      String userId) async {
    final snapshot =
        await _db.collection('users').doc(userId).collection('income').get();
    final Map<String, Map<String, double>> monthlyCategoryTotals = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final date = (data['timestamp'] as Timestamp).toDate();
      final key = '${date.year}-${date.month.toString().padLeft(2, '0')}';
      final category = data['category'] ?? 'Other';
      final amount = (data['amount'] as num).toDouble();
      monthlyCategoryTotals[key] ??= {};
      monthlyCategoryTotals[key]![category] =
          (monthlyCategoryTotals[key]![category] ?? 0) + amount;
    }
    return monthlyCategoryTotals;
  }

  Future<void> deleteIncome(String incomeId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db
        .collection('users')
        .doc(uid)
        .collection('income')
        .doc(incomeId)
        .delete();
  }

  Future<List<Income>> getRecentIncome({int limit = 5}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('income')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => Income.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<Map<String, double>> getIncomeByCategory(String userId) async {
    final snapshot =
        await _db.collection('users').doc(userId).collection('income').get();
    final Map<String, double> categoryTotals = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final category = data['category'] ?? 'Other';
      final amount = (data['amount'] as num).toDouble();
      categoryTotals[category] = (categoryTotals[category] ?? 0) + amount;
    }
    return categoryTotals;
  }
}
