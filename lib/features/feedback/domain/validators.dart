/// Pure validators. Each returns an error message, or null when the value is fine.
/// Kept free of Flutter so they are trivial to unit test.
abstract final class Validators {
  static final _email = RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');
  static final _letters = RegExp(r"^[\p{L}\p{M}' .\-]+$", unicode: true);

  static const titleMax = 80;
  static const descriptionMin = 20;
  static const descriptionMax = 2000;

  static String? name(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return 'Who is reporting this?';
    if (v.length < 2) return 'Name looks too short';
    if (!_letters.hasMatch(v)) return 'Use letters only';
    return null;
  }

  static String? email(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return 'We need an email to follow up';
    if (!_email.hasMatch(v)) return "That doesn't look like a valid email";
    return null;
  }

  /// Accepts +91 98765 43210, 098765-43210, (987) 654 3210 and so on.
  /// Formatting characters are ignored; 10–15 digits are required (E.164 max is 15).
  static String? phone(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return 'Add a contact number';
    if (!RegExp(r'^\+?[0-9 ()\-]+$').hasMatch(v)) return 'Digits, spaces and + only';
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return 'Number looks too short';
    if (digits.length > 15) return 'Number looks too long';
    return null;
  }

  static String? title(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return 'Give the issue a short title';
    if (v.length < 4) return 'A few more words, please';
    if (v.length > titleMax) return 'Keep it under $titleMax characters';
    return null;
  }

  static String? description(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return 'Describe what happened';
    if (v.length < descriptionMin) return 'Add a bit more detail (${descriptionMin - v.length} more characters)';
    if (v.length > descriptionMax) return 'That is a lot, please trim to $descriptionMax characters';
    return null;
  }

  /// "+91 98765 43210" -> "+919876543210", so stored numbers are consistent.
  static String normalisePhone(String raw) {
    final trimmed = raw.trim();
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    return trimmed.startsWith('+') ? '+$digits' : digits;
  }
}
