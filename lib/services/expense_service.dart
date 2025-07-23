import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/expense.dart'; // Adjust the path as needed

class ExpenseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addExpense({
    required String description,
    required double amount,
    required String category,
    required DateTime date,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db.collection('users').doc(uid).collection('expenses').add({
      'description': description,
      'amount': amount,
      'category': category,
      'timestamp': Timestamp.fromDate(date),
    });
  }

  Stream<QuerySnapshot> getExpenses() {
    final uid = _auth.currentUser?.uid;
    return _db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<List<Expense>> getAllExpenses(String userId) async {
    final snapshot = await _db
        .collection('users')
        .doc(userId)
        .collection('expenses')
        .orderBy('timestamp', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => Expense.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<double> getTotalExpenses(String userId) async {
    final expenses = await getAllExpenses(userId);
    return expenses.fold<double>(0.0, (sum, item) => sum + item.amount);
  }

  Future<Map<String, double>> getMonthlyExpense(String userId) async {
    final snapshot =
        await _db.collection('users').doc(userId).collection('expenses').get();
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

  Future<Map<String, Map<String, double>>> getMonthlyExpenseByCategory(
      String userId) async {
    final snapshot =
        await _db.collection('users').doc(userId).collection('expenses').get();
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

  Future<void> deleteExpense(String expenseId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    await _db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .doc(expenseId)
        .delete();
  }

  Future<List<Expense>> getRecentExpenses({int limit = 5}) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];
    final snapshot = await _db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => Expense.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<Map<String, double>> getExpenseByCategory(String userId) async {
    final snapshot =
        await _db.collection('users').doc(userId).collection('expenses').get();
    final Map<String, double> categoryTotals = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final category = data['category'] ?? 'Other';
      final amount = (data['amount'] as num).toDouble();
      categoryTotals[category] = (categoryTotals[category] ?? 0) + amount;
    }
    return categoryTotals;
  }

  // Future<void> migrateExpenseTitleToDescriptionForCurrentUser() async {
  //   final user = FirebaseAuth.instance.currentUser;
  //   if (user == null) {
  //     print('No user logged in');
  //     return;
  //   }
  //   final expensesRef = FirebaseFirestore.instance
  //       .collection('users')
  //       .doc(user.uid)
  //       .collection('expenses');
  //
  //   final snapshot = await expensesRef.get();
  //
  //   for (final doc in snapshot.docs) {
  //     final data = doc.data();
  //     final hasTitle = data.containsKey('title') &&
  //         (data['title'] ?? '').toString().isNotEmpty;
  //     final hasDescription = data.containsKey('description') &&
  //         (data['description'] ?? '').toString().isNotEmpty;
  //
  //     if (hasTitle && !hasDescription) {
  //       await doc.reference.update({
  //         'description': data['title'],
  //         'title': FieldValue.delete(),
  //       });
  //       print('Migrated expense  [33m${doc.id} [0m: title -> description');
  //     }
  //   }
  //   print('Expense migration complete!');
  // }
}
