import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../shared/widgets/progress_ring.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({
    super.key,
    required this.name,
    required this.completed,
    required this.scheduled,
    required this.quote,
  });

  final String name;
  final int completed;
  final int scheduled;
  final String quote;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = scheduled == 0 ? 0.0 : completed / scheduled;
    final now = DateTime.now();
    final greeting = _greeting(now.hour);
    final firstName = name.trim().isEmpty
        ? 'friend'
        : name.trim().split(RegExp(r'\s+')).first;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.78),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            DateUtilsX.formatFullDate(now),
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '$greeting, $firstName',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            '“$quote”',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: <Widget>[
              ProgressRing(
                progress: progress,
                size: 108,
                strokeWidth: 10,
                color: Colors.white,
                label: '${(progress * 100).round()}%',
                sublabel: 'today',
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(
                child: Column(
                  children: <Widget>[
                    _StatRow(
                      icon: Icons.check_circle_rounded,
                      label: AppStrings.completed,
                      value: '$completed',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _StatRow(
                      icon: Icons.radio_button_unchecked_rounded,
                      label: AppStrings.pending,
                      value: '${scheduled - completed}',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _StatRow(
                      icon: Icons.auto_awesome_rounded,
                      label: 'Scheduled',
                      value: '$scheduled',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _greeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.9)),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.86),
              fontSize: 13,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
