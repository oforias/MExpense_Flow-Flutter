import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/budget.dart';

class BudgetService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  FirebaseFirestore get db => _db;

  Future<List<Budget>> getBudgets() async {
    final snapshot = await _db.collection('budgets').get();
    return snapshot.docs
        .map((doc) => Budget(
              id: doc.id,
              category: doc['category'],
              amount: (doc['amount'] as num).toDouble(),
            ))
        .toList();
  }

  Future<void> addBudget(Budget budget) async {
    await _db.collection('budgets').add({
      'category': budget.category,
      'amount': budget.amount,
    });
  }

  Future<void> addBudgetForUser(
      String userId, String category, double amount) async {
    await _db.collection('users').doc(userId).collection('budgets').add({
      'category': category,
      'amount': amount,
    });
  }

  Future<List<Budget>> getBudgetsForUser(String userId) async {
    final snapshot =
        await _db.collection('users').doc(userId).collection('budgets').get();
    return snapshot.docs
        .map((doc) => Budget(
              id: doc.id,
              category: doc['category'],
              amount: (doc['amount'] as num).toDouble(),
            ))
        .toList();
  }

  Future<void> resetBudgets(String userId) async {
    final budgetsRef = db
        .collection('users')
        .doc(userId)
        .collection('budgets');

    final snapshot = await budgetsRef.get();

    for (var doc in snapshot.docs) {
      await doc.reference.delete(); // Deletes each budget document
    }
  }
}
