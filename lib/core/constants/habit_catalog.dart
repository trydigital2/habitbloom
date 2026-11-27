import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class HabitIconOption {
  const HabitIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

class HabitCategoryInfo {
  const HabitCategoryInfo({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String key;
  final String label;
  final IconData icon;
  final Color color;
}

class HabitCatalog {
  static const List<HabitCategoryInfo> categories = <HabitCategoryInfo>[
    HabitCategoryInfo(
      key: 'health',
      label: 'Health',
      icon: Icons.favorite_rounded,
      color: Color(0xFFE78C8C),
    ),
    HabitCategoryInfo(
      key: 'fitness',
      label: 'Fitness',
      icon: Icons.fitness_center_rounded,
      color: Color(0xFF4CAF78),
    ),
    HabitCategoryInfo(
      key: 'mindfulness',
      label: 'Mindfulness',
      icon: Icons.self_improvement_rounded,
      color: Color(0xFF9B8CE8),
    ),
    HabitCategoryInfo(
      key: 'learning',
      label: 'Learning',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF7C9EE8),
    ),
    HabitCategoryInfo(
      key: 'productivity',
      label: 'Productivity',
      icon: Icons.bolt_rounded,
      color: Color(0xFFF2C879),
    ),
    HabitCategoryInfo(
      key: 'social',
      label: 'Social',
      icon: Icons.people_alt_rounded,
      color: Color(0xFF4FB8C4),
    ),
    HabitCategoryInfo(
      key: 'finance',
      label: 'Finance',
      icon: Icons.savings_rounded,
      color: Color(0xFF8CAE63),
    ),
    HabitCategoryInfo(
      key: 'other',
      label: 'Other',
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFFE68E5B),
    ),
  ];

  static const List<HabitIconOption> icons = <HabitIconOption>[
    HabitIconOption(
      key: 'water',
      label: 'Water',
      icon: Icons.local_drink_rounded,
    ),
    HabitIconOption(key: 'book', label: 'Read', icon: Icons.menu_book_rounded),
    HabitIconOption(
      key: 'run',
      label: 'Exercise',
      icon: Icons.directions_run_rounded,
    ),
    HabitIconOption(
      key: 'meditate',
      label: 'Meditate',
      icon: Icons.self_improvement_rounded,
    ),
    HabitIconOption(key: 'sleep', label: 'Sleep', icon: Icons.bedtime_rounded),
    HabitIconOption(
      key: 'journal',
      label: 'Journal',
      icon: Icons.edit_note_rounded,
    ),
    HabitIconOption(key: 'sun', label: 'Morning', icon: Icons.wb_sunny_rounded),
    HabitIconOption(key: 'code', label: 'Practice', icon: Icons.code_rounded),
    HabitIconOption(
      key: 'language',
      label: 'Language',
      icon: Icons.translate_rounded,
    ),
    HabitIconOption(
      key: 'music',
      label: 'Music',
      icon: Icons.music_note_rounded,
    ),
    HabitIconOption(
      key: 'healthy',
      label: 'Healthy food',
      icon: Icons.eco_rounded,
    ),
    HabitIconOption(
      key: 'heart',
      label: 'Gratitude',
      icon: Icons.favorite_rounded,
    ),
    HabitIconOption(
      key: 'walk',
      label: 'Walk',
      icon: Icons.directions_walk_rounded,
    ),
    HabitIconOption(
      key: 'clean',
      label: 'Tidy',
      icon: Icons.cleaning_services_rounded,
    ),
    HabitIconOption(key: 'money', label: 'Save', icon: Icons.savings_rounded),
    HabitIconOption(key: 'star', label: 'Custom', icon: Icons.star_rounded),
  ];

  static const String defaultCategory = 'health';
  static const String defaultIcon = 'star';

  static IconData icon(String key) {
    for (final option in icons) {
      if (option.key == key) return option.icon;
    }
    return Icons.star_rounded;
  }

  static String iconLabel(String key) {
    for (final option in icons) {
      if (option.key == key) return option.label;
    }
    return 'Custom';
  }

  static HabitCategoryInfo category(String key) {
    for (final info in categories) {
      if (info.key == key) return info;
    }
    return categories.last;
  }

  static List<int> get allWeekdays => const <int>[1, 2, 3, 4, 5, 6, 7];

  static String weekdayLabel(int weekday) {
    const labels = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return labels[(weekday - 1) % 7];
  }
}

Color resolveHabitColor(int value) =>
    value == 0 ? AppColors.primary : AppColors.habitColor(value);
