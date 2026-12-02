import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/json_utils.dart';
import 'enums.dart';

class AchievementDefinition {
  const AchievementDefinition({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.colorValue,
  });

  final AchievementType type;
  final String title;
  final String description;
  final String icon;
  final int colorValue;

  IconData get iconData {
    switch (icon) {
      case 'eco':
        return Icons.eco_rounded;
      case 'sparkles':
        return Icons.auto_awesome_rounded;
      case 'flame':
        return Icons.local_fire_department_rounded;
      case 'calendar':
        return Icons.event_available_rounded;
      case 'park':
        return Icons.park_rounded;
      case 'target':
        return Icons.track_changes_rounded;
      case 'trophy':
        return Icons.emoji_events_rounded;
      case 'grid':
        return Icons.grid_view_rounded;
      default:
        return Icons.star_rounded;
    }
  }
}

class Achievement {
  const Achievement({
    required this.id,
    required this.userId,
    required this.type,
    required this.unlockedAt,
    required this.title,
    required this.description,
    required this.icon,
    required this.colorValue,
  });

  final String id;
  final String userId;
  final AchievementType type;
  final DateTime unlockedAt;
  final String title;
  final String description;
  final String icon;
  final int colorValue;

  static const List<AchievementDefinition> catalog = <AchievementDefinition>[
    AchievementDefinition(
      type: AchievementType.firstHabit,
      title: 'First Seed',
      description: 'Create your very first habit.',
      icon: 'eco',
      colorValue: 0xFF4CAF78,
    ),
    AchievementDefinition(
      type: AchievementType.firstCompletion,
      title: 'First Bloom',
      description: 'Complete your first habit.',
      icon: 'sparkles',
      colorValue: 0xFFF2C879,
    ),
    AchievementDefinition(
      type: AchievementType.streak3,
      title: 'Three in a Row',
      description: 'Keep a 3-day streak on any habit.',
      icon: 'flame',
      colorValue: 0xFFE68E5B,
    ),
    AchievementDefinition(
      type: AchievementType.streak7,
      title: 'One Strong Week',
      description: 'Keep a 7-day streak on any habit.',
      icon: 'calendar',
      colorValue: 0xFF7C9EE8,
    ),
    AchievementDefinition(
      type: AchievementType.streak30,
      title: 'Rooted Deep',
      description: 'Keep a 30-day streak on any habit.',
      icon: 'park',
      colorValue: 0xFF2E7D55,
    ),
    AchievementDefinition(
      type: AchievementType.consistency,
      title: 'Steady Gardener',
      description: 'Reach an 80% completion rate over 30 days.',
      icon: 'target',
      colorValue: 0xFF9B8CE8,
    ),
    AchievementDefinition(
      type: AchievementType.perfectWeek,
      title: 'Perfect Week',
      description: 'Complete every scheduled habit for seven days.',
      icon: 'trophy',
      colorValue: 0xFFF2C879,
    ),
    AchievementDefinition(
      type: AchievementType.tenHabits,
      title: 'Full Garden',
      description: 'Maintain ten active habits at once.',
      icon: 'grid',
      colorValue: 0xFF4FB8C4,
    ),
  ];

  static AchievementDefinition definition(AchievementType type) {
    return catalog.firstWhere(
      (definition) => definition.type == type,
      orElse: () => catalog.first,
    );
  }

  factory Achievement.unlocked({
    required String userId,
    required AchievementType type,
    DateTime? unlockedAt,
  }) {
    final definition = Achievement.definition(type);
    return Achievement(
      id: '${userId}_${type.value}',
      userId: userId,
      type: type,
      unlockedAt: unlockedAt ?? DateTime.now(),
      title: definition.title,
      description: definition.description,
      icon: definition.icon,
      colorValue: definition.colorValue,
    );
  }

  factory Achievement.fromJson(Map<String, dynamic> json) {
    final type = AchievementType.from(
      JsonX.asString(json['achievementType'] ?? json['type']),
    );
    final definition = Achievement.definition(type);
    final userId = JsonX.asString(json['userId']);
    return Achievement(
      id: JsonX.asString(
        json['id'] ?? json['achievementId'] ?? '${userId}_${type.value}',
      ),
      userId: userId,
      type: type,
      unlockedAt: JsonX.asDateTime(json['unlockedAt']),
      title: JsonX.asString(json['title'], definition.title),
      description: JsonX.asString(json['description'], definition.description),
      icon: JsonX.asString(json['icon'], definition.icon),
      colorValue: json['color'] == null
          ? definition.colorValue
          : JsonX.asInt(json['color'], definition.colorValue),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'userId': userId,
    'achievementType': type.value,
    'unlockedAt': unlockedAt.toIso8601String(),
    'title': title,
    'description': description,
    'icon': icon,
    'color': colorValue,
  };

  IconData get iconData {
    switch (icon) {
      case 'eco':
        return Icons.eco_rounded;
      case 'sparkles':
        return Icons.auto_awesome_rounded;
      case 'flame':
        return Icons.local_fire_department_rounded;
      case 'calendar':
        return Icons.event_available_rounded;
      case 'park':
        return Icons.park_rounded;
      case 'target':
        return Icons.track_changes_rounded;
      case 'trophy':
        return Icons.emoji_events_rounded;
      case 'grid':
        return Icons.grid_view_rounded;
      default:
        return Icons.star_rounded;
    }
  }

  int get color => colorValue == 0 ? AppColors.primary.toARGB32() : colorValue;
}
