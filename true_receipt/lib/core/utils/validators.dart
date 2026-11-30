/// Contains reusable validation helpers for auth and form screens.
class Validators {
  Validators._();

  /// Validates that an email address follows a standard pattern.
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required.';
    }

    final trimmedValue = value.trim();
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*$',
    );

    if (!emailRegex.hasMatch(trimmedValue)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  /// Validates that the supplied password is not empty.
  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required.';
    }

    return null;
  }

  /// Verifies that a password meets a basic demo security requirement.
  static String? validateRegistrationPassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Password is required.';
    }

    if (value.length < 8) {
      return 'Password must be at least 8 characters long.';
    }

    return null;
  }

  /// Validates that a required text field is not blank.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }
}
