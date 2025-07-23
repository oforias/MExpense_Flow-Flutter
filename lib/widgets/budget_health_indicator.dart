import 'package:flutter/material.dart';

class BudgetHealthIndicator extends StatelessWidget {
  final double totalBudget;
  final double totalSpent;

  const BudgetHealthIndicator({
    Key? key,
    required this.totalBudget,
    required this.totalSpent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double percent = totalBudget == 0 ? 0 : totalSpent / totalBudget;
    String status;
    Color color;

    if (totalBudget == 0) {
      status = 'No budget set.';
      color = Colors.grey;
    } else if (percent < 0.8) {
      status = 'On track!';
      color = Colors.green;
    } else if (percent < 1.0) {
      status = 'Caution: Close to overspending.';
      color = Colors.orange;
    } else {
      status = 'Over budget!';
      color = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Icon(Icons.health_and_safety, color: color, size: 32),
        title: Text(
          'Budget Health',
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
        subtitle: Text(status, style: TextStyle(color: color)),
        trailing: totalBudget > 0
            ? Text(
                '${(percent * 100).clamp(0, 999).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                  fontSize: 18,
                ),
              )
            : null,
      ),
    );
  }
} 