import 'package:flutter/material.dart';

class BudgetProgressTile extends StatelessWidget {
  final double percent;
  const BudgetProgressTile({super.key, required this.percent});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: const Text('Budget Progress'),
      subtitle: LinearProgressIndicator(value: percent),
      trailing: Text('${(percent * 100).toStringAsFixed(1)}%'),
    );
  }
}
