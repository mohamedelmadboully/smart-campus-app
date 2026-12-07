import '../../../../core/config/app_config.dart';

/// Validation rules for Smart Campus authentication.
class AuthValidators {
  AuthValidators._();

  static const String allowedDomain = AppConfig.allowedEmailDomain;
  static const String adminEmail = AppConfig.adminEmail;

  static bool isAdminEmail(String email) =>
      email.trim().toLowerCase() == adminEmail;

  static bool hasAllowedDomain(String email) {
    final normalized = email.trim().toLowerCase();
    final parts = normalized.split('@');
    if (parts.length != 2 || parts.first.isEmpty) return false;
    return '@${parts.last}' == allowedDomain;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your university email address';
    }
    if (!hasAllowedDomain(trimmed)) {
      return 'Email must end with $allowedDomain (e.g. student$allowedDomain)';
    }
    return null;
  }

  static bool hasMinLength(String password) => password.length >= 8;
  static bool hasUppercase(String password) =>
      password.contains(RegExp(r'[A-Z]'));
  static bool hasLowercase(String password) =>
      password.contains(RegExp(r'[a-z]'));
  static bool hasDigit(String password) => password.contains(RegExp(r'[0-9]'));

  static String? validatePassword(String? value, {required bool isRegister}) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter your password';
    }
    if (!hasMinLength(password)) {
      return 'Password must be at least 8 characters';
    }
    if (isRegister) {
      if (!hasUppercase(password)) {
        return 'Password must include at least 1 uppercase letter (A-Z)';
      }
      if (!hasLowercase(password)) {
        return 'Password must include at least 1 lowercase letter (a-z)';
      }
      if (!hasDigit(password)) {
        return 'Password must include at least 1 number (0-9)';
      }
    }
    return null;
  }
}
