import 'email_verification.dart';
import 'phone_auth.dart';

/// Shared, inline validation for every customer/worker authentication
/// form. Validators return the first specific problem so the field can
/// show it immediately instead of relying on a generic snackbar.
abstract final class AuthValidators {
  static String? fullName(String? value) {
    final name = (value ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
    if (name.isEmpty) return 'Full name is required.';
    if (name.length < 3) return 'Full name must be at least 3 characters.';
    if (name.length > 80) return 'Full name must be 80 characters or less.';
    if (!RegExp(r"^[\p{L}][\p{L} .'-]*$", unicode: true).hasMatch(name)) {
      return 'Use letters, spaces, hyphens, apostrophes or full stops only.';
    }
    return null;
  }

  static String? email(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Email is required.';
    if (email.contains(RegExp(r'\s'))) {
      return 'Email cannot contain spaces.';
    }
    if (email.length > 254) return 'Email must be 254 characters or less.';
    final parts = email.split('@');
    if (parts.length != 2 || parts.first.isEmpty || parts.last.isEmpty) {
      return 'Enter a valid email address, for example you@example.com.';
    }
    if (parts.first.length > 64 ||
        parts.first.startsWith('.') ||
        parts.first.endsWith('.') ||
        parts.first.contains('..') ||
        parts.last.startsWith('.') ||
        parts.last.endsWith('.') ||
        parts.last.contains('..') ||
        !parts.last.contains('.')) {
      return 'Enter a valid email address, for example you@example.com.';
    }
    if (!Emails.isValid(email)) {
      return 'Enter a valid email address, for example you@example.com.';
    }
    return null;
  }

  static String? optionalPhone(String? value) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) return null;
    if (RegExp(r'[A-Za-z]').hasMatch(phone)) {
      return 'Mobile number can contain digits, spaces, dashes and + only.';
    }
    if (!PhoneNumbers.isValid(phone)) {
      return 'Enter a valid Pakistani mobile number, for example 03XX XXXXXXX.';
    }
    return null;
  }

  /// Worker sign-up: contact phone is mandatory with full validation,
  /// so the worker profile never has to ask for it again.
  static String? requiredPhone(String? value) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) return 'Mobile number is required for workers.';
    return optionalPhone(phone);
  }

  /// Password policy (owner decision 2026-12-16): 8-15 characters,
  /// letters and/or numbers (e.g. a name-like word, digits, or a mix
  /// like abc12345). Symbols are allowed but not required; spaces are
  /// not. Applies to sign-up and every change/reset-password form.
  static String? newPassword(String? value, {String? email, String? name}) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required.';
    if (password.length < 8) {
      return 'Password must be at least 8 characters.';
    }
    if (password.length > 15) {
      return 'Password must be 15 characters or less.';
    }
    if (password.contains(RegExp(r'\s'))) {
      return 'Password cannot contain spaces.';
    }
    if (!password.contains(RegExp(r'[A-Za-z0-9]'))) {
      return 'Password must contain letters or numbers.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final confirm = value ?? '';
    if (confirm.isEmpty) return 'Confirm your password.';
    if (confirm != password) return 'Passwords do not match.';
    return null;
  }

  /// Sign-in only checks presence/length bounds; strength rules are not
  /// re-applied to passwords created under an earlier policy.
  static String? loginPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required.';
    if (password.length > 64) {
      return 'Password must be 64 characters or less.';
    }
    return null;
  }

  static String? profession(String? value) =>
      (value == null || value.trim().isEmpty)
          ? 'Choose your profession.'
          : null;
}
