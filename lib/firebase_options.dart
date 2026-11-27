import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: 'replace-with-api-key',
      appId: 'replace-with-app-id',
      messagingSenderId: 'replace-with-sender-id',
      projectId: 'replace-with-project-id',
      storageBucket: 'replace-with-project-id.appspot.com',
      iosBundleId: 'com.habitbloom.app',
      androidClientId: 'replace-with-android-client-id',
    );
  }
}
