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
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
          IconButton(icon: const Icon(Icons.grid_view), onPressed:() {}),
        ]
      ),
      body: RefreshIndicator(
        onRefresh: _refreshDashboard,
        child: ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            // _WhatsNewCard(),

            DashboardSummary(),
            SizedBox(height: 16),

            // IncomeSummaryCard(),
            // SizedBox(height: 16),
            // IncomeByCategoryCard(),
            // SizedBox(height: 16),
            
            IncomeVsExpenseChart(),
            SizedBox(height: 16),

            // _QuickActionsGrid(),
            // SizedBox(height: 16),
            
            RecentTransactions(),
            SizedBox(height: 16),
            // IncomeGroupedBarChart(),
            // SizedBox(height: 16),
            // ExpenseGroupedBarChart(),
            // Optionally, you can add a static BudgetTipsCard or MotivationalQuoteCard here

            // _ActionPromptCard(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Dashboard"),
          BottomNavigationBarItem(icon: Icon(Icons.layers), label: "Accounts"),
          BottomNavigationBarItem(icon: Icon(Icons.list), label: "Transactions"),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Cash Flow"),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: "Budget"),
        ],
      ),        
    );
  }
}