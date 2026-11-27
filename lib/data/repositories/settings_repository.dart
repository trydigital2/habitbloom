import 'package:flutter/material.dart';

import '../services/local_storage_service.dart';

class SettingsRepository {
  SettingsRepository() : _store = LocalStorageService.instance;

  static const String _themeKey = 'settings.theme_mode';
  static const String _notificationsKey = 'settings.notifications_enabled';
  static const String _onboardingKey = 'settings.onboarding_complete';
  static const String _categoryFilterKey = 'settings.category_filter';

  final LocalStorageService _store;

  Future<ThemeMode> readThemeMode() async {
    final value = await _store.readString(_themeKey) ?? 'system';
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> writeThemeMode(ThemeMode mode) {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    return _store.writeString(_themeKey, value);
  }

  Future<bool> readNotificationsEnabled() {
    return _store.readBool(_notificationsKey, fallback: true);
  }

  Future<void> writeNotificationsEnabled(bool enabled) {
    return _store.writeBool(_notificationsKey, enabled);
  }

  Future<bool> readOnboardingComplete() {
    return _store.readBool(_onboardingKey);
  }

  Future<void> writeOnboardingComplete() {
    return _store.writeBool(_onboardingKey, true);
  }

  Future<String?> readCategoryFilter() => _store.readString(_categoryFilterKey);

  Future<void> writeCategoryFilter(String value) {
    return _store.writeString(_categoryFilterKey, value);
  }
}
