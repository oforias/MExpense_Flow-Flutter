import 'package:flutter/material.dart';
import 'budget_planner_screen.dart';
import '../services/budget_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetSetupScreen extends StatefulWidget {
  const BudgetSetupScreen({super.key});

  @override
  State<BudgetSetupScreen> createState() => _BudgetSetupScreenState();
}

class _BudgetSetupScreenState extends State<BudgetSetupScreen> {
  int _currentStep = 0;
  double _income = 1000;
  double _savePercent = 10;
  bool _trackByCategory = true;
  bool _aiAssist = true;
  bool _reminders = true;
  String _checkInFreq = 'Monthly';
  final Map<String, double> _allocations = {
    'Food': 0,
    'Transport': 0,
    'Bills': 0,
    'Shopping': 0,
  };
  final BudgetService _budgetService = BudgetService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Budget Setup")),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep < 6) {
            setState(() => _currentStep++);
          } else {
            _submit();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep--);
        },
        steps: [
          Step(
            title: const Text("Monthly Income"),
            content: Column(
              children: [
                TextFormField(
                  initialValue: _income.toStringAsFixed(0),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Enter your estimated monthly income (GHS)',
                  ),
                  onChanged: (val) {
                    final parsed = double.tryParse(val);
                    if (parsed != null && parsed > 0) {
                      setState(() => _income = parsed);
                    }
                  },
                  validator: (val) {
                    final parsed = double.tryParse(val ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Please enter a valid income amount';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          Step(
            title: const Text("Savings Goal"),
            content: Column(
              children: [
                const Text("What % of your income would you like to save?"),
                Slider(
                  value: _savePercent,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '${_savePercent.toInt()}%',
                  onChanged: (val) => setState(() => _savePercent = val),
                ),
              ],
            ),
          ),
          Step(
            title: const Text("Track by Category?"),
            content: SwitchListTile(
              title: const Text("Would you like to allocate by category?"),
              value: _trackByCategory,
              onChanged: (val) => setState(() => _trackByCategory = val),
            ),
          ),
          Step(
            title: const Text("Category Allocation"),
            content: _trackByCategory
                ? Column(
                    children: [
                      ..._allocations.entries.map((e) {
                        double availablePercent = 100 - _savePercent;
                        double otherTotal = _allocations.entries
                            .where((entry) => entry.key != e.key)
                            .fold(0.0, (a, b) => a + b.value);
                        double maxForThis = (availablePercent - otherTotal)
                            .clamp(0, availablePercent);
                        // Clamp the value to the new max
                        if (e.value > maxForThis) {
                          _allocations[e.key] = maxForThis;
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                "${e.key} (${_allocations[e.key]!.toStringAsFixed(1)}%)"),
                            Slider(
                              value: _allocations[e.key]!,
                              min: 0,
                              max: maxForThis > 0 ? maxForThis : 0,
                              divisions:
                                  maxForThis > 0 ? maxForThis.toInt() : 1,
                              label:
                                  "${_allocations[e.key]!.toStringAsFixed(1)}%",
                              onChanged: (val) {
                                setState(() {
                                  _allocations[e.key] = val;
                                });
                              },
                            ),
                            Text(
                              "GHS ${((e.value / 100) *
                                          (_income * (1 - _savePercent / 100)))
                                      .toStringAsFixed(2)}",
                            ),
                            const SizedBox(height: 8),
                          ],
                        );
                      }),
                      Builder(builder: (context) {
                        double availablePercent = 100 - _savePercent;
                        double totalCategoryPercent =
                            _allocations.values.fold(0, (a, b) => a + b);
                        return Text(
                          "Total: ${totalCategoryPercent.toStringAsFixed(1)}% of ${availablePercent.toStringAsFixed(1)}% available",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        );
                      }),
                    ],
                  )
                : const Text("Skipping category allocation."),
          ),
          Step(
            title: const Text("Use AI Assistance?"),
            content: SwitchListTile(
              title: const Text("Allow AI to give budgeting tips?"),
              value: _aiAssist,
              onChanged: (val) => setState(() => _aiAssist = val),
            ),
          ),
          Step(
            title: const Text("Reminders & Check-Ins"),
            content: Column(
              children: [
                SwitchListTile(
                  title: const Text("Enable Monthly Reminders"),
                  value: _reminders,
                  onChanged: (val) => setState(() => _reminders = val),
                ),
                DropdownButton<String>(
                  value: _checkInFreq,
                  items: const [
                    DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
                    DropdownMenuItem(
                        value: 'Bi-Weekly', child: Text('Bi-Weekly')),
                    DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                  ],
                  onChanged: (val) => setState(() {
                    if (val != null) _checkInFreq = val;
                  }),
                )
              ],
            ),
          ),
          Step(
            title: const Text("Review & Finish"),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Income: GHS ${_income.toStringAsFixed(0)}"),
                Text("Save: ${_savePercent.toInt()}%"),
                if (_trackByCategory)
                  ..._allocations.entries
                      .map((e) => Text("${e.key}: ${e.value}%")),
                Text("AI Tips: ${_aiAssist ? 'Enabled' : 'Disabled'}"),
                Text("Reminders: ${_reminders ? 'Yes' : 'No'}"),
                Text("Check-in: $_checkInFreq"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _submit() async {
    final result = {
      'income': _income,
      'savePercent': _savePercent,
      'trackByCategory': _trackByCategory,
      'categoryAllocations': _trackByCategory ? _allocations : {},
      'aiAssist': _aiAssist,
      'reminders': _reminders,
      'checkInFrequency': _checkInFreq,
    };

    // Save income and savings to Firestore (per user)
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId != null) {
      final userDoc = _budgetService.db.collection('users').doc(userId);
      await userDoc.set({
        'income': _income,
        'savePercent': _savePercent,
        'budgetSetupComplete': true,
      }, SetOptions(merge: true));

      // Save budgets for each category or a single general budget
      final available = _income * (1 - _savePercent / 100);
      if (_trackByCategory) {
        for (final entry in _allocations.entries) {
          final category = entry.key;
          final percent = entry.value;
          final amount = (percent / 100) * available;
          if (amount > 0) {
            await _budgetService.addBudgetForUser(userId, category, amount);
          }
        }
      } else {
        // Create a single 'General' budget
        await _budgetService.addBudgetForUser(userId, 'General', available);
      }
    }

    print("Budget Submitted: $result");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Budget saved successfully!")),
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const BudgetPlannerScreen()),
    );
  }
}
