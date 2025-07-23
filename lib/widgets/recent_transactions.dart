import 'package:flutter/material.dart';
import '../services/expense_service.dart';
import '../models/expense.dart';

class RecentTransactions extends StatefulWidget {
  const RecentTransactions({super.key});

  @override
  State<RecentTransactions> createState() => _RecentTransactionsState();
}

class _RecentTransactionsState extends State<RecentTransactions> {
  final ExpenseService _expenseService = ExpenseService();
  List<Expense> _recentExpenses = [];
  bool _isLoading = true;

  final Map<String, IconData> _categoryIcons = {
    'Food': Icons.fastfood,
    'Transport': Icons.directions_car,
    'Shopping': Icons.shopping_bag,
    'Health': Icons.local_hospital,
    'Entertainment': Icons.movie,
    'Education': Icons.school,
    'Bills': Icons.receipt,
    'Others': Icons.category,
  };

  @override
  void initState() {
    super.initState();
    fetchRecent();
  }

  Future<void> fetchRecent() async {
    final expenses =
        await _expenseService.getRecentExpenses(limit: 5); // Add this method
    setState(() {
      _recentExpenses = expenses;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Expenses',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ..._recentExpenses.map(
                    (expense) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _categoryIcons[expense.category] ?? Icons.category,
                        color: Theme.of(context).primaryColor,
                      ),
                      title: Text((expense.description.isNotEmpty == true)
                          ? expense.description
                          : expense.category),
                      subtitle: Text(expense.category ?? 'Uncategorized'),
                      trailing: Text(
                        '- GHS ${expense.amount.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
