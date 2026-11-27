import '../../core/constants/habit_catalog.dart';
import '../../core/utils/date_utils.dart';
import 'enums.dart';

class Habit {
  const Habit({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.frequency,
    required this.selectedDays,
    required this.reminderTime,
    required this.reminderEnabled,
    required this.icon,
    required this.colorValue,
    required this.createdAt,
    required this.isActive,
    this.goal = '',
  });

  final String id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final HabitFrequency frequency;
  final List<int> selectedDays;
  final String? reminderTime;
  final bool reminderEnabled;
  final String icon;
  final int colorValue;
  final DateTime createdAt;
  final bool isActive;
  final String goal;

  Habit copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? category,
    HabitFrequency? frequency,
    List<int>? selectedDays,
    String? reminderTime,
    bool? reminderTimeCleared,
    bool? reminderEnabled,
    String? icon,
    int? colorValue,
    DateTime? createdAt,
    bool? isActive,
    String? goal,
  }) {
    return Habit(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      selectedDays: selectedDays ?? List<int>.from(this.selectedDays),
      reminderTime: reminderTimeCleared == true
          ? null
          : reminderTime ?? this.reminderTime,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      icon: icon ?? this.icon,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      goal: goal ?? this.goal,
    );
  }

  bool isScheduledOn(DateTime day) {
    if (day.isBefore(DateUtilsX.startOfDay(createdAt))) return false;
    switch (frequency) {
      case HabitFrequency.daily:
        return true;
      case HabitFrequency.weekly:
      case HabitFrequency.custom:
        return selectedDays.contains(day.weekday);
    }
  }

  String get scheduleLabel {
    switch (frequency) {
      case HabitFrequency.daily:
        return 'Every day';
      case HabitFrequency.weekly:
      case HabitFrequency.custom:
        if (selectedDays.length == 7) return 'Every day';
        return selectedDays.map(HabitCatalog.weekdayLabel).join(', ');
    }
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'userId': userId,
    'title': title,
    'description': description,
    'category': category,
    'frequency': frequency.value,
    'selectedDays': selectedDays,
    'reminderTime': reminderTime,
    'reminderEnabled': reminderEnabled,
    'icon': icon,
    'color': colorValue,
    'createdAt': createdAt.toIso8601String(),
    'isActive': isActive,
    'goal': goal,
  };

  factory Habit.fromJson(Map<String, dynamic> json) {
    final rawDays = json['selectedDays'];
    final days = rawDays is List
        ? rawDays.map((day) => int.tryParse(day.toString()) ?? 0).toList()
        : <int>[];
    return Habit(
      id: (json['id'] ?? json['habitId'] ?? '') as String,
      userId: (json['userId'] ?? '') as String,
      title: (json['title'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      category: (json['category'] ?? HabitCatalog.defaultCategory) as String,
      frequency: HabitFrequency.from((json['frequency'] ?? 'daily') as String),
      selectedDays: DateUtilsX.normalizedWeekdays(days),
      reminderTime: json['reminderTime'] as String?,
      reminderEnabled:
          json['reminderEnabled'] as bool? ?? json['reminderTime'] != null,
      icon: (json['icon'] ?? HabitCatalog.defaultIcon) as String,
      colorValue: (json['color'] as int?) ?? 0,
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      isActive: json['isActive'] as bool? ?? true,
      goal: (json['goal'] ?? '') as String,
    );
  }

  factory Habit.create({
    required String userId,
    required String title,
    String? description,
    String? category,
    HabitFrequency? frequency,
    List<int>? selectedDays,
    String? reminderTime,
    bool? reminderEnabled,
    String? icon,
    int? colorValue,
    String? goal,
    String? id,
    DateTime? createdAt,
  }) {
    return Habit(
      id: id ?? '',
      userId: userId,
      title: title.trim(),
      description: description ?? '',
      category: category ?? HabitCatalog.defaultCategory,
      frequency: frequency ?? HabitFrequency.daily,
      selectedDays: DateUtilsX.normalizedWeekdays(
        selectedDays ?? HabitCatalog.allWeekdays,
      ),
      reminderTime: reminderTime,
      reminderEnabled: reminderEnabled ?? reminderTime != null,
      icon: icon ?? HabitCatalog.defaultIcon,
      colorValue: colorValue ?? 0,
      createdAt: createdAt ?? DateTime.now(),
      isActive: true,
      goal: goal ?? '',
    );
  }
}
