class Validators {
  static String? required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'This field is required' : null;

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    final parts = text.split('@');
    final validDots =
        !text.contains('..') &&
        parts.length == 2 &&
        !parts.first.startsWith('.') &&
        !parts.first.endsWith('.') &&
        !parts.last.startsWith('.') &&
        !parts.last.endsWith('.');
    return pattern.hasMatch(text) && validDots ? null : 'Enter a valid email';
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';
    return RegExp(r'^\+?\d{8,15}$').hasMatch(text)
        ? null
        : 'Enter a valid phone number';
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.length < 8) return 'Use at least 8 characters';
    if (!text.contains(RegExp(r'[A-Za-z]')) || !text.contains(RegExp(r'\d'))) {
      return 'Use both letters and numbers';
    }
    return null;
  }

  static String? price(String? value) {
    final number = double.tryParse(value?.trim() ?? '');
    return (number == null || !number.isFinite || number <= 0)
        ? 'Enter a price above 0'
        : null;
  }

  static String? quantity(String? value) {
    final number = int.tryParse(value?.trim() ?? '');
    return (number == null || number < 0) ? 'Enter 0 or more' : null;
  }
}
