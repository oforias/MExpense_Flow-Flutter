import 'package:flutter/material.dart';

class OverBudgetWarnings extends StatelessWidget {
  final bool overBudget;
  const OverBudgetWarnings({super.key, required this.overBudget});

  @override
  Widget build(BuildContext context) {
    if (!overBudget) return const SizedBox.shrink();
    return Card(
      color: Colors.red[100],
      child: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Expanded(
                child:
                    Text('Warning: You are over budget in some categories!')),
          ],
        ),
      ),
    );
  }
}
