/// Shared validation rules for login and sign up.
class AuthValidators {
  AuthValidators._();

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final RegExp _nameRegex = RegExp(r"^[a-zA-Z\s'\-\.]{2,80}$");

  static bool passwordMeetsRules(String v) {
    if (v.length < 8 || v.length > 64) return false;
    if (!RegExp(r'[a-z]').hasMatch(v)) return false;
    if (!RegExp(r'[A-Z]').hasMatch(v)) return false;
    if (!RegExp(r'\d').hasMatch(v)) return false;
    if (!RegExp(r'[!@#$%^&*()_+\-=\[\]{};:"\\|,.<>\/?]').hasMatch(v)) {
      return false;
    }
    return true;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required.';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address.';
    return null;
  }

  /// Login & sign up: same rules — 8–64 chars, upper, lower, digit, symbol.
  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required.';
    if (!passwordMeetsRules(v)) {
      return 'Use 8–64 characters with upper & lower case, a number, and a symbol.';
    }
    return null;
  }

  static String? confirmPassword(String? password, String? confirm) {
    final p = password ?? '';
    final c = confirm ?? '';
    if (c.isEmpty) return 'Please confirm your password.';
    if (p != c) return 'Passwords do not match.';
    return null;
  }

  static String? fullName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Full name is required.';
    if (v.length < 2) return 'Name must be at least 2 characters.';
    if (!_nameRegex.hasMatch(v)) {
      return 'Use letters, spaces, hyphens, or apostrophes only.';
    }
    return null;
  }

  /// 10–15 digits, optional leading + (spaces/dashes ignored).
  static String? phone(String? value) {
    final raw = value?.trim() ?? '';
    if (raw.isEmpty) return 'Phone number is required.';
    final digits = raw.replaceAll(RegExp(r'[\s\-]'), '');
    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(digits)) {
      return 'Enter 10–15 digits (optional + and country code).';
    }
    return null;
  }

  static String normalizeEmail(String email) => email.trim().toLowerCase();
}
