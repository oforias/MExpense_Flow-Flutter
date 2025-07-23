import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:m_expense_flow/providers/theme_provider.dart';
import 'package:m_expense_flow/screens/change_password_screen.dart';
import 'package:m_expense_flow/screens/login_screen.dart';
import 'package:m_expense_flow/screens/profile_screen.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Change Password'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
              );
            },
          ),

          ListTile(
            title: const Text('Dark Mode'),
            trailing: Consumer<ThemeProvider>(
              builder: (context, themeProvider, _) => Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) => themeProvider.toggleTheme(value),
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Notification Settings'),
            onTap: () {
              // TODO: Navigate to notification settings
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Notification settings coming soon')),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.image),
            title: const Text('Change Profile Picture'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ),
              );
            },
          ),


          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Confirm Delete'),
                  content: const Text('This action is permanent. Do you really want to delete your account and all data?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                  ],
                ),
              );

              if (confirm == true) {
                try {
                  final user = FirebaseAuth.instance.currentUser;
                  final uid = user?.uid;
                  final firestore = FirebaseFirestore.instance;

                  if (uid != null) {
                    // Delete user's subcollections (expenses, incomes, budgets)
                    Future<void> deleteSubCollection(String collectionName) async {
                      final snapshot = await firestore
                          .collection('users')
                          .doc(uid)
                          .collection(collectionName)
                          .get();

                      for (var doc in snapshot.docs) {
                        await doc.reference.delete();
                      }
                    }

                    await deleteSubCollection('expenses');
                    await deleteSubCollection('incomes');
                    await deleteSubCollection('budgets');

                    // Delete the user document itself
                    await firestore.collection('users').doc(uid).delete();

                    // Finally delete the Firebase Auth account
                    await user!.delete();

                    // Navigate back to login screen
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );

                    // Show success dialog
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Account Deleted'),
                        content: const Text('Your account and all related data have been deleted.'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  }
                } catch (e) {
                  // Show error if any step fails
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Error'),
                      content: Text('Failed to delete account: $e'),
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
            },
          ),


        ],
      ),
    );
  }
}
