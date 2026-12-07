/// Centralized configuration, role constants, and responsive layout tokens.
class AppConfig {
  AppConfig._();

  static const String centerId = 'FCDS-ALEXU';
  static const String universityName = 'Alexandria University';
  static const String facultyName = 'Faculty of Computing & Data Science';

  static const String allowedEmailDomain = '@alexu.eg';
  static const String adminEmail = 'admin@alexu.eg';

  static const double maxContentWidth = 680.0;

  static String studentIdForUid(String uid) {
    final cleaned = uid.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    final suffix = cleaned.length >= 4
        ? cleaned.substring(cleaned.length - 4)
        : cleaned.padLeft(4, '0');
    return '$centerId-$suffix';
  }
}
