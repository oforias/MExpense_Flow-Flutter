import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/income_services.dart';
import '../services/expense_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class IncomeVsExpenseChart extends StatefulWidget {
  const IncomeVsExpenseChart({super.key});

  @override
  State<IncomeVsExpenseChart> createState() => _IncomeVsExpenseChartState();
}

class _IncomeVsExpenseChartState extends State<IncomeVsExpenseChart> {
  final IncomeService _incomeService = IncomeService();
  final ExpenseService _expenseService = ExpenseService();

  double _totalIncome = 0;
  double _totalExpenses = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTotals();
  }

  Future<void> loadTotals() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final income = await _incomeService.getTotalIncome(userId);
    final expense = await _expenseService.getTotalExpenses(userId);
    setState(() {
      _totalIncome = income;
      _totalExpenses = expense;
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
                children: [
                  const Text(
                    'Income vs Expenses',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            value: _totalIncome,
                            color: Colors.green,
                            title: 'Income',
                            radius: 60,
                            titleStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          PieChartSectionData(
                            value: _totalExpenses,
                            color: Colors.red,
                            title: 'Expense',
                            radius: 60,
                            titleStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                        sectionsSpace: 4,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Indicator(color: Colors.green, text: 'Income'),
                      SizedBox(width: 16),
                      _Indicator(color: Colors.red, text: 'Expense'),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _Indicator extends StatelessWidget {
  final Color color;
  final String text;

  const _Indicator({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }
}
