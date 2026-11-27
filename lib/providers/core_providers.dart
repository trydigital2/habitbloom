import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../data/repositories/achievement_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/habit_log_repository.dart';
import '../data/repositories/habit_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/user_repository.dart';
import '../data/services/fcm_service.dart';
import '../data/services/firebase_service.dart';
import '../data/services/notification_service.dart';
import '../data/services/storage_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository.create();
});

final habitRepositoryProvider = Provider<HabitRepository>((ref) {
  return HabitRepository.create();
});

final habitLogRepositoryProvider = Provider<HabitLogRepository>((ref) {
  return HabitLogRepository.create();
});

final achievementRepositoryProvider = Provider<AchievementRepository>((ref) {
  return AchievementRepository.create();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository.create();
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

final profileImageServiceProvider = Provider<ProfileImageService>((ref) {
  if (AppConfig.useFirebase) return FirebaseProfileImageService();
  return LocalProfileImageService();
});

final fcmServiceProvider = Provider<FcmService?>((ref) {
  if (!AppConfig.useFirebase) return null;
  if (!FirebaseService.isInitialized) return null;
  return FcmService();
});
