import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/habit_catalog.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/streak_calculator.dart';
import '../../../data/models/habit.dart';
import '../../../data/models/habit_log.dart';
import '../../../providers/habits_provider.dart';
import '../../../providers/logs_provider.dart';
import '../../../providers/stats_provider.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/habit_icon_badge.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';

class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsProvider);
    final logsAsync = ref.watch(logsProvider);
    final state = ref.watch(habitControllerProvider);
    final tracking = ref.watch(trackingControllerProvider);

    ref.listen(habitControllerProvider, (previous, next) {
      showMutationFeedback(context, next.error, next.message);
    });

    if (habitsAsync.isLoading || logsAsync.isLoading) {
      return const Scaffold(
        body: AppLoading(message: 'Loading habit details...'),
      );
    }
    final habit = ref.watch(habitByIdProvider(habitId));
    if (habit == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Habit')),
        body: AppError(
          message: 'This habit no longer exists.',
          onRetry: () => context.go('/habits'),
        ),
      );
    }

    final logs =
        (logsAsync.value ?? const <HabitLog>[])
            .where((log) => log.habitId == habit.id && log.isCompleted)
            .toList()
          ..sort((a, b) => b.completionDate.compareTo(a.completionDate));
    final dates = logs.map((log) => log.completionDate).toSet();
    final insight = ref
        .watch(statsProvider)
        .insights
        .where((item) => item.habit.id == habit.id)
        .firstOrNull;
    final today = DateUtilsX.today();
    final isScheduledToday = habit.isScheduledOn(today);
    final isDoneToday = dates.contains(DateUtilsX.dateKey(today));
    final days = DateUtilsX.lastNDays(30);
    final statuses = StreakCalculator.statusForRange(
      habit: habit,
      completionDates: dates,
      days: days,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit details'),
        actions: <Widget>[
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'edit':
                  context.go('/habits/${habit.id}/edit');
                case 'toggle':
                  unawaited(
                    ref
                        .read(habitControllerProvider.notifier)
                        .setActive(habit.id, isActive: !habit.isActive),
                  );
                case 'delete':
                  unawaited(_delete(ref, habit));
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              const PopupMenuItem(value: 'edit', child: Text('Edit habit')),
              PopupMenuItem(
                value: 'toggle',
                child: Text(habit.isActive ? 'Pause habit' : 'Resume habit'),
              ),
              const PopupMenuItem(value: 'delete', child: Text('Delete habit')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.md,
          AppSpacing.pagePadding,
          120,
        ),
        children: <Widget>[
          _HeroCard(habit: habit),
          const SizedBox(height: AppSpacing.xl),
          if (!habit.isActive)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: const Row(
                  children: <Widget>[
                    Icon(Icons.pause_circle_rounded, color: Colors.orange),
                    SizedBox(width: AppSpacing.sm),
                    Text('This habit is paused.'),
                  ],
                ),
              ),
            ),
          SectionHeader(
            title: 'Your progress',
            subtitle: 'Every small step counts',
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.7,
            children: <Widget>[
              StatTile(
                icon: Icons.local_fire_department_rounded,
                label: 'Current streak',
                value: '${insight?.currentStreak ?? 0}',
              ),
              StatTile(
                icon: Icons.emoji_events_outlined,
                label: 'Best streak',
                value: '${insight?.longestStreak ?? 0}',
              ),
              StatTile(
                icon: Icons.percent_rounded,
                label: 'Completion rate',
                value: '${((insight?.completionRate ?? 0) * 100).round()}%',
              ),
              StatTile(
                icon: Icons.check_circle_outline_rounded,
                label: 'Total done',
                value: '${insight?.totalCompletions ?? logs.length}',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: 'Last 30 days',
            subtitle: 'Each square is one day',
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Wrap(
              spacing: 7,
              runSpacing: 7,
              children: days.map((day) {
                final key = DateUtilsX.dateKey(day);
                final scheduled = habit.isScheduledOn(day);
                final done = statuses[key] == true;
                final color = done
                    ? HabitCatalog.category(habit.category).color
                    : scheduled
                    ? Theme.of(
                        context,
                      ).colorScheme.outline.withValues(alpha: 0.28)
                    : Colors.transparent;
                return Tooltip(
                  message:
                      '${DateUtilsX.formatShortDate(day)} — ${done
                          ? 'Done'
                          : scheduled
                          ? 'Missed'
                          : 'Rest day'}',
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: scheduled
                            ? Colors.transparent
                            : Theme.of(
                                context,
                              ).colorScheme.outline.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: 'Recent activity',
            subtitle: logs.isEmpty
                ? 'No completions yet'
                : '${logs.length} completed days',
          ),
          const SizedBox(height: AppSpacing.md),
          if (logs.isEmpty)
            AppCard(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'Mark this habit done and your history will appear here.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ...logs
                .take(12)
                .map(
                  (log) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          Icons.check_circle_rounded,
                          color: HabitCatalog.category(habit.category).color,
                        ),
                        title: Text(
                          DateUtilsX.formatFullDate(
                            DateUtilsX.dateFromKey(log.completionDate),
                          ),
                        ),
                        subtitle: Text(
                          'Completed at ${DateUtilsX.formatDisplayTime(log.completedAt)}',
                        ),
                        trailing: IconButton(
                          tooltip: 'Undo',
                          icon: const Icon(Icons.undo_rounded),
                          onPressed: () => ref
                              .read(trackingControllerProvider.notifier)
                              .undo(
                                habit,
                                DateUtilsX.dateFromKey(log.completionDate),
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
        ],
      ),
      bottomNavigationBar: isScheduledToday && habit.isActive
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  AppSpacing.sm,
                  AppSpacing.pagePadding,
                  AppSpacing.sm,
                ),
                child: PrimaryButton(
                  label: isDoneToday ? 'Done for today ✓' : 'Mark as done',
                  icon: isDoneToday
                      ? Icons.check_rounded
                      : Icons.add_task_rounded,
                  loading: tracking.loading || state.loading,
                  onPressed: isDoneToday
                      ? () => ref
                            .read(trackingControllerProvider.notifier)
                            .undo(habit, today)
                      : () => ref
                            .read(trackingControllerProvider.notifier)
                            .toggle(habit, today),
                ),
              ),
            )
          : null,
    );
  }

  Future<void> _delete(WidgetRef ref, Habit habit) async {
    final confirmed = await showAppConfirmation(
      context: ref.context,
      title: AppStrings.deleteHabitTitle,
      body: AppStrings.deleteHabitBody,
    );
    if (!confirmed) return;
    final deleted = await ref
        .read(habitControllerProvider.notifier)
        .deleteHabit(habit.id);
    if (deleted && ref.context.mounted) ref.context.go('/habits');
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.habit});

  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final info = HabitCatalog.category(habit.category);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              HabitIconBadge(habit: habit, size: 64),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      info.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: info.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (habit.description.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Text(
              habit.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              _Info(
                icon: Icons.calendar_today_rounded,
                text: habit.scheduleLabel,
              ),
              if (habit.goal.isNotEmpty)
                _Info(icon: Icons.track_changes_rounded, text: habit.goal),
              if (habit.reminderEnabled && habit.reminderTime != null)
                _Info(
                  icon: Icons.alarm_rounded,
                  text: DateUtilsX.formatTimeOfDay(
                    DateUtilsX.timeFromString(habit.reminderTime!),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
