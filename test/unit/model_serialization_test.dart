import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/data/models/achievement.dart';
import 'package:hibitbloom/data/models/app_user.dart';
import 'package:hibitbloom/data/models/enums.dart';
import 'package:hibitbloom/data/models/habit.dart';
import 'package:hibitbloom/data/models/habit_log.dart';

void main() {
  test('Habit survives a JSON round-trip', () {
    final habit = Habit.create(
      id: 'habit-1',
      userId: 'user-1',
      title: '  Drink water  ',
      description: 'Eight glasses',
      category: 'health',
      frequency: HabitFrequency.weekly,
      selectedDays: const <int>[1, 3, 5],
      reminderTime: '08:30',
      icon: 'water',
      colorValue: 0xFF4CAF78,
      goal: 'Stay hydrated',
      createdAt: DateTime(2026, 11, 1, 9),
    );

    final decoded = Habit.fromJson(habit.toJson());

    expect(decoded.id, habit.id);
    expect(decoded.userId, habit.userId);
    expect(decoded.title, 'Drink water');
    expect(decoded.description, habit.description);
    expect(decoded.frequency, HabitFrequency.weekly);
    expect(decoded.selectedDays, <int>[1, 3, 5]);
    expect(decoded.reminderTime, '08:30');
    expect(decoded.reminderEnabled, isTrue);
    expect(decoded.icon, 'water');
    expect(decoded.colorValue, habit.colorValue);
    expect(decoded.goal, 'Stay hydrated');
    expect(decoded.createdAt, habit.createdAt);
  });

  test('HabitLog survives a JSON round-trip', () {
    final log = HabitLog.completed(
      id: 'log-1',
      userId: 'user-1',
      habitId: 'habit-1',
      dateKey: '2026-11-27',
      completedAt: DateTime(2026, 11, 27, 8, 30),
    );

    final decoded = HabitLog.fromJson(log.toJson());

    expect(decoded.id, log.id);
    expect(decoded.userId, log.userId);
    expect(decoded.habitId, log.habitId);
    expect(decoded.completionDate, '2026-11-27');
    expect(decoded.isCompleted, isTrue);
    expect(decoded.completedAt, log.completedAt);
  });

  test('AppUser survives a JSON round-trip', () {
    final user = AppUser(
      id: 'user-1',
      name: 'Ada Lovelace',
      email: 'ada@example.com',
      profileImage: 'https://example.com/ada.jpg',
      createdAt: DateTime(2026, 1, 1),
      onboardingComplete: true,
      notificationsEnabled: false,
      themeMode: 'dark',
      fcmToken: 'token-1',
    );

    final decoded = AppUser.fromJson(user.toJson());

    expect(decoded.id, user.id);
    expect(decoded.name, user.name);
    expect(decoded.email, user.email);
    expect(decoded.profileImage, user.profileImage);
    expect(decoded.createdAt, user.createdAt);
    expect(decoded.onboardingComplete, isTrue);
    expect(decoded.notificationsEnabled, isFalse);
    expect(decoded.themeMode, 'dark');
    expect(decoded.fcmToken, 'token-1');
  });

  test('Achievement survives a JSON round-trip', () {
    final achievement = Achievement.unlocked(
      userId: 'user-1',
      type: AchievementType.streak7,
      unlockedAt: DateTime(2026, 11, 27),
    );

    final decoded = Achievement.fromJson(achievement.toJson());

    expect(decoded.id, achievement.id);
    expect(decoded.userId, achievement.userId);
    expect(decoded.type, AchievementType.streak7);
    expect(decoded.unlockedAt, achievement.unlockedAt);
    expect(decoded.title, achievement.title);
    expect(decoded.description, achievement.description);
    expect(decoded.icon, achievement.icon);
    expect(decoded.colorValue, achievement.colorValue);
  });
}
