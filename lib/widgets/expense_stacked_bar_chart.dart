import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/expense_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ExpenseGroupedBarChart extends StatefulWidget {
  const ExpenseGroupedBarChart({super.key});

  @override
  State<ExpenseGroupedBarChart> createState() => _ExpenseGroupedBarChartState();
}

class _ExpenseGroupedBarChartState extends State<ExpenseGroupedBarChart> {
  final ExpenseService _expenseService = ExpenseService();
  Map<String, Map<String, double>> _monthlyCategoryTotals = {};
  bool _isLoading = true;
  List<String> _categories = [];
  List<String> _months = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final monthlyTotals =
        await _expenseService.getMonthlyExpenseByCategory(userId);
    setState(() {
      _monthlyCategoryTotals = {};
      _categories = [];
      _months = monthlyTotals.keys.toList()..sort();
      for (final month in _months) {
        final catMap = monthlyTotals[month] as Map<String, double>;
        _monthlyCategoryTotals[month] = catMap;
        _categories.addAll(catMap.keys);
      }
      _categories = _categories.toSet().toList();
      _isLoading = false;
    });
  }

  List<BarChartGroupData> _buildBarGroups() {
    return _months.asMap().entries.map((entry) {
      final monthIdx = entry.key;
      final month = entry.value;
      final catMap = _monthlyCategoryTotals[month] ?? {};
      final rods = _categories.asMap().entries.map((catEntry) {
        final catIdx = catEntry.key;
        final cat = catEntry.value;
        final value = catMap[cat] ?? 0.0;
        return BarChartRodData(
          toY: value,
          color: _categoryColor(cat),
          width: 16, // Wider bars
          borderRadius: BorderRadius.circular(4),
        );
      }).toList();
      return BarChartGroupData(
          x: monthIdx, barRods: rods, barsSpace: 4); // Space between bars
    }).toList();
  }

  Color _categoryColor(String cat) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.brown,
      Colors.pink
    ];
    final idx = _categories.indexOf(cat) % colors.length;
    return colors[idx];
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(
        height: 220,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_months.isEmpty) {
      return const Card(
        margin: EdgeInsets.all(16),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text('Expenses by Category (Monthly)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 20),
              Center(child: Text('No expense data available for this period.')),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Expenses by Category (Monthly)',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: 'Montserrat',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  barGroups: _buildBarGroups(),
                  groupsSpace: 20, // Space between groups
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const monthLabels = [
                            'Jan',
                            'Feb',
                            'Mar',
                            'Apr',
                            'May',
                            'Jun',
                            'Jul',
                            'Aug',
                            'Sep',
                            'Oct',
                            'Nov',
                            'Dec'
                          ];
                          final idx = value.toInt();
                          if (idx < 0 || idx >= _months.length) {
                            return const SizedBox();
                          }
                          final monthInt =
                              int.tryParse(_months[idx].substring(5));
                          if (monthInt == null || monthInt < 1 || monthInt > 12) {
                            return const SizedBox();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(monthLabels[monthInt - 1]),
                          );
                        },
                        reservedSize: 28,
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          if (value == meta.max) {
                            return const SizedBox(); // Avoid top value overlap
                          }
                          String text;
                          if (value >= 1000) {
                            text =
                                '${(value / 1000).toStringAsFixed(1).replaceAll('.0', '')}K';
                          } else {
                            text = value.toInt().toString();
                          }
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            space: 8,
                            child: Text(text,
                                style: const TextStyle(fontSize: 10)),
                          );
                        },
                      ),
                    ),
                    rightTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  barTouchData: BarTouchData(enabled: true),
                  maxY: _monthlyCategoryTotals.values
                          .expand((catMap) => catMap.values)
                          .fold<double>(0.0, (prev, e) => e > prev ? e : prev) +
                      100,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: _categories
                  .map((cat) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                              width: 16,
                              height: 16,
                              color: _categoryColor(cat)),
                          const SizedBox(width: 4),
                          Text(cat),
                        ],
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
