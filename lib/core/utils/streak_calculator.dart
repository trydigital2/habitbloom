import '../../core/utils/date_utils.dart';
import '../../data/models/habit.dart';

class StreakCalculator {
  static int currentStreak({
    required Habit habit,
    required Set<String> completionDates,
    DateTime? today,
  }) {
    final reference = DateUtilsX.startOfDay(today ?? DateTime.now());
    var cursor = reference;
    var streak = 0;
    var checked = 0;

    while (checked < 3660 &&
        !cursor.isBefore(DateUtilsX.startOfDay(habit.createdAt))) {
      checked++;
      final key = DateUtilsX.dateKey(cursor);
      if (!habit.isScheduledOn(cursor)) {
        cursor = DateUtilsX.addDays(cursor, -1);
        continue;
      }
      if (!completionDates.contains(key)) {
        if (DateUtilsX.isSameDay(cursor, reference)) {
          cursor = DateUtilsX.addDays(cursor, -1);
          continue;
        }
        break;
      }
      streak++;
      cursor = DateUtilsX.addDays(cursor, -1);
    }
    return streak;
  }

  static int longestStreak({
    required Habit habit,
    required Set<String> completionDates,
    DateTime? today,
  }) {
    final end = DateUtilsX.startOfDay(today ?? DateTime.now());
    final start = DateUtilsX.startOfDay(habit.createdAt);
    if (end.isBefore(start)) return 0;

    var cursor = start;
    var current = 0;
    var longest = 0;
    var checked = 0;

    while (!cursor.isAfter(end) && checked < 3660) {
      checked++;
      if (habit.isScheduledOn(cursor)) {
        final key = DateUtilsX.dateKey(cursor);
        if (completionDates.contains(key)) {
          current++;
          if (current > longest) longest = current;
        } else {
          current = 0;
        }
      }
      cursor = DateUtilsX.addDays(cursor, 1);
    }
    return longest;
  }

  static Map<String, bool> statusForRange({
    required Habit habit,
    required Set<String> completionDates,
    required List<DateTime> days,
  }) {
    return <String, bool>{
      for (final day in days)
        DateUtilsX.dateKey(day):
            habit.isScheduledOn(day) &&
            completionDates.contains(DateUtilsX.dateKey(day)),
    };
  }

  static DateTime? lastCompletion({required Set<String> completionDates}) {
    DateTime? latest;
    for (final key in completionDates) {
      final date = DateUtilsX.tryDateFromKey(key);
      if (date == null) continue;
      if (latest == null || date.isAfter(latest)) latest = date;
    }
    return latest;
  }

  static int scheduledDaysInRange({
    required Habit habit,
    required List<DateTime> days,
  }) {
    return days.where((day) => habit.isScheduledOn(day)).length;
  }
}
