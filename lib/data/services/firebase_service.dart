import 'package:firebase_core/firebase_core.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../firebase_options.dart';

class FirebaseService {
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;
    if (!AppConfig.useFirebase) return;
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    _initialized = true;
  }

  static bool get isInitialized => _initialized;

  static AppException mapError(
    Object error, [
    String fallback = 'Something went wrong',
  ]) {
    if (error is AppException) return error;
    if (error is FirebaseException) {
      return StorageException(error.message ?? fallback, code: error.code);
    }
    return StorageException(fallback);
  }
}
