enum HabitFrequency {
  daily('daily', 'Every day'),
  weekly('weekly', 'A few days a week'),
  custom('custom', 'Custom days');

  const HabitFrequency(this.value, this.label);

  final String value;
  final String label;

  static HabitFrequency from(String value) {
    return HabitFrequency.values.firstWhere(
      (frequency) => frequency.value == value,
      orElse: () => HabitFrequency.daily,
    );
  }
}

enum AchievementType {
  firstCompletion('first_completion'),
  streak3('streak_3'),
  streak7('streak_7'),
  streak30('streak_30'),
  consistency('consistency'),
  tenHabits('ten_habits'),
  perfectWeek('perfect_week'),
  firstHabit('first_habit');

  const AchievementType(this.value);

  final String value;

  static AchievementType from(String value) {
    return AchievementType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => AchievementType.firstCompletion,
    );
  }
}
