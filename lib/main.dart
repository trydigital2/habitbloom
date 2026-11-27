import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as timezone;

import 'app.dart';
import 'data/services/firebase_service.dart';
import 'data/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  timezone.initializeTimeZones();
  await FirebaseService.initialize();
  await NotificationService.instance.initialize();
  runApp(const ProviderScope(child: HabitBloomApp()));
}
