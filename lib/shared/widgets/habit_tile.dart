import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/habit_catalog.dart';
import '../../data/models/habit.dart';
import 'app_card.dart';
import 'habit_icon_badge.dart';

class HabitTile extends StatelessWidget {
  const HabitTile({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.onToggle,
    this.onTap,
    this.subtitle,
    this.streak,
    this.compact = false,
    this.trailing,
    this.showCheckbox = true,
  });

  final Habit habit;
  final bool isCompleted;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  final String? subtitle;
  final int? streak;
  final bool compact;
  final Widget? trailing;
  final bool showCheckbox;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = resolveHabitColor(habit.colorValue);
    final info = HabitCatalog.category(habit.category);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: <Widget>[
          HabitIconBadge(habit: habit, size: compact ? 42 : 48),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    decoration: isCompleted ? TextDecoration.lineThrough : null,
                    color: isCompleted
                        ? theme.colorScheme.onSurface.withValues(alpha: 0.5)
                        : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle ?? '${info.label}  •  ${habit.scheduleLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                if (streak != null && streak! > 0) ...<Widget>[
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 13,
                        color: color,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '$streak day streak',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (trailing != null)
            trailing!
          else if (showCheckbox)
            Semantics(
              button: true,
              selected: isCompleted,
              child: GestureDetector(
                onTap: onToggle,
                child: DoneCheck(isDone: isCompleted, color: color),
              ),
            ),
        ],
      ),
    );
  }
}
