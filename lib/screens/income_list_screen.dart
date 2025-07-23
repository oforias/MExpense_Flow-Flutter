import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/income_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/app_scaffold.dart';

final List<String> incomeCategories = [
  'All',
  'Salary',
  'Business',
  'Investments',
  'Gifts',
  'Freelance',
  'Other',
];

const List<String> dateRanges = ['All', 'Today', 'Last 7 Days', 'This Month'];

class IncomeListScreen extends StatefulWidget {
  const IncomeListScreen({super.key});

  @override
  _IncomeListScreenState createState() => _IncomeListScreenState();
}

class _IncomeListScreenState extends State<IncomeListScreen> {
  final user = FirebaseAuth.instance.currentUser;
  final IncomeService _incomeService = IncomeService();
  String selectedCategory = 'All';
  String selectedDateRange = 'All';

  final Map<String, IconData> _categoryIcons = {
    'Salary': Icons.attach_money,
    'Business': Icons.business,
    'Investments': Icons.trending_up,
    'Gifts': Icons.card_giftcard,
    'Freelance': Icons.work_outline,
    'Other': Icons.category,
  };

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return AppScaffold(
        appBar: AppBar(title: const Text('Income')),
        body: const Center(child: Text('You must be logged in.')),
      );
    }

    return AppScaffold(
      appBar: AppBar(title: const Text('Income History')),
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
                    items: incomeCategories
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
          Expanded(child: buildIncomeList()),
        ],
      ),
    );
  }

  Widget buildIncomeList() {
    final uid = user!.uid;
    Query query = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('income');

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
          return const Center(child: Text('Error loading income data'));
        }
        final docs = snapshot.data?.docs ?? [];
        final now = DateTime.now();
        final filteredDocs = docs.where((doc) {
          final timestamp = (doc['timestamp'] as Timestamp?)?.toDate();
          if (timestamp == null) return false;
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
          return const Center(child: Text('No matching income records.'));
        }
        return ListView.builder(
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            final doc = filteredDocs[index];
            final data = doc.data() as Map<String, dynamic>;
            final description =
                (data['description'] as String?)?.isNotEmpty == true
                    ? data['description']
                    : (data['title'] as String?)?.isNotEmpty == true
                        ? data['title']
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
              title: Text(
                description,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text('$category • $formattedDate'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GHS ${(amount ?? 0).toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) async {
                      if (value == 'edit') {
                        _showEditDialog(context, doc.id, data);
                      } else if (value == 'delete') {
                        await _confirmDelete(context, doc.id);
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

  void _showEditDialog(
      BuildContext context, String docId, Map<String, dynamic> data) {
    final descriptionController =
        TextEditingController(text: data['description'] ?? data['title'] ?? '');
    final amountController =
        TextEditingController(text: data['amount']?.toString() ?? '');
    String category = data['category'] ?? 'Other';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Income'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descriptionController,
              decoration:
                  const InputDecoration(labelText: 'Description (optional)'),
            ),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            DropdownButtonFormField<String>(
              value: category,
              onChanged: (value) => category = value!,
              items: incomeCategories
                  .where((c) => c != 'All')
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: const Text('Save'),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(user!.uid)
                  .collection('income')
                  .doc(docId)
                  .update({
                'description': descriptionController.text.trim(),
                'amount': double.tryParse(amountController.text.trim()) ?? 0.0,
                'category': category,
                'timestamp': Timestamp.now(),
              });
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Success'),
                  content: const Text('Income updated successfully.'),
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

  Future<void> _confirmDelete(BuildContext context, String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Income'),
        content: const Text('Are you sure you want to delete this income?'),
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
      await IncomeService().deleteIncome(docId);
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Success'),
          content: const Text('Income deleted.'),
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
}
