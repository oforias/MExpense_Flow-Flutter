import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/income_services.dart';
import 'package:firebase_auth/firebase_auth.dart';

class IncomeCategoryBreakdown extends StatefulWidget {
  const IncomeCategoryBreakdown({super.key});

  @override
  State<IncomeCategoryBreakdown> createState() =>
      _IncomeCategoryBreakdownState();
}

class _IncomeCategoryBreakdownState extends State<IncomeCategoryBreakdown> {
  final IncomeService _incomeService = IncomeService();
  Map<String, double> _categoryTotals = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBreakdown();
  }

  Future<void> loadBreakdown() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final data = await _incomeService.getIncomeByCategory(uid);
    setState(() {
      _categoryTotals = data;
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
                    'Income Breakdown by Category',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 250,
                    child: PieChart(
                      PieChartData(
                        sections: _categoryTotals.entries.map((entry) {
                          final color = Colors.primaries[
                              _categoryTotals.keys.toList().indexOf(entry.key) %
                                  Colors.primaries.length];
                          return PieChartSectionData(
                            value: entry.value,
                            title:
                                '${entry.key} \n${entry.value.toStringAsFixed(1)}',
                            color: color,
                            radius: 60,
                            titleStyle: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold),
                          );
                        }).toList(),
                        sectionsSpace: 2,
                        centerSpaceRadius: 30,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
