import '../config/app_config.dart';
import '../errors/app_exception.dart';

class Validators {
  static String? required(String? value, [String label = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? name(String? value) {
    final requiredError = required(value, 'Name');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, 'Email');
    if (requiredError != null) return requiredError;
    final pattern = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!pattern.hasMatch(value!.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final requiredError = required(value, 'Password');
    if (requiredError != null) return requiredError;
    if (value!.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    final requiredError = required(value, 'Confirm password');
    if (requiredError != null) return requiredError;
    if (value != password) return 'Passwords do not match';
    return null;
  }

  static String? habitTitle(String? value) {
    final requiredError = required(value, 'Habit title');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < 2) return 'Title must be at least 2 characters';
    if (value.trim().length > AppConfig.maxTitleLength) {
      return 'Title must be ${AppConfig.maxTitleLength} characters or fewer';
    }
    return null;
  }

  static String? habitDescription(String? value) {
    if (value == null) return null;
    if (value.trim().length > AppConfig.maxDescriptionLength) {
      return 'Description must be ${AppConfig.maxDescriptionLength} characters or fewer';
    }
    return null;
  }

  static String? validateOrThrow(String? error) {
    if (error == null) return null;
    throw ValidationException(error);
  }
}
