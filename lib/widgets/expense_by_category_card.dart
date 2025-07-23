import 'package:flutter/material.dart';
import '../services/expense_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ExpenseByCategoryCard extends StatefulWidget {
  const ExpenseByCategoryCard({super.key});

  @override
  State<ExpenseByCategoryCard> createState() => _ExpenseByCategoryCardState();
}

class _ExpenseByCategoryCardState extends State<ExpenseByCategoryCard> {
  final ExpenseService _expenseService = ExpenseService();
  Map<String, double> _categoryTotals = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCategoryTotals();
  }

  Future<void> fetchCategoryTotals() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final totals = await _expenseService.getExpenseByCategory(userId);
    setState(() {
      _categoryTotals = totals;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Expenses by Category',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ..._categoryTotals.entries.map((entry) => ListTile(
                        title: Text(entry.key),
                        trailing: Text(
                          'GHS ${entry.value.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )),
                ],
              ),
      ),
    );
  }
}
