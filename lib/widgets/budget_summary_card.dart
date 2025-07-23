import 'package:flutter/material.dart';

class BudgetSummaryCard extends StatelessWidget {
  final double totalBudget;
  final double totalSpent;
  final double remaining;
  const BudgetSummaryCard(
      {super.key,
      required this.totalBudget,
      required this.totalSpent,
      required this.remaining});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Budget Summary',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Total Budget: GHS ${totalBudget.toStringAsFixed(2)}'),
            Text('Total Spent: GHS ${totalSpent.toStringAsFixed(2)}'),
            Text('Remaining: GHS ${remaining.toStringAsFixed(2)}',
            style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: remaining < 0 ? Colors.red : Colors.green,),)
          ],
        ),
      ),
    );
  }
}
