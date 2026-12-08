import 'package:hibitbloom/core/utils/date_utils.dart';
import 'package:hibitbloom/data/models/enums.dart';
import 'package:hibitbloom/data/models/habit.dart';
import 'package:hibitbloom/data/models/habit_log.dart';
import 'package:hibitbloom/data/services/stats_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stats summarize the last 7 days and streak insights', () {
    final today = DateTime(2026, 11, 27);
    final habit = Habit.create(
      userId: 'user-1',
      title: 'Walk',
      createdAt: DateUtilsX.addDays(today, -40),
    );
    final logs = List<HabitLog>.generate(
      7,
      (index) => HabitLog.completed(
        userId: 'user-1',
        habitId: habit.id,
        dateKey: DateUtilsX.dateKey(DateUtilsX.addDays(today, -index)),
      ),
    );

    final summary = StatsCalculator.calculate(
      habits: <Habit>[habit],
      logs: logs,
      today: today,
    );

    expect(summary.daily, hasLength(30));
    expect(summary.weekly, hasLength(7));
    expect(summary.weeklyAverage, 1.0);
    expect(summary.totalCompletions, 7);
    expect(summary.activeHabits, 1);
    expect(summary.insights.single.currentStreak, 7);
    expect(summary.insights.single.completionRate, closeTo(7 / 30, 0.001));
    expect(summary.perfectDays, 7);
    expect(summary.hasActivity, isTrue);
    expect(summary.averageDailyRate, closeTo(7 / 30, 0.001));
  });

  test('missed and best habit lists are populated from history', () {
    final today = DateTime(2026, 11, 27);
    final consistent = Habit.create(
      userId: 'user-1',
      title: 'Water',
      createdAt: DateUtilsX.addDays(today, -40),
    );
    final inconsistent = Habit.create(
      userId: 'user-1',
      title: 'Stretch',
      createdAt: DateUtilsX.addDays(today, -40),
    );
    final logs = <HabitLog>[
      HabitLog.completed(
        userId: 'user-1',
        habitId: consistent.id,
        dateKey: DateUtilsX.dateKey(today),
      ),
    ];

    final summary = StatsCalculator.calculate(
      habits: <Habit>[consistent, inconsistent],
      logs: logs,
      today: today,
    );

    expect(
      summary.bestHabits.map((item) => item.habit.id),
      contains(consistent.id),
    );
    expect(
      summary.missedHabits.map((item) => item.habit.id),
      containsAll(<String>[consistent.id, inconsistent.id]),
    );
  });

  test('off-schedule completions do not create negative missed days', () {
    final today = DateTime(2026, 11, 27);
    final weekly = Habit.create(
      userId: 'user-1',
      title: 'Gym',
      createdAt: DateUtilsX.addDays(today, -40),
      frequency: HabitFrequency.weekly,
      selectedDays: <int>[DateTime.monday, DateTime.wednesday, DateTime.friday],
    );
    final logs = <HabitLog>[
      HabitLog.completed(
        userId: 'user-1',
        habitId: weekly.id,
        dateKey: DateUtilsX.dateKey(DateUtilsX.addDays(today, -1)),
      ),
    ];

    final summary = StatsCalculator.calculate(
      habits: <Habit>[weekly],
      logs: logs,
      today: today,
    );

    final insight = summary.insights.single;
    expect(insight.completionRate, 0);
    expect(insight.missedDays, greaterThanOrEqualTo(0));
    expect(summary.totalCompletions, 0);
  });
}
