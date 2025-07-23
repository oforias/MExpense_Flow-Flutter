import 'package:flutter/material.dart';
import '../services/expense_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardSummary extends StatefulWidget {
  const DashboardSummary({super.key});

  @override
  State<DashboardSummary> createState() => _DashboardSummaryState();
}

class _DashboardSummaryState extends State<DashboardSummary> {
  final ExpenseService _expenseService = ExpenseService();
  double _total = 0.0;
  double _monthly = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchSummaries();
  }

  Future<void> fetchSummaries() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;

    final total = await _expenseService.getTotalExpenses(userId);
    final monthlyMap = await _expenseService.getMonthlyExpense(userId);
    final now = DateTime.now();
    final key = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final monthly = monthlyMap[key] ?? 0.0;
    setState(() {
      _total = total;
      _monthly = monthly;
      _isLoading = false;
    });
  }

  Widget summaryBox(String title, double amount, Color color, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                'GHS ${amount.toStringAsFixed(2)}',
                style: TextStyle(fontSize: 16, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          )
        : Row(
            children: [
              summaryBox(
                  'Total', _total, Colors.red, Icons.account_balance_wallet),
              summaryBox(
                  'This Month', _monthly, Colors.orange, Icons.calendar_month),
            ],
          );
  }
}
