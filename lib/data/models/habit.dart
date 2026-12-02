import '../../core/constants/habit_catalog.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/json_utils.dart';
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

  bool get isDaily => frequency == HabitFrequency.daily;

  bool get isEveryDay => isDaily || selectedDays.length == 7;

  int get scheduledDaysPerWeek => isDaily ? 7 : selectedDays.length;

  DateTime? nextScheduledDay(DateTime from) {
    final created = DateUtilsX.startOfDay(createdAt);
    var cursor = DateUtilsX.startOfDay(from);
    if (cursor.isBefore(created)) cursor = created;
    for (var offset = 0; offset < 8; offset++) {
      final day = DateUtilsX.addDays(cursor, offset);
      if (isScheduledOn(day)) return day;
    }
    return null;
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
    final reminderTime = JsonX.asStringOrNull(json['reminderTime']);
    return Habit(
      id: JsonX.asString(json['id'] ?? json['habitId']),
      userId: JsonX.asString(json['userId']),
      title: JsonX.asString(json['title']),
      description: JsonX.asString(json['description']),
      category: JsonX.asString(json['category'], HabitCatalog.defaultCategory),
      frequency: HabitFrequency.from(
        JsonX.asString(json['frequency'], 'daily'),
      ),
      selectedDays: DateUtilsX.normalizedWeekdays(
        JsonX.asIntList(json['selectedDays']),
      ),
      reminderTime: reminderTime,
      reminderEnabled: json['reminderEnabled'] == null
          ? reminderTime != null
          : JsonX.asBool(json['reminderEnabled']),
      icon: JsonX.asString(json['icon'], HabitCatalog.defaultIcon),
      colorValue: JsonX.asInt(json['color']),
      createdAt: JsonX.asDateTime(json['createdAt']),
      isActive: JsonX.asBool(json['isActive'], true),
      goal: JsonX.asString(json['goal']),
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
