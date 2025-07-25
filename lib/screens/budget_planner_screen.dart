import '../widgets/budget_summary_card.dart';
import '../widgets/charts_section.dart';
import '../models/budget.dart';
import '../services/budget_service.dart';
import '../services/expense_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/budget_health_indicator.dart';
import '../widgets/app_scaffold.dart';
import 'budget_setup_screen.dart';

class BudgetPlannerScreen extends StatefulWidget {
  const BudgetPlannerScreen({super.key});

  @override
  State<BudgetPlannerScreen> createState() => _BudgetPlannerScreenState();
}

class _BudgetPlannerScreenState extends State<BudgetPlannerScreen> {
  final BudgetService _budgetService = BudgetService();
  final ExpenseService _expenseService = ExpenseService();
  List<Budget> _budgets = [];
  Map<String, double> _categorySpent = {};
  bool _isLoading = true;

  double get totalBudget => _budgets.fold(0.0, (sum, b) => sum + b.amount);
  double get totalSpent => _categorySpent.values.fold(0.0, (sum, v) => sum + v);

  @override
  void initState() {
    super.initState();
    _loadBudgetsAndExpenses();
  }

  Future<void> _loadBudgetsAndExpenses() async {
    setState(() {
      _isLoading = true;
    });
    final userId = FirebaseAuth.instance.currentUser?.uid;
    List<Budget> budgets = [];
    Map<String, double> spent = {};
    if (userId != null) {
      budgets = await _budgetService.getBudgetsForUser(userId);
      spent = await _expenseService.getExpenseByCategory(userId);
    }
    setState(() {
      _budgets = budgets;
      _categorySpent = spent;
      _isLoading = false;
    });
  }

  Future<void> _addBudget(String category, double amount) async {
    await _budgetService
        .addBudget(Budget(id: '', category: category, amount: amount));
    await _loadBudgetsAndExpenses();
  }

  Future<void> _addExpense(String category) async {
    final TextEditingController amountController = TextEditingController();
    final TextEditingController descController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Expense to $category'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount'),
                validator: (v) => (v == null ||
                        double.tryParse(v) == null ||
                        double.parse(v) <= 0)
                    ? 'Enter valid amount'
                    : null,
              ),
              TextFormField(
                controller: descController,
                decoration:
                    const InputDecoration(labelText: 'Description (optional)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final userId = FirebaseAuth.instance.currentUser?.uid;
                if (userId != null) {
                  await _expenseService.addExpense(
                    description: descController.text.trim(),
                    amount: double.parse(amountController.text.trim()),
                    category: category,
                    date: DateTime.now(),
                  );
                  Navigator.pop(context);
                  await _loadBudgetsAndExpenses();
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text("Budget Planner"),
        actions: [
          TextButton.icon(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Reset All Budgets"),
                  content: const Text("Are you sure you want to reset all your budget allocations? This cannot be undone."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text("Yes, Reset"),
                    ),
                  ],
                ),
              );

              if (confirmed == true) {
                final userId = FirebaseAuth.instance.currentUser?.uid;
                if (userId != null) {
                  await _budgetService.resetBudgets(userId); // Make sure you implemented this method
                  await _loadBudgetsAndExpenses();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("All budgets have been reset")),
                  );
                }
              }
            },
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text("Reset", style: TextStyle(color: Colors.white)),
          ),
          TextButton.icon(
            onPressed: () async {
              final userId = FirebaseAuth.instance.currentUser?.uid;
              if (userId != null) {
                final budgets = await _budgetService.getBudgetsForUser(userId);
                if (budgets.isNotEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Budget already available")),
                  );
                  // Already on Budget Planner, so do nothing or maybe refresh
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const BudgetSetupScreen()),
                  );
                }
              }
            },
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text("Add Budget", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BudgetSummaryCard(
                    totalBudget: totalBudget,
                    totalSpent: totalSpent,
                    remaining: totalBudget - totalSpent,
                  ),
                  BudgetHealthIndicator(
                    totalBudget: totalBudget,
                    totalSpent: totalSpent,
                  ),
                  const SizedBox(height: 16),
                  ..._budgets.map((budget) {
                    final spent = _categorySpent[budget.category] ?? 0.0;
                    final percent = budget.amount == 0
                        ? 0
                        : (spent / budget.amount).clamp(0.0, 1.0);
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(budget.category,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold)),
                                Text(
                                    'Budget: GHS ${budget.amount.toStringAsFixed(2)}'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Spent: GHS ${spent.toStringAsFixed(2)}'),
                                Text(
                                    'Remaining: GHS ${(budget.amount - spent).toStringAsFixed(2)}'),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(value: percent.toDouble()),
                            const SizedBox(height: 4),
                            Text('${(percent * 100).toStringAsFixed(1)}% of budget used',style: const TextStyle(fontSize: 12, color: Colors.grey),),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () => _addExpense(budget.category),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add Expense'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                  ChartsSection(
                    budgets: _budgets,
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
    );
  }
}
