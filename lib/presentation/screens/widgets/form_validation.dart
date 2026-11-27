class FormValidation {
  // Account registration
  static String? usernameValidation(String? text) {
    final value = text?.trim() ?? '';
    if (value.isEmpty) {
      return 'Please enter your username';
    }
    if (value.length < 3) {
      return 'Username must contain at least 3 characters';
    }
    return null;
  }

  static String? nameValidation(String? text) {
    final value = text?.trim() ?? '';
    if (value.isEmpty) {
      return 'Please enter your name';
    }
    if (value.length < 3) {
      return 'Name must contain at least 3 characters';
    }
    return null;
  }

  static String? emailValidation(String? text) {
    final value = text?.trim() ?? '';
    if (value.isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  static String? passwordValidation(String? text) {
    if (text == null || text.isEmpty) {
      return 'Please enter your password';
    }
    if (text.length < 5) {
      return 'Password must be at least 5 characters long';
    }
    return null;
  }

  static String? confirmPasswordValidation(
    String? confirmPassword,
    String password,
  ) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (confirmPassword != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Bulk and customization enquiries
  static String? phoneValidation(String? text) {
    final value = text?.trim() ?? '';
    if (value.isEmpty) {
      return 'Please enter your phone number';
    }
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
      return 'Phone number must be exactly 10 digits';
    }
    return null;
  }

  static String? commentValidation(String? text) {
    if (text == null || text.trim().isEmpty) {
      return 'Please enter your message';
    }
    return null;
  }

  // Address details used by customization / delivery forms
  static String? addressValidation(String? text) {
    if (text == null || text.trim().isEmpty) {
      return 'Please enter your address';
    }
    return null;
  }

  static String? cityValidation(String? text) {
    if (text == null || text.trim().isEmpty) {
      return 'Please enter your city';
    }
    return null;
  }

  static String? stateValidation(String? text) {
    if (text == null || text.trim().isEmpty) {
      return 'Please enter your state';
    }
    return null;
  }

  static String? countryValidation(String? text) {
    if (text == null || text.trim().isEmpty) {
      return 'Please enter your country';
    }
    return null;
  }

  static String? pinCodeValidation(String? text) {
    final value = text?.trim() ?? '';
    if (value.isEmpty) {
      return 'Please enter your pin code';
    }
    if (!RegExp(r'^[0-9]{6}$').hasMatch(value)) {
      return 'Pin code must be exactly 6 digits';
    }
    return null;
  }
}
