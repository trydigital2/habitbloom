import '../../core/utils/json_utils.dart';

class HabitLog {
  const HabitLog({
    required this.id,
    required this.habitId,
    required this.userId,
    required this.completionDate,
    required this.isCompleted,
    required this.completedAt,
  });

  final String id;
  final String habitId;
  final String userId;
  final String completionDate;
  final bool isCompleted;
  final DateTime completedAt;

  HabitLog copyWith({
    String? id,
    String? habitId,
    String? userId,
    String? completionDate,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return HabitLog(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      userId: userId ?? this.userId,
      completionDate: completionDate ?? this.completionDate,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'habitId': habitId,
    'userId': userId,
    'completionDate': completionDate,
    'isCompleted': isCompleted,
    'completedAt': completedAt.toIso8601String(),
  };

  factory HabitLog.fromJson(Map<String, dynamic> json) {
    return HabitLog(
      id: JsonX.asString(json['id'] ?? json['logId']),
      habitId: JsonX.asString(json['habitId']),
      userId: JsonX.asString(json['userId']),
      completionDate: JsonX.asString(json['completionDate']),
      isCompleted: JsonX.asBool(json['isCompleted'], true),
      completedAt: JsonX.asDateTime(json['completedAt']),
    );
  }

  factory HabitLog.completed({
    required String userId,
    required String habitId,
    required String dateKey,
    String? id,
    DateTime? completedAt,
  }) {
    return HabitLog(
      id: id ?? '${userId}_${habitId}_$dateKey',
      habitId: habitId,
      userId: userId,
      completionDate: dateKey,
      isCompleted: true,
      completedAt: completedAt ?? DateTime.now(),
    );
  }
}
