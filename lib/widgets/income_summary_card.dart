import 'package:flutter/material.dart';
import '../services/income_services.dart';
import 'package:firebase_auth/firebase_auth.dart';

class IncomeSummaryCard extends StatefulWidget {
  const IncomeSummaryCard({super.key});

  @override
  State<IncomeSummaryCard> createState() => _IncomeSummaryCardState();
}

class _IncomeSummaryCardState extends State<IncomeSummaryCard> {
  final IncomeService _incomeService = IncomeService();
  double _totalIncome = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTotalIncome();
  }

  Future<void> fetchTotalIncome() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) return;
    final total = await _incomeService.getTotalIncome(userId);
    setState(() {
      _totalIncome = total;
      _isLoading = false;
    });
  }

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
                    'Income',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'GHS ${_totalIncome.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.bold,
                      fontSize: 26,
                      color: Color(0xFF43A047),
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
