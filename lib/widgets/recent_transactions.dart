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
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Expenses',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._recentExpenses.map(
                    (expense) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _categoryIcons[expense.category] ?? Icons.category,
                        color: const Color(0xFFE53935),
                        size: 28,
                      ),
                      title: Text(
                        (expense.description.isNotEmpty == true)
                            ? expense.description
                            : expense.category,
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        expense.category ?? 'Uncategorized',
                        style: const TextStyle(fontFamily: 'Montserrat'),
                      ),
                      trailing: Text(
                        '- GHS ${expense.amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xFFE53935),
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
