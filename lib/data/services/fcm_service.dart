import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

class FcmService {
  FcmService() : _messaging = FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  Future<String?> initialize() async {
    try {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      final tokenStream = _messaging.onRegistered;
      await _messaging.register();
      final token = await tokenStream.first.timeout(
        const Duration(seconds: 5),
        onTimeout: () => '',
      );
      return token.isEmpty ? null : token;
    } catch (_) {
      return null;
    }
  }

  static Stream<RemoteMessage> get messages => FirebaseMessaging.onMessage;

  Future<void> unregister() => _messaging.unregister();
}
