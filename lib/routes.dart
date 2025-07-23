import 'package:flutter/material.dart';
import 'package:m_expense_flow/screens/logout_screen.dart';
import 'package:m_expense_flow/screens/signup_screen.dart';
import 'screens/login_screen.dart';
final Map<String, WidgetBuilder> appRoutes = {
  '/login': (context) => const LoginScreen(),
  '/logout': (context) => const LogoutScreen(),
  '/signup': (context) => const SignUpScreen()
};
