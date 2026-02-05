class Validators {
  static final RegExp _passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$',
  );

  static String? validateEmail(String email) {
    if (email.trim().isEmpty) return 'Email is required';
    if (!email.contains('@')) return 'Enter a valid email address';
    return null;
  }

  static String? loginValidatePassword(String password) {
    if (password.isEmpty) return 'Password is required';
    return null;
  }

  static String? validatePassword(String password) {
    if (password.isEmpty) return 'Password is required';
    if (!_passwordRegex.hasMatch(password)) {
      return 'Password must contain:\n'
          '• At least 8 characters\n'
          '• One uppercase letter\n'
          '• One lowercase letter\n'
          '• One number\n'
          '• One special character';
    }
    return null;
  }

  static String? validateRequired(String value, String fieldName) {
    if (value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? validatePhone(String value) {
    if (value.trim().isEmpty) return 'Phone number is required';
    // Optional basic validation:
    if (value.trim().length < 7) return 'Enter a valid phone number';
    return null;
  }

  static String? validateDropdown(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required';
    return null;
  }

  static String? validateDate(String value) {
    if (value.trim().isEmpty) {
      return 'Birthday is required';
    }

    try {
      // Expected format: yyyy-MM-dd
      final parts = value.split('-');
      if (parts.length != 3) {
        return 'Invalid date format';
      }

      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      final birthDate = DateTime(year, month, day);
      final today = DateTime.now();

      int age = today.year - birthDate.year;

      // ---------------- AGE RULE ----------------
      if (age < 6) {
        return 'Invalid age! Please add the correct age';
      }

      if (birthDate.isAfter(today)) {
        return 'Birthday cannot be in the future';
      }

      return null;
    } catch (_) {
      return 'Invalid date';
    }
  }
}
