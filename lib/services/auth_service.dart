import 'package:firebase_auth/firebase_auth.dart';

import '../utils/auth_validators.dart';

class AuthService {
  AuthService._();
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static User? get currentUser => _auth.currentUser;

  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalized = AuthValidators.normalizeEmail(email);
    return _auth.signInWithEmailAndPassword(
      email: normalized,
      password: password,
    );
  }

  static Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final normalized = AuthValidators.normalizeEmail(email);
    final cred = await _auth.createUserWithEmailAndPassword(
      email: normalized,
      password: password,
    );
    await cred.user?.updateDisplayName(displayName.trim());
    await cred.user?.reload();
    return cred;
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    final normalized = AuthValidators.normalizeEmail(email);
    await _auth.sendPasswordResetEmail(email: normalized);
  }

  static Future<void> signOut() => _auth.signOut();

  /// User-friendly message for [FirebaseAuthException].
  static String mapAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found for this email.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password is too weak. Use the rules shown on sign up.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase Console.';
      default:
        return _mapDefaultAuthError(e);
    }
  }

  static String _mapDefaultAuthError(FirebaseAuthException e) {
    final msg = e.message ?? '';
    // Common when Identity Toolkit API is disabled in Google Cloud
    if (msg.contains('CONFIGURATION_NOT_FOUND') ||
        msg.toUpperCase().contains('CONFIGURATION_NOT_FOUND')) {
      return 'Firebase Auth setup is incomplete. In Google Cloud Console, enable '
          'the Identity Toolkit API for project loginsignup-b1e5a, then try again. '
          'See docs/TROUBLESHOOTING_AUTH.md';
    }
    return msg.isNotEmpty ? msg : 'Something went wrong (${e.code}).';
  }
}
