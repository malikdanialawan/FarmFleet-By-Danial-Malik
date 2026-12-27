abstract final class AuthValidators {
  static const String hiddenPhoneEmailDomain = 'farmfleet.app';

  static final RegExp _spacesAndHyphens = RegExp(r'[\s\-]+');
  static final RegExp _localMobilePattern = RegExp(r'^03\d{9}$');
  static final RegExp _intlMobilePattern = RegExp(r'^923\d{9}$');
  static final RegExp _plusIntlMobilePattern = RegExp(r'^\+923\d{9}$');

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _letterPattern = RegExp(r'[A-Za-z]');
  static final RegExp _digitPattern = RegExp(r'\d');

  /// Normalises Pakistani mobile numbers (`03XXXXXXXXX`, `+923XXXXXXXXX`,
  /// `923XXXXXXXXX`) to `923XXXXXXXXX`.
  ///
  /// Returns `null` if the input does not represent a valid 11-digit Pakistani
  /// mobile number starting with `03`.
  static String? normalizePakistaniPhone(String rawInput) {
    final cleaned = rawInput.trim().replaceAll(_spacesAndHyphens, '');
    if (cleaned.isEmpty) {
      return null;
    }
    if (_localMobilePattern.hasMatch(cleaned)) {
      return '92${cleaned.substring(1)}';
    }
    if (_plusIntlMobilePattern.hasMatch(cleaned)) {
      return cleaned.substring(1);
    }
    if (_intlMobilePattern.hasMatch(cleaned)) {
      return cleaned;
    }
    return null;
  }

  static bool isValidPakistaniPhone(String rawInput) {
    return normalizePakistaniPhone(rawInput) != null;
  }

  static String hiddenEmailForNormalizedPhone(String normalizedPhone) {
    return '$normalizedPhone@$hiddenPhoneEmailDomain';
  }

  static final RegExp _hiddenPhoneEmailPattern = RegExp(
    r'^923\d{9}@farmfleet\.app$',
    caseSensitive: false,
  );

  static bool isHiddenPhoneEmail(String email) {
    return _hiddenPhoneEmailPattern.hasMatch(email.trim());
  }

  static bool isValidEmail(String rawEmail) {
    final trimmed = rawEmail.trim();
    if (trimmed.isEmpty || isHiddenPhoneEmail(trimmed)) {
      return false;
    }
    return _emailPattern.hasMatch(trimmed);
  }

  /// Password rule: at least 8 characters with at least one letter and one number.
  static bool isValidPassword(String password) {
    if (password.length < 8) {
      return false;
    }
    return _letterPattern.hasMatch(password) &&
        _digitPattern.hasMatch(password);
  }
}
