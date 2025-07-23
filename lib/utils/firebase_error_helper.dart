import 'package:firebase_auth/firebase_auth.dart';

String getFirebaseAuthErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    // Common sign-up errors
    case 'email-already-in-use':
      return 'This email is already registered.';
    case 'invalid-email':
      return 'The email address is not valid.';
    case 'operation-not-allowed':
      return 'Email/password accounts are not enabled.';
    case 'weak-password':
      return 'Your password is too weak.';

    // Login-specific errors
    case 'user-not-found':
      return 'No account found with this email.';
    case 'wrong-password':
      return 'Incorrect password.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'too-many-requests':
      return 'Too many login attempts. Try again later.';

    // Common
    case 'network-request-failed':
      return 'Network error. Check your connection.';

    default:
      return 'Authentication failed. ${e.message}';
  }
}
