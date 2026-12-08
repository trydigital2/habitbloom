import '../../core/utils/date_utils.dart';
import '../../core/utils/streak_calculator.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/statistics.dart';

class StatsCalculator {
  static StatisticsSummary calculate({
    required List<Habit> habits,
    required List<HabitLog> logs,
    DateTime? today,
  }) {
    final reference = DateUtilsX.startOfDay(today ?? DateTime.now());
    final activeHabits = habits.where((habit) => habit.isActive).toList();
    final completionMap = <String, Set<String>>{};
    for (final log in logs.where((log) => log.isCompleted)) {
      completionMap
          .putIfAbsent(log.habitId, () => <String>{})
          .add(log.completionDate);
    }

    final days = DateUtilsX.lastNDays(30, end: reference);
    final daily = days.map((day) {
      var scheduled = 0;
      var completed = 0;
      for (final habit in activeHabits) {
        if (!habit.isScheduledOn(day)) continue;
        scheduled++;
        if (completionMap[habit.id]?.contains(DateUtilsX.dateKey(day)) ??
            false) {
          completed++;
        }
      }
      return DailyProgress(
        date: day,
        scheduled: scheduled,
        completed: completed,
      );
    }).toList();

    final insights = activeHabits.map((habit) {
      final completions = completionMap[habit.id] ?? const <String>{};
      final scheduledDays = StreakCalculator.scheduledDaysInRange(
        habit: habit,
        days: days,
      );
      final completedDays = days
          .where(
            (day) =>
                habit.isScheduledOn(day) &&
                completions.contains(DateUtilsX.dateKey(day)),
          )
          .length;
      final missedDays = scheduledDays - completedDays;
      return HabitInsight(
        habit: habit,
        currentStreak: StreakCalculator.currentStreak(
          habit: habit,
          completionDates: completions,
          today: reference,
        ),
        longestStreak: StreakCalculator.longestStreak(
          habit: habit,
          completionDates: completions,
          today: reference,
        ),
        completionRate: scheduledDays == 0 ? 0 : completedDays / scheduledDays,
        totalCompletions: completions.length,
        missedDays: missedDays < 0 ? 0 : missedDays,
        lastCompleted: StreakCalculator.lastCompletion(
          completionDates: completions,
        ),
      );
    }).toList();

    final totalScheduled = daily.fold<int>(
      0,
      (sum, item) => sum + item.scheduled,
    );
    final totalCompletedDaily = daily.fold<int>(
      0,
      (sum, item) => sum + item.completed,
    );
    final overallRate = totalScheduled == 0
        ? 0.0
        : totalCompletedDaily / totalScheduled;
    final weekly = daily.sublist(daily.length >= 7 ? daily.length - 7 : 0);
    final weeklyAverage = weekly.isEmpty
        ? 0.0
        : weekly.fold<double>(0, (sum, item) => sum + item.rate) /
              weekly.length;
    var longest = 0;
    for (final insight in insights) {
      if (insight.longestStreak > longest) longest = insight.longestStreak;
    }
    final streakScore = (longest > 30 ? 30 : longest) / 30;
    final consistencyScore =
        (overallRate * 0.5 + weeklyAverage * 0.3 + streakScore * 0.2) * 100;

    final best = List<HabitInsight>.from(insights)
      ..sort((a, b) {
        final rate = b.completionRate.compareTo(a.completionRate);
        if (rate != 0) return rate;
        return b.totalCompletions.compareTo(a.totalCompletions);
      });
    final missed = List<HabitInsight>.from(insights)
      ..sort((a, b) => b.missedDays.compareTo(a.missedDays));

    return StatisticsSummary(
      daily: daily,
      weekly: weekly,
      monthly: daily,
      insights: insights,
      totalCompletions: totalCompletedDaily,
      activeHabits: activeHabits.length,
      overallCompletionRate: overallRate,
      consistencyScore: consistencyScore.clamp(0, 100).toDouble(),
      bestHabits: best
          .where((item) => item.totalCompletions > 0)
          .take(3)
          .toList(),
      missedHabits: missed
          .where((item) => item.missedDays > 0)
          .take(3)
          .toList(),
    );
  }
}
