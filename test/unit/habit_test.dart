import 'package:flutter_test/flutter_test.dart';
import 'package:hibitbloom/data/models/enums.dart';
import 'package:hibitbloom/data/models/habit.dart';

void main() {
  test('daily habits report daily scheduling metadata', () {
    final habit = Habit.create(
      userId: 'user-1',
      title: 'Walk',
      createdAt: DateTime(2026, 11, 1),
    );

    expect(habit.isDaily, isTrue);
    expect(habit.isEveryDay, isTrue);
    expect(habit.scheduledDaysPerWeek, 7);
    expect(
      habit.nextScheduledDay(DateTime(2026, 11, 27)),
      DateTime(2026, 11, 27),
    );
  });

  test('weekly habits find the next selected weekday', () {
    final habit = Habit.create(
      userId: 'user-1',
      title: 'Review',
      frequency: HabitFrequency.weekly,
      selectedDays: const <int>[DateTime.monday],
      createdAt: DateTime(2026, 11, 1),
    );

    expect(habit.isDaily, isFalse);
    expect(habit.isEveryDay, isFalse);
    expect(habit.scheduledDaysPerWeek, 1);
    expect(
      habit.nextScheduledDay(DateTime(2026, 11, 24)),
      DateTime(2026, 11, 30),
    );
  });

  test('nextScheduledDay respects the habit creation date', () {
    final habit = Habit.create(
      userId: 'user-1',
      title: 'Journal',
      createdAt: DateTime(2026, 12, 5),
    );

    expect(habit.isScheduledOn(DateTime(2026, 12, 4)), isFalse);
    expect(
      habit.nextScheduledDay(DateTime(2026, 11, 27)),
      DateTime(2026, 12, 5),
    );
  });
}
