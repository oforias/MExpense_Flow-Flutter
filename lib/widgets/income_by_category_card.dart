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
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Theme.of(context).cardColor,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Income by Category',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._recentIncomes.map(
                    (income) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _categoryIcons[income.category] ?? Icons.attach_money,
                        color: const Color(0xFF43A047),
                        size: 28,
                      ),
                      title: Text(
                        (income.description.isNotEmpty)
                            ? income.description
                            : (income.category ?? 'Uncategorized'),
                        style: const TextStyle(
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        income.category ?? 'Uncategorized',
                        style: const TextStyle(fontFamily: 'Montserrat'),
                      ),
                      trailing: Text(
                        '+ GHS ${(income.amount ?? 0).toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xFF43A047),
                          fontFamily: 'Montserrat',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
