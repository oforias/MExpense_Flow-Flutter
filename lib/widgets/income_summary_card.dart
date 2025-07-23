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
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Income',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'GHS ${_totalIncome.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
