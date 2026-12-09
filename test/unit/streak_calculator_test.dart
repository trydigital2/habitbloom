import 'package:hibitbloom/core/utils/date_utils.dart';
import 'package:hibitbloom/core/utils/streak_calculator.dart';
import 'package:hibitbloom/data/models/enums.dart';
import 'package:hibitbloom/data/models/habit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'current streak skips an uncompleted today without breaking history',
    () {
      final today = DateTime(2026, 11, 27);
      final habit = Habit.create(
        userId: 'user-1',
        title: 'Read',
        createdAt: DateUtilsX.addDays(today, -10),
      );
      final dates = <String>{
        for (var i = 1; i <= 3; i++)
          DateUtilsX.dateKey(DateUtilsX.addDays(today, -i)),
      };

      expect(
        StreakCalculator.currentStreak(
          habit: habit,
          completionDates: dates,
          today: today,
        ),
        3,
      );
    },
  );

  test('current and longest streak count consecutive completions', () {
    final today = DateTime(2026, 11, 27);
    final habit = Habit.create(
      userId: 'user-1',
      title: 'Meditate',
      createdAt: DateUtilsX.addDays(today, -10),
    );
    final dates = <String>{
      for (var i = 0; i < 4; i++)
        DateUtilsX.dateKey(DateUtilsX.addDays(today, -i)),
    };

    expect(
      StreakCalculator.currentStreak(
        habit: habit,
        completionDates: dates,
        today: today,
      ),
      4,
    );
    expect(
      StreakCalculator.longestStreak(
        habit: habit,
        completionDates: dates,
        today: today,
      ),
      4,
    );
  });

  test('last completion ignores malformed stored dates', () {
    expect(
      StreakCalculator.lastCompletion(
        completionDates: const <String>{'2026-11-26', 'bad', '2026-11-27'},
      ),
      DateTime(2026, 11, 27),
    );
    expect(
      StreakCalculator.lastCompletion(completionDates: const <String>{'bad'}),
      isNull,
    );
    expect(
      StreakCalculator.lastCompletion(completionDates: const <String>{}),
      isNull,
    );
  });

  test('custom schedule ignores rest days', () {
    final today = DateTime(2026, 11, 27);
    final habit = Habit.create(
      userId: 'user-1',
      title: 'Monday check-in',
      frequency: HabitFrequency.weekly,
      selectedDays: const <int>[DateTime.monday],
      createdAt: DateUtilsX.addDays(today, -30),
    );

    expect(habit.isScheduledOn(today), isFalse);
    expect(
      StreakCalculator.currentStreak(
        habit: habit,
        completionDates: const <String>{},
        today: today,
      ),
      0,
    );
  });
}
