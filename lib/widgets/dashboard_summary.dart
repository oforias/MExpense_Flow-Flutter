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
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [ 
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 36),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurface,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'GHS ${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: color,
                  letterSpacing: 0.5,
                ),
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
        : Card(
            elevation: 6,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            color: Theme.of(context).cardColor,
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              child: Row(
                children: [
                  summaryBox(
                    'Total', _total, const Color(0xFF7E57C2), Icons.account_balance_wallet),
                  summaryBox(
                    'This Month', _monthly, const Color(0xFF42A5F5), Icons.calendar_month),
                ],
              ),
            ),
          );
  }
}
