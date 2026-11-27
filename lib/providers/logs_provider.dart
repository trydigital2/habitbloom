import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/date_utils.dart';
import '../data/models/habit.dart';
import '../data/models/habit_log.dart';
import 'achievement_provider.dart';
import 'auth_provider.dart';
import 'core_providers.dart';
import 'mutation_state.dart';

final logsProvider = StreamProvider<List<HabitLog>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream<List<HabitLog>>.value(const <HabitLog>[]);
  return ref.watch(habitLogRepositoryProvider).watchLogs(user.id);
});

final completionDatesProvider = Provider<Set<String>>((ref) {
  return ref
      .watch(logsProvider)
      .valueOrNull
      ?.where((log) => log.isCompleted)
      .map((log) => log.completionDate)
      .toSet() ??
      const <String>{};
});

final completionByHabitProvider = Provider.family<Map<String, bool>, String>((ref, dateKey) {
  final logs = ref.watch(logsProvider).valueOrNull ?? const <HabitLog>[];
  return <String, bool>{
    for (final log in logs)
      if (log.isCompleted && log.completionDate == dateKey) log.habitId: true,
  };
});

final trackingControllerProvider =
    StateNotifierProvider<TrackingController, MutationState>((ref) {
  return TrackingController(ref);
});

class TrackingController extends StateNotifier<MutationState> {
  TrackingController(this._ref) : super(MutationState.initial);

  final Ref _ref;

  Future<bool> toggle(Habit habit, DateTime day) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return false;
    final dateKey = DateUtilsX.dateKey(day);
    final completions = _ref.read(completionByHabitProvider(dateKey));
    final isDone = completions[habit.id] ?? false;
    return _run(
      () async {
        final repository = _ref.read(habitLogRepositoryProvider);
        if (isDone) {
          await repository.undo(
            userId: user.id,
            habitId: habit.id,
            day: day,
          );
        } else {
          await repository.complete(
            userId: user.id,
            habitId: habit.id,
            day: day,
          );
        }
        return isDone ? 'Completion undone' : 'Habit completed';
      },
      evaluateAchievements: !isDone,
    );
  }

  Future<bool> undo(Habit habit, DateTime day) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return false;
    return _run(() async {
      await _ref.read(habitLogRepositoryProvider).undo(
            userId: user.id,
            habitId: habit.id,
            day: day,
          );
      return 'Completion undone';
    });
  }

  Future<bool> _run(
    Future<String> Function() action, {
    bool evaluateAchievements = true,
  }) async {
    state = const MutationState(loading: true);
    try {
      final message = await action();
      state = MutationState(message: message);
      if (evaluateAchievements) {
        await _ref.read(achievementControllerProvider.notifier).evaluate();
      }
      return true;
    } catch (error) {
      state = MutationState(error: error.toString());
      return false;
    }
  }
}
