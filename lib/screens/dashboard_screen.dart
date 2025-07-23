import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:m_expense_flow/screens/login_screen.dart';
import 'package:m_expense_flow/screens/settings_screen.dart';
import 'package:m_expense_flow/services/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Screens
import 'expense_list_screen.dart';
import 'add_expense_screen.dart';
import 'add_income_screen.dart';
import 'income_list_screen.dart';
import 'budget_planner_screen.dart';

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
