import 'package:hibitbloom/core/utils/date_utils.dart';
import 'package:hibitbloom/data/models/enums.dart';
import 'package:hibitbloom/data/models/habit.dart';
import 'package:hibitbloom/data/models/habit_log.dart';
import 'package:hibitbloom/data/services/achievement_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unlocks first milestones and removes already unlocked ones', () {
    final today = DateTime(2026, 11, 27);
    final habit = Habit.create(
      userId: 'user-1',
      title: 'Read',
      createdAt: DateUtilsX.addDays(today, -10),
    );
    final logs = <HabitLog>[
      HabitLog.completed(
        userId: 'user-1',
        habitId: habit.id,
        dateKey: DateUtilsX.dateKey(today),
      ),
    ];

    final unlocked = AchievementEngine.evaluate(
      habits: <Habit>[habit],
      logs: logs,
      alreadyUnlocked: const <AchievementType>{AchievementType.firstHabit},
      today: today,
    );

    expect(unlocked, contains(AchievementType.firstCompletion));
    expect(unlocked, isNot(contains(AchievementType.firstHabit)));
  });

  test('unlocks streak and perfect week badges for a full week', () {
    final today = DateTime(2026, 11, 27);
    final habit = Habit.create(
      userId: 'user-1',
      title: 'Walk',
      createdAt: DateUtilsX.addDays(today, -10),
    );
    final logs = List<HabitLog>.generate(
      7,
      (index) => HabitLog.completed(
        userId: 'user-1',
        habitId: habit.id,
        dateKey: DateUtilsX.dateKey(DateUtilsX.addDays(today, -index)),
      ),
    );

    final unlocked = AchievementEngine.evaluate(
      habits: <Habit>[habit],
      logs: logs,
      alreadyUnlocked: const <AchievementType>{},
      today: today,
    );

    expect(unlocked, contains(AchievementType.firstHabit));
    expect(unlocked, contains(AchievementType.firstCompletion));
    expect(unlocked, contains(AchievementType.streak3));
    expect(unlocked, contains(AchievementType.streak7));
    expect(unlocked, contains(AchievementType.perfectWeek));
  });
}
