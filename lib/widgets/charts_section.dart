import 'package:flutter/material.dart';
import '../models/budget.dart';

class ChartsSection extends StatelessWidget {
  final List<Budget> budgets;
  const ChartsSection({super.key, required this.budgets});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Charts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...budgets.map((b) =>
                Text('${b.category}: GHS ${b.amount.toStringAsFixed(2)}')),
          ],
        ),
      ),
    );
  }
}
