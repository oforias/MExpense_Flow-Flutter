import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/expense_service.dart';
import '../widgets/app_scaffold.dart';

// Place your constants here, before your widget classes:
final List<String> categories = [
  'All',
  'Food',
  'Transport',
  'Bills',
  'Entertainment',
  'Shopping',
  'Health',
  'Education',
  'Other',
];

const List<String> dateRanges = ['All', 'Today', 'Last 7 Days', 'This Month'];

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  _ExpenseListScreenState createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final user = FirebaseAuth.instance.currentUser;
  String selectedCategory = 'All';
  String selectedDateRange = 'All';

  final Map<String, IconData> _categoryIcons = {
    'Food': Icons.fastfood,
    'Transport': Icons.directions_car,
    'Shopping': Icons.shopping_bag,
    'Health': Icons.local_hospital,
    'Entertainment': Icons.movie,
    'Education': Icons.school,
    'Bills': Icons.receipt,
    'Other': Icons
        .category, // Note: 'Others' from before, now 'Other' to match dropdown
  };

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return AppScaffold(
        appBar: AppBar(title: const Text('Expenses')),
        body: const Center(child: Text('You must be logged in.')),
      );
    }

    return AppScaffold(
      appBar: AppBar(title: const Text('Expense History')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: selectedCategory,
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value!;
                      });
                    },
                    items: categories
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c),
                            ))
                        .toList(),
                    icon: const Icon(Icons.category),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButton<String>(
                    value: selectedDateRange,
                    onChanged: (value) {
                      setState(() {
                        selectedDateRange = value!;
                      });
                    },
                    items: dateRanges
                        .map((r) => DropdownMenuItem(
                              value: r,
                              child: Text(r),
                            ))
                        .toList(),
                    icon: const Icon(Icons.date_range),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: buildExpenseList()),
        ],
      ),
    );
  }

  Widget buildExpenseList() {
    final uid = user!.uid;

    Query query = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('expenses');

    if (selectedCategory != 'All') {
      query = query.where('category', isEqualTo: selectedCategory);
    }

    query = query.orderBy('timestamp', descending: true);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          if (snapshot.error.toString().contains('requires an index')) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Setting up filters...',
                    style: TextStyle(fontSize: 16),
                  ),
                  Text(
                    'This may take a few minutes',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return const Center(child: Text('Error loading expenses'));
        }

        final docs = snapshot.data?.docs ?? [];

        final filteredDocs = docs.where((doc) {
          final timestamp = (doc['timestamp'] as Timestamp?)?.toDate();
          if (timestamp == null) return false;

          final now = DateTime.now();
          switch (selectedDateRange) {
            case 'Today':
              return timestamp.year == now.year &&
                  timestamp.month == now.month &&
                  timestamp.day == now.day;
            case 'Last 7 Days':
              return timestamp.isAfter(now.subtract(const Duration(days: 7)));
            case 'This Month':
              return timestamp.year == now.year && timestamp.month == now.month;
            default:
              return true;
          }
        }).toList();

        if (filteredDocs.isEmpty) {
          return const Center(child: Text('No matching expenses.'));
        }

        return ListView.builder(
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final expense = filteredDocs[index];
            final data = expense.data() as Map<String, dynamic>;
            final description =
                (data['description'] as String?)?.isNotEmpty == true
                    ? data['description']
                    : data['category'];
            final amount = (data['amount'] ?? 0).toDouble();
            final category = data['category'] ?? 'Other';
            final timestamp = data['timestamp'] as Timestamp?;
            final formattedDate = timestamp != null
                ? timestamp.toDate().toLocal().toString().split(' ')[0]
                : 'Unknown';

            return ListTile(
              leading: Icon(
                _categoryIcons[category] ?? Icons.category,
                color: Theme.of(context).primaryColor,
              ),
              title: Text(description),
              subtitle: Text('$category • $formattedDate'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GHS ${amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) async {
                      if (value == 'edit') {
                        _showEditDialog(context, expense.id, data);
                      } else if (value == 'delete') {
                        await _confirmDelete(context, expense.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, color: Colors.blue),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget buildUserExpensesStream() {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      return const Center(child: Text('You must be logged in.'));
    }

    Query query = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('expenses');

    if (selectedCategory != 'All') {
      query = query.where('category', isEqualTo: selectedCategory);
    }

    query = query.orderBy('timestamp', descending: true);

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final docs = snapshot.data?.docs ?? [];

        final filteredDocs = docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final timestamp = data['timestamp'] as Timestamp?;
          if (timestamp == null) return false;

          final date = timestamp.toDate();
          final now = DateTime.now();

          switch (selectedDateRange) {
            case 'Today':
              return date.year == now.year &&
                  date.month == now.month &&
                  date.day == now.day;
            case 'Last 7 Days':
              final weekAgo = now.subtract(const Duration(days: 7));
              return date.isAfter(weekAgo);
            case 'This Month':
              return date.year == now.year && date.month == now.month;
            default:
              return true;
          }
        }).toList();

        if (filteredDocs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No expenses found',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                if (selectedCategory != 'All' || selectedDateRange != 'All')
                  const Text(
                    'Try adjusting your filters',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final expense = filteredDocs[index];
            final data = expense.data() as Map<String, dynamic>;
            final description = data['description'];
            final amount = data['amount'];
            final category = data['category'];
            final timestamp = data['timestamp'] as Timestamp?;
            final formattedDate = timestamp != null
                ? timestamp.toDate().toLocal().toString().split(' ')[0]
                : 'Unknown';

            return ListTile(
              leading: const Icon(Icons.monetization_on_outlined),
              title: Text(description),
              subtitle: Text('$category • ₵$amount'),
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) async {
                  if (value == 'edit') {
                    _showEditDialog(context, expense.id, data);
                  } else if (value == 'delete') {
                    await _confirmDelete(context, expense.id);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: Colors.blue),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ExpenseService().deleteExpense(docId);
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Success'),
          content: const Text('Expense deleted successfully.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _showEditDialog(
      BuildContext context, String docId, Map<String, dynamic> data) {
    final descriptionController =
        TextEditingController(text: data['description'] ?? data['title'] ?? '');
    final amountController =
        TextEditingController(text: data['amount'].toString());
    String selectedCategory = data['category'];

    final categories = {
      'Food',
      'Transport',
      'Bills',
      'Entertainment',
      'Shopping',
      'Other'
    };
    if (!categories.contains(selectedCategory)) {
      categories.add(selectedCategory);
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Expense'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Amount'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedCategory,
                onChanged: (value) => selectedCategory = value!,
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Save'),
            onPressed: () async {
              final description = descriptionController.text.trim();
              final amountText = amountController.text.trim();

              if (description.isEmpty || amountText.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill in all fields')),
                );
                return;
              }

              final amount = double.tryParse(amountText);
              if (amount == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid amount')),
                );
                return;
              }

              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user!.uid)
                  .collection('expenses')
                  .doc(docId)
                  .update({
                'description': description,
                'amount': amount,
                'category': selectedCategory,
              });

              if (!mounted) return;
              Navigator.pop(context);

              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Success'),
                  content: const Text('Expense updated successfully.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
