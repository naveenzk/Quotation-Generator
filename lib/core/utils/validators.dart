/// Form field validators used across all modules.
abstract final class Validators {
  static final RegExp _email = RegExp(r'^[\w\.\-+]+@[\w\-]+(\.[\w\-]+)+$');
  static final RegExp _phone = RegExp(r'^[+]?[0-9\s\-()]{7,20}$');
  static final RegExp _numeric = RegExp(r'^-?\d*\.?\d+$');

  static String? required(String? value, [String field = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value, {bool optional = true}) {
    if (value == null || value.trim().isEmpty) {
      return optional ? null : 'Email is required';
    }
    if (!_email.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? url(String? value, {bool optional = true}) {
    if (value == null || value.trim().isEmpty) {
      return optional ? null : 'Link is required';
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.isAbsolute || !uri.hasAuthority) {
      return 'Enter a valid link (e.g. https://...)';
    }
    return null;
  }

  static String? phone(String? value, {bool optional = true}) {
    if (value == null || value.trim().isEmpty) {
      return optional ? null : 'Phone is required';
    }
    if (!_phone.hasMatch(value.trim())) return 'Enter a valid phone number';
    return null;
  }

  static String? number(String? value,
      {bool optional = false, String field = 'Value'}) {
    if (value == null || value.trim().isEmpty) {
      return optional ? null : '$field is required';
    }
    if (!_numeric.hasMatch(value.trim())) return '$field must be a number';
    return null;
  }

  static String? nonNegativeNumber(String? value,
      {bool optional = false, String field = 'Value'}) {
    final base = number(value, optional: optional, field: field);
    if (base != null) return base;
    if (value == null || value.trim().isEmpty) return null;
    if (double.parse(value.trim()) < 0) return '$field cannot be negative';
    return null;
  }

  static String? percent(String? value,
      {bool optional = true, String field = 'Percentage'}) {
    if (value == null || value.trim().isEmpty) {
      return optional ? null : '$field is required';
    }
    if (!_numeric.hasMatch(value.trim())) return '$field must be a number';
    final v = double.parse(value.trim());
    if (v < 0 || v > 100) return '$field must be between 0 and 100';
    return null;
  }
}
