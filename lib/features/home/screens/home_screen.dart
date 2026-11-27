import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/habit.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/habits_provider.dart';
import '../../../providers/logs_provider.dart';
import '../../../providers/stats_provider.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/habit_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../widgets/dashboard_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProfileProvider);
    final habitsAsync = ref.watch(habitsProvider);
    final logsAsync = ref.watch(logsProvider);
    final state = ref.watch(trackingControllerProvider);
    final today = DateUtilsX.today();
    final dateKey = DateUtilsX.dateKey(today);

    ref.listen(trackingControllerProvider, (previous, next) {
      showMutationFeedback(context, next.error, next.message);
    });

    if (userAsync.isLoading || habitsAsync.isLoading || logsAsync.isLoading) {
      return const Scaffold(
        body: AppLoading(message: 'Preparing your garden...'),
      );
    }
    if (userAsync.hasError || habitsAsync.hasError || logsAsync.hasError) {
      return Scaffold(
        body: AppError(
          message: habitsAsync.error?.toString() ?? AppStrings.somethingWrong,
          onRetry: () {
            ref.invalidate(habitsProvider);
            ref.invalidate(logsProvider);
            ref.invalidate(userProfileProvider);
          },
        ),
      );
    }

    final user = userAsync.value;
    final habits = ref.watch(activeHabitsProvider);
    final scheduled = ref.watch(todaysHabitsProvider);
    final completions = ref.watch(completionByHabitProvider(dateKey));
    final completed = scheduled
        .where((habit) => completions[habit.id] == true)
        .length;
    final insights = ref.watch(statsProvider).insights;
    final streaks = <String, int>{
      for (final insight in insights) insight.habit.id: insight.currentStreak,
    };
    final quoteIndex = today.day % AppStrings.motivationalQuotes.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.today),
        actions: <Widget>[
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.go('/profile/settings'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.pagePadding),
            child: UserAvatar(
              name: user?.name ?? 'Habit Bloomer',
              imagePath: user?.profileImage,
              radius: 18,
              onTap: () => context.go('/profile'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/habits/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New habit'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(habitsProvider);
          ref.invalidate(logsProvider);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.md,
            AppSpacing.pagePadding,
            100,
          ),
          children: <Widget>[
            DashboardHeader(
              name: user?.name ?? 'friend',
              completed: completed,
              scheduled: scheduled.length,
              quote: AppStrings.motivationalQuotes[quoteIndex],
            ),
            const SizedBox(height: AppSpacing.xxxl),
            SectionHeader(
              title: "Today's habits",
              subtitle: scheduled.isEmpty
                  ? 'Your schedule is clear today'
                  : '$completed of ${scheduled.length} completed',
              actionLabel: 'View all',
              onAction: () => context.go('/habits'),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (habits.isEmpty)
              EmptyState(
                icon: Icons.eco_rounded,
                title: AppStrings.noHabitsTitle,
                body: AppStrings.noHabitsBody,
                actionLabel: AppStrings.addHabit,
                onAction: () => context.go('/habits/new'),
              )
            else if (scheduled.isEmpty)
              EmptyState(
                icon: Icons.self_improvement_rounded,
                title: AppStrings.noHabitsToday,
                body: AppStrings.noHabitsTodayBody,
                actionLabel: AppStrings.addHabit,
                onAction: () => context.go('/habits/new'),
              )
            else
              ...scheduled.map(
                (habit) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _TodayHabitTile(
                    habit: habit,
                    isCompleted: completions[habit.id] == true,
                    streak: streaks[habit.id] ?? 0,
                    loading: state.loading,
                    onToggle: () => ref
                        .read(trackingControllerProvider.notifier)
                        .toggle(habit, today),
                    onTap: () => context.go('/habits/${habit.id}'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TodayHabitTile extends StatelessWidget {
  const _TodayHabitTile({
    required this.habit,
    required this.isCompleted,
    required this.streak,
    required this.loading,
    required this.onToggle,
    required this.onTap,
  });

  final Habit habit;
  final bool isCompleted;
  final int streak;
  final bool loading;
  final Future<bool> Function() onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HabitTile(
      habit: habit,
      isCompleted: isCompleted,
      streak: streak,
      onTap: onTap,
      onToggle: loading ? () {} : () => onToggle(),
    );
  }
}
