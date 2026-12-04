import 'package:orbit_investment_tracker/core/constants/app_strings.dart';

// validation
abstract final class InputSanitizer {
  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9._]+$');
  static final RegExp _controlChars = RegExp(r'[\x00-\x1F\x7F]');

  // whitespace.
  static String sanitizeText(String input) {
    return input.replaceAll(_controlChars, '').trim();
  }

  static String sanitizePassword(String input) {
    return input.replaceAll(_controlChars, '');
  }

//validate user
  static String? validateUsername(String? rawValue) {
    final value = sanitizeText(rawValue ?? '');
    if (value.isEmpty) {
      return AppStrings.errUsernameEmpty;
    }
    if (value.length < 4 || value.length > 30) {
      return AppStrings.errUsernameLength;
    }
    if (!_usernamePattern.hasMatch(value)) {
      return AppStrings.errUsernameChars;
    }
    return null;
  }

  // password

  static String? validatePassword(String? rawValue) {
    final value = sanitizePassword(rawValue ?? '');
    if (value.isEmpty) {
      return AppStrings.errPasswordEmpty;
    }
    if (value.length < 8) {
      return AppStrings.errPasswordLength;
    }
    return null;
  }

  //  calculatro stirng
  static String sanitizeNumericString(String input) {
    return input
        .replaceAll(_controlChars, '')
        .replaceAll(',', '')
        .replaceAll('₹', '')
        .trim();
  }
}
