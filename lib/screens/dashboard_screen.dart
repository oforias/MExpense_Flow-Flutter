import 'package:flutter/material.dart';

// Widgets
import '../widgets/dashboard_summary.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/income_summary_card.dart';
import '../widgets/income_by_category_card.dart';
import '../widgets/income_vs_expense_chart.dart';
import '../widgets/income_stacked_bar_chart.dart';
import '../widgets/expense_stacked_bar_chart.dart';
import '../widgets/app_scaffold.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Future<void> _refreshDashboard() async {
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: _refreshDashboard,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const DashboardSummary(),
            const IncomeSummaryCard(),
            const IncomeByCategoryCard(),
            const RecentTransactions(),
            const IncomeVsExpenseChart(),
            const IncomeGroupedBarChart(),
            const ExpenseGroupedBarChart(),
            // Optionally, you can add a static BudgetTipsCard or MotivationalQuoteCard here
          ],
        ),
      ),
    );
  }
}
