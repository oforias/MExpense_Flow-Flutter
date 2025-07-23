import 'package:flutter/material.dart';
import '../models/budget.dart';

class BudgetProvider extends ChangeNotifier {
  double _income = 0;
  double _savings = 0;
  final List<Budget> _budgets = [];
  final Map<String, double> _expenses = {}; // category -> total spent

  double get income => _income;
  double get savings => _savings;
  List<Budget> get budgets => List.unmodifiable(_budgets);
  Map<String, double> get expenses => Map.unmodifiable(_expenses);

  double get remaining =>
      _income - _savings - _expenses.values.fold(0.0, (a, b) => a + b);

  void setIncome(double value) {
    _income = value;
    notifyListeners();
  }

  void setSavings(double value) {
    _savings = value;
    notifyListeners();
  }

  void setBudgets(List<Budget> budgets) {
    _budgets.clear();
    _budgets.addAll(budgets);
    notifyListeners();
  }

  void addExpense(String category, double amount) {
    _expenses[category] = (_expenses[category] ?? 0) + amount;
    notifyListeners();
  }
}
