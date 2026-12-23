/// Guards user-submitted senior experiences against personal contact info
/// and confidential interview material.
class ContentGuard {
  const ContentGuard._();

  static final RegExp _emailPattern =
      RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}');
  static final RegExp _phonePattern =
      RegExp(r'(?<!\d)(?:\+?\d[\d\s-]{8,}\d)(?!\d)');
  static final RegExp _confidentialPattern = RegExp(
    r'\b(nda|confidential|proprietary|internal question bank|leaked)\b',
    caseSensitive: false,
  );

  /// Returns an error message if prohibited content is found, or null if valid.
  static String? validateSubmission(String text) {
    if (_emailPattern.hasMatch(text)) {
      return 'Remove personal email addresses before saving.';
    }
    if (_phonePattern.hasMatch(text)) {
      return 'Remove phone or personal contact numbers before saving.';
    }
    if (_confidentialPattern.hasMatch(text)) {
      return 'Remove confidential or NDA-restricted interview material.';
    }
    return null;
  }
}
