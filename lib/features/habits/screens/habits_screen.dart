import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/habit_catalog.dart';
import '../../../data/models/habit.dart';
import '../../../providers/habits_provider.dart';
import '../../../providers/stats_provider.dart';
import '../../../shared/widgets/app_error.dart';
import '../../../shared/widgets/app_loading.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/habit_tile.dart';
import '../../../shared/widgets/section_header.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  String _statusFilter = 'all';
  String _categoryFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final habitsAsync = ref.watch(habitsProvider);
    final streaks = <String, int>{
      for (final insight in ref.watch(statsProvider).insights)
        insight.habit.id: insight.currentStreak,
    };

    ref.listen(habitControllerProvider, (previous, next) {
      showMutationFeedback(context, next.error, next.message);
    });

    if (habitsAsync.isLoading) {
      return const Scaffold(
        body: AppLoading(message: 'Loading your habits...'),
      );
    }
    if (habitsAsync.hasError) {
      return Scaffold(
        body: AppError(
          message: habitsAsync.error?.toString() ?? AppStrings.somethingWrong,
          onRetry: () => ref.invalidate(habitsProvider),
        ),
      );
    }

    final allHabits = habitsAsync.value ?? const <Habit>[];
    final habits = allHabits.where((habit) {
      final statusMatch =
          _statusFilter == 'all' ||
          (_statusFilter == 'active' && habit.isActive) ||
          (_statusFilter == 'paused' && !habit.isActive);
      final categoryMatch =
          _categoryFilter == 'all' || habit.category == _categoryFilter;
      return statusMatch && categoryMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.myHabits),
        actions: <Widget>[
          IconButton(
            tooltip: 'Statistics',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () => context.go('/statistics'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/habits/new'),
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.addHabit),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePadding,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _StatusChips(
                    value: _statusFilter,
                    onChanged: (v) => setState(() => _statusFilter = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
              ),
              children: <Widget>[
                _CategoryChip(
                  label: 'All',
                  selected: _categoryFilter == 'all',
                  onSelected: () => setState(() => _categoryFilter = 'all'),
                ),
                ...HabitCatalog.categories.map(
                  (category) => _CategoryChip(
                    label: category.label,
                    selected: _categoryFilter == category.key,
                    onSelected: () =>
                        setState(() => _categoryFilter = category.key),
                    color: category.color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: habits.isEmpty
                ? EmptyState(
                    icon: Icons.checklist_rounded,
                    title: allHabits.isEmpty
                        ? AppStrings.noHabitsTitle
                        : 'No habits match',
                    body: allHabits.isEmpty
                        ? AppStrings.noHabitsBody
                        : 'Try a different filter or add a new habit.',
                    actionLabel: AppStrings.addHabit,
                    onAction: () => context.go('/habits/new'),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pagePadding,
                      0,
                      AppSpacing.pagePadding,
                      100,
                    ),
                    itemCount: habits.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: SectionHeader(
                            title:
                                '${habits.length} habit${habits.length == 1 ? '' : 's'}',
                            subtitle: 'Tap a habit to see its history',
                          ),
                        );
                      }
                      final habit = habits[index - 1];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: HabitTile(
                          habit: habit,
                          isCompleted: false,
                          showCheckbox: false,
                          streak: streaks[habit.id],
                          subtitle: !habit.isActive
                              ? 'Paused  •  ${habit.scheduleLabel}'
                              : null,
                          onTap: () => context.go('/habits/${habit.id}'),
                          onToggle: () {},
                          trailing: _buildMenu(habit),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenu(Habit habit) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        switch (value) {
          case 'edit':
            context.go('/habits/${habit.id}/edit');
          case 'toggle':
            unawaited(_toggleActive(habit));
          case 'delete':
            unawaited(_delete(habit));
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
    );
  }

  Future<void> _delete(Habit habit) async {
    final confirmed = await showAppConfirmation(
      context: context,
      title: AppStrings.deleteHabitTitle,
      body: AppStrings.deleteHabitBody,
    );
    if (!confirmed || !mounted) return;
    await ref.read(habitControllerProvider.notifier).deleteHabit(habit.id);
  }

  Future<void> _toggleActive(Habit habit) async {
    await ref
        .read(habitControllerProvider.notifier)
        .setActive(habit.id, isActive: !habit.isActive);
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      segments: const <ButtonSegment<String>>[
        ButtonSegment(value: 'all', label: Text('All')),
        ButtonSegment(value: 'active', label: Text('Active')),
        ButtonSegment(value: 'paused', label: Text('Paused')),
      ],
      selected: <String>{value},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        avatar: color == null
            ? null
            : CircleAvatar(backgroundColor: color, radius: 4),
      ),
    );
  }
}
