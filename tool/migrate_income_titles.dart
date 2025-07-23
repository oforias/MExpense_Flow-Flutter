import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:m_expense_flow/firebase_options.dart';

Future<void> migrateIncomeTitlesToDescription(String userId) async {
  final incomesRef = FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .collection('incomes');

  final snapshot = await incomesRef.get();

  for (final doc in snapshot.docs) {
    final data = doc.data();
    final hasDescription = data.containsKey('description') &&
        (data['description'] ?? '').toString().isNotEmpty;
    final hasTitle = data.containsKey('title') &&
        (data['title'] ?? '').toString().isNotEmpty;

    if (!hasDescription && hasTitle) {
      await doc.reference.update({'description': data['title']});
      print('Migrated income ${doc.id}: title -> description');
    }
  }
  print('Migration complete!');
}

Future<void> main() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // Replace with your actual user ID
  const userId = 'qmILcQbwKTbkjLstwvl1ds3sYD93';
  await migrateIncomeTitlesToDescription(userId);
}
