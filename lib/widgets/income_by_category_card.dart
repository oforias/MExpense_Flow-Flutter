import 'package:flutter/material.dart';
import '../services/income_services.dart';
import '../models/income.dart';

class IncomeByCategoryCard extends StatefulWidget {
  const IncomeByCategoryCard({super.key});

  @override
  State<IncomeByCategoryCard> createState() => _IncomeByCategoryCardState();
}

class _IncomeByCategoryCardState extends State<IncomeByCategoryCard> {
  final IncomeService _incomeService = IncomeService();
  List<Income> _recentIncomes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchRecent();
  }

  Future<void> fetchRecent() async {
    final incomes = await _incomeService.getRecentIncome(limit: 5);
    setState(() {
      _recentIncomes = incomes;
      _isLoading = false;
    });
  }

  final Map<String, IconData> _categoryIcons = {
    'Salary': Icons.work,
    'Freelance': Icons.laptop_mac,
    'Investment': Icons.show_chart,
    'Gifts': Icons.card_giftcard,
    'Business': Icons.business_center,
    'Others': Icons.attach_money,
    'Other': Icons.attach_money,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Income',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ..._recentIncomes.map(
                    (income) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _categoryIcons[income.category] ?? Icons.attach_money,
                        color: Colors.green,
                      ),
                      title: Text(
                        (income.description.isNotEmpty)
                            ? income.description
                            : (income.category ?? 'Uncategorized'),
                      ),
                      subtitle: Text(income.category ?? 'Uncategorized'),
                      trailing: Text(
                        '+ GHS ${(income.amount ?? 0).toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.green),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
