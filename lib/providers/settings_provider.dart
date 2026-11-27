import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_user.dart';
import '../data/repositories/settings_repository.dart';
import '../data/models/habit.dart';
import 'auth_provider.dart';
import 'core_providers.dart';
import 'habits_provider.dart';
import 'mutation_state.dart';

final themeControllerProvider =
    StateNotifierProvider<ThemeController, ThemeMode>((ref) {
      return ThemeController(ref, ref.read(settingsRepositoryProvider));
    });

class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController(this._ref, this._settings) : super(ThemeMode.system) {
    unawaited(_load());
  }

  final Ref _ref;
  final SettingsRepository _settings;

  Future<void> _load() async {
    state = await _settings.readThemeMode();
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await _settings.writeThemeMode(mode);
    await _persistUser();
  }

  void syncFromUser(AppUser? user) {
    if (user == null) return;
    final mode = _fromString(user.themeMode);
    if (mode != state) {
      state = mode;
      unawaited(_settings.writeThemeMode(mode));
    }
  }

  Future<void> _persistUser() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;
    final value = switch (state) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    if (user.themeMode != value) {
      await _ref
          .read(authRepositoryProvider)
          .updateUser(user.copyWith(themeMode: value));
      _ref.invalidate(userProfileProvider);
    }
  }

  ThemeMode _fromString(String value) {
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}

final notificationControllerProvider =
    StateNotifierProvider<NotificationController, MutationState>((ref) {
      return NotificationController(ref);
    });

class NotificationController extends StateNotifier<MutationState> {
  NotificationController(this._ref) : super(MutationState.initial);

  final Ref _ref;

  Future<bool> setEnabled(bool enabled) async {
    state = const MutationState(loading: true);
    try {
      final user = _ref.read(currentUserProvider);
      if (user == null) throw Exception('You need to be signed in');
      await _ref
          .read(authRepositoryProvider)
          .updateUser(user.copyWith(notificationsEnabled: enabled));
      _ref.invalidate(userProfileProvider);
      final habits = _ref.read(habitsProvider).valueOrNull ?? const <Habit>[];
      await _ref
          .read(notificationServiceProvider)
          .syncReminders(habits, enabled: enabled);
      if (enabled) await _initializeFcm(user.id);
      state = MutationState(
        message: enabled ? 'Reminders enabled' : 'Reminders disabled',
      );
      return true;
    } catch (error) {
      state = MutationState(error: error.toString());
      return false;
    }
  }

  Future<void> sendTestNotification() async {
    state = const MutationState(loading: true);
    try {
      await _ref
          .read(notificationServiceProvider)
          .showInstantNotification(
            title: 'HabitBloom reminder',
            body: 'This is how your habit reminders will look.',
          );
      state = const MutationState(message: 'Test notification sent');
    } catch (error) {
      state = MutationState(error: error.toString());
    }
  }

  Future<void> syncOnSignIn(String userId) async {
    final user = _ref.read(userProfileProvider).value;
    final habits = _ref.read(habitsProvider).valueOrNull ?? const <Habit>[];
    await _ref
        .read(notificationServiceProvider)
        .syncReminders(habits, enabled: user?.notificationsEnabled ?? true);
    if (user?.notificationsEnabled ?? true) await _initializeFcm(userId);
  }

  Future<void> _initializeFcm(String userId) async {
    final fcm = _ref.read(fcmServiceProvider);
    if (fcm == null) return;
    final token = await fcm.initialize();
    await _ref.read(userRepositoryProvider).updateFcmToken(userId, token);
  }
}
