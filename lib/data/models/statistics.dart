import '../models/habit.dart';

class DailyProgress {
  const DailyProgress({
    required this.date,
    required this.scheduled,
    required this.completed,
  });

  final DateTime date;
  final int scheduled;
  final int completed;

  double get rate => scheduled == 0 ? 0 : completed / scheduled;
  int get missed => scheduled - completed;
  int get completionPercent => (rate * 100).round();
  bool get isPerfect => scheduled > 0 && completed == scheduled;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'date': date.toIso8601String(),
    'scheduled': scheduled,
    'completed': completed,
  };
}

class HabitInsight {
  const HabitInsight({
    required this.habit,
    required this.currentStreak,
    required this.longestStreak,
    required this.completionRate,
    required this.totalCompletions,
    required this.missedDays,
    required this.lastCompleted,
  });

  final Habit habit;
  final int currentStreak;
  final int longestStreak;
  final double completionRate;
  final int totalCompletions;
  final int missedDays;
  final DateTime? lastCompleted;
}

class StatisticsSummary {
  const StatisticsSummary({
    required this.daily,
    required this.weekly,
    required this.monthly,
    required this.insights,
    required this.totalCompletions,
    required this.activeHabits,
    required this.overallCompletionRate,
    required this.consistencyScore,
    required this.bestHabits,
    required this.missedHabits,
  });

  final List<DailyProgress> daily;
  final List<DailyProgress> weekly;
  final List<DailyProgress> monthly;
  final List<HabitInsight> insights;
  final int totalCompletions;
  final int activeHabits;
  final double overallCompletionRate;
  final double consistencyScore;
  final List<HabitInsight> bestHabits;
  final List<HabitInsight> missedHabits;

  double get weeklyAverage {
    if (weekly.isEmpty) return 0;
    return weekly.fold<double>(0, (sum, item) => sum + item.rate) /
        weekly.length;
  }

  double get monthlyAverage {
    if (monthly.isEmpty) return 0;
    return monthly.fold<double>(0, (sum, item) => sum + item.rate) /
        monthly.length;
  }

  double get averageDailyRate {
    if (daily.isEmpty) return 0;
    return daily.fold<double>(0, (sum, item) => sum + item.rate) / daily.length;
  }

  int get perfectDays => daily.where((item) => item.isPerfect).length;

  int get missedDays => daily.fold<int>(0, (sum, item) => sum + item.missed);

  bool get hasActivity => totalCompletions > 0;

  int get currentStreak {
    int best = 0;
    for (final insight in insights) {
      if (insight.currentStreak > best) best = insight.currentStreak;
    }
    return best;
  }

  int get longestStreak {
    int best = 0;
    for (final insight in insights) {
      if (insight.longestStreak > best) best = insight.longestStreak;
    }
    return best;
  }
}
