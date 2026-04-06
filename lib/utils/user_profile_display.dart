import 'package:firebase_auth/firebase_auth.dart';

/// Name from [User.displayName], or email local-part, or `'User'`.
String userDisplayName(User? user) {
  if (user == null) return 'User';
  final n = user.displayName?.trim();
  if (n != null && n.isNotEmpty) return n;
  final email = user.email?.trim();
  if (email != null && email.isNotEmpty) {
    final at = email.indexOf('@');
    if (at > 0) return email.substring(0, at);
    return email;
  }
  return 'User';
}

String userEmail(User? user) => user?.email ?? '';
