import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/habit_catalog.dart';
import '../../data/models/habit.dart';

class HabitIconBadge extends StatelessWidget {
  const HabitIconBadge({
    super.key,
    required this.habit,
    this.size = 46,
    this.showBorder = false,
  });

  final Habit habit;
  final double size;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final color = resolveHabitColor(habit.colorValue);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: showBorder ? Border.all(color: color.withValues(alpha: 0.35)) : null,
      ),
      child: Icon(
        HabitCatalog.icon(habit.icon),
        color: color,
        size: size * 0.5,
      ),
    );
  }
}

class CategoryDot extends StatelessWidget {
  const CategoryDot({super.key, required this.category, this.size = 10});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final info = HabitCatalog.category(category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: info.color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
    );
  }
}

class DoneCheck extends StatelessWidget {
  const DoneCheck({super.key, required this.isDone, required this.color});

  final bool isDone;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: isDone ? color : Colors.transparent,
        border: Border.all(
          color: isDone ? color : AppColors.border,
          width: 2,
        ),
        shape: BoxShape.circle,
      ),
      child: isDone
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 17)
          : null,
    );
  }
}
