import '../../core/utils/date_utils.dart';
import '../../core/utils/streak_calculator.dart';
import '../models/achievement.dart';
import '../models/enums.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import 'stats_calculator.dart';

class AchievementEngine {
  static List<AchievementType> evaluate({
    required List<Habit> habits,
    required List<HabitLog> logs,
    required Set<AchievementType> alreadyUnlocked,
    DateTime? today,
  }) {
    final reference = DateUtilsX.startOfDay(today ?? DateTime.now());
    final candidates = <AchievementType>{};
    final activeHabits = habits.where((habit) => habit.isActive).toList();

    if (habits.isNotEmpty) candidates.add(AchievementType.firstHabit);
    if (logs.any((log) => log.isCompleted)) {
      candidates.add(AchievementType.firstCompletion);
    }
    if (activeHabits.length >= 10) candidates.add(AchievementType.tenHabits);

    final completionMap = <String, Set<String>>{};
    for (final log in logs.where((log) => log.isCompleted)) {
      completionMap
          .putIfAbsent(log.habitId, () => <String>{})
          .add(log.completionDate);
    }
    var longestStreak = 0;
    for (final habit in activeHabits) {
      final completions = completionMap[habit.id] ?? const <String>{};
      final current = StreakCalculator.currentStreak(
        habit: habit,
        completionDates: completions,
        today: reference,
      );
      final longest = StreakCalculator.longestStreak(
        habit: habit,
        completionDates: completions,
        today: reference,
      );
      if (current > longestStreak) longestStreak = current;
      if (longest > longestStreak) longestStreak = longest;
    }
    if (longestStreak >= 3) candidates.add(AchievementType.streak3);
    if (longestStreak >= 7) candidates.add(AchievementType.streak7);
    if (longestStreak >= 30) candidates.add(AchievementType.streak30);

    final stats = StatsCalculator.calculate(
      habits: habits,
      logs: logs,
      today: reference,
    );
    if (stats.activeHabits > 0 &&
        stats.overallCompletionRate >= 0.8 &&
        stats.totalCompletions >= 10) {
      candidates.add(AchievementType.consistency);
    }
    if (stats.weekly.length == 7 &&
        stats.weekly.every(
          (day) => day.scheduled > 0 && day.completed == day.scheduled,
        )) {
      candidates.add(AchievementType.perfectWeek);
    }

    candidates.removeWhere(alreadyUnlocked.contains);
    final order = Achievement.catalog
        .map((definition) => definition.type)
        .toList();
    return order.where(candidates.contains).toList();
  }
}
