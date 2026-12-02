import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/core/utils/json_utils.dart';
import 'package:hibitbloom/data/models/achievement.dart';
import 'package:hibitbloom/data/models/app_user.dart';
import 'package:hibitbloom/data/models/enums.dart';
import 'package:hibitbloom/data/models/habit.dart';
import 'package:hibitbloom/data/models/habit_log.dart';

void main() {
  group('JsonX', () {
    test('coerces strings, numbers, and nulls to typed values', () {
      expect(JsonX.asString(42), '42');
      expect(JsonX.asString(null, 'fallback'), 'fallback');
      expect(JsonX.asStringOrNull(''), isNull);
      expect(JsonX.asStringOrNull(42), '42');

      expect(JsonX.asInt('12'), 12);
      expect(JsonX.asInt(12.9), 12);
      expect(JsonX.asInt('bad', 5), 5);
      expect(JsonX.asIntOrNull('7'), 7);
      expect(JsonX.asIntOrNull('bad'), isNull);

      expect(JsonX.asBool('TRUE'), isTrue);
      expect(JsonX.asBool(1), isTrue);
      expect(JsonX.asBool('0'), isFalse);
      expect(JsonX.asBool('unknown', true), isTrue);

      expect(JsonX.asIntList(<Object>['1', 2, 'x']), <int>[1, 2, 0]);
      expect(JsonX.asIntList(null), isEmpty);
    });

    test('parses dates and returns null for invalid input', () {
      expect(
        JsonX.asDateTime('2026-11-27T00:00:00.000Z'),
        DateTime.utc(2026, 11, 27),
      );
      expect(JsonX.asDateTimeOrNull('not-a-date'), isNull);
      expect(JsonX.asDateTimeOrNull(null), isNull);
    });
  });

  group('resilient model parsing', () {
    test('Habit.fromJson coerces loose field types', () {
      final habit = Habit.fromJson(<String, dynamic>{
        'id': 42,
        'userId': 7,
        'title': 'Walk',
        'selectedDays': <Object>['1', 3, 9, 'x'],
        'reminderEnabled': 'false',
        'color': 123.0,
        'createdAt': '2026-11-27T00:00:00.000Z',
        'isActive': 'true',
      });

      expect(habit.id, '42');
      expect(habit.userId, '7');
      expect(habit.selectedDays, <int>[1, 3]);
      expect(habit.reminderEnabled, isFalse);
      expect(habit.colorValue, 123);
      expect(habit.createdAt, DateTime.utc(2026, 11, 27));
      expect(habit.isActive, isTrue);
    });

    test('HabitLog.fromJson coerces loose field types', () {
      final log = HabitLog.fromJson(<String, dynamic>{
        'logId': 9,
        'habitId': 2,
        'isCompleted': 0,
        'completedAt': '2026-11-27T00:00:00.000Z',
      });

      expect(log.id, '9');
      expect(log.habitId, '2');
      expect(log.isCompleted, isFalse);
      expect(log.completedAt, DateTime.utc(2026, 11, 27));
    });

    test('AppUser.fromJson coerces loose field types', () {
      final user = AppUser.fromJson(<String, dynamic>{
        'userId': 1,
        'name': 2,
        'fcmToken': '',
        'notificationsEnabled': 'no',
      });

      expect(user.id, '1');
      expect(user.name, '2');
      expect(user.fcmToken, isNull);
      expect(user.notificationsEnabled, isTrue);
    });

    test('Achievement.fromJson fills catalog defaults', () {
      final achievement = Achievement.fromJson(<String, dynamic>{
        'userId': 'u1',
        'achievementType': 'streak_7',
        'color': 456.0,
      });

      expect(achievement.type, AchievementType.streak7);
      expect(achievement.id, 'u1_streak_7');
      expect(achievement.title, 'One Strong Week');
      expect(achievement.colorValue, 456);
    });
  });
}
