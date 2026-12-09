import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/utils/date_utils.dart';
import '../data/models/habit.dart';
import 'achievement_provider.dart';
import 'auth_provider.dart';
import 'core_providers.dart';
import 'mutation_state.dart';

final habitsProvider = StreamProvider<List<Habit>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream<List<Habit>>.value(const <Habit>[]);
  return ref.watch(habitRepositoryProvider).watchHabits(user.id);
});

final activeHabitsProvider = Provider<List<Habit>>((ref) {
  return ref
          .watch(habitsProvider)
          .valueOrNull
          ?.where((habit) => habit.isActive)
          .toList() ??
      const <Habit>[];
});

final todaysHabitsProvider = Provider<List<Habit>>((ref) {
  final today = DateUtilsX.today();
  return ref
      .watch(activeHabitsProvider)
      .where((habit) => habit.isScheduledOn(today))
      .toList();
});

final habitByIdProvider = Provider.family<Habit?, String>((ref, habitId) {
  final habits = ref.watch(habitsProvider).valueOrNull ?? const <Habit>[];
  return habits.where((habit) => habit.id == habitId).firstOrNull;
});

final habitControllerProvider =
    StateNotifierProvider<HabitController, MutationState>((ref) {
      return HabitController(ref);
    });

class HabitController extends StateNotifier<MutationState> {
  HabitController(this._ref) : super(MutationState.initial);

  final Ref _ref;

  Future<bool> createHabit(Habit habit) async {
    final current = _ref.read(currentUserProvider);
    if (current == null) return false;
    final habits = _ref.read(habitsProvider).valueOrNull ?? const <Habit>[];
    if (habits.length >= AppConfig.maxHabits) {
      state = MutationState(
        error: 'You can maintain up to ${AppConfig.maxHabits} habits',
      );
      return false;
    }
    return _run(() async {
      await _ref
          .read(habitRepositoryProvider)
          .addHabit(habit.copyWith(userId: current.id));
      await _syncReminders();
      await _ref.read(achievementControllerProvider.notifier).evaluate();
      return 'Habit created';
    });
  }

  Future<bool> updateHabit(Habit habit) async {
    return _run(() async {
      await _ref.read(habitRepositoryProvider).updateHabit(habit);
      await _syncReminders();
      return 'Habit updated';
    });
  }

  Future<bool> setActive(String habitId, {required bool isActive}) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return false;
    return _run(() async {
      await _ref
          .read(habitRepositoryProvider)
          .setActive(habitId, isActive: isActive, userId: user.id);
      await _syncReminders();
      return isActive ? 'Habit resumed' : 'Habit paused';
    });
  }

  Future<bool> deleteHabit(String habitId) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return false;
    return _run(() async {
      await _ref
          .read(habitRepositoryProvider)
          .deleteHabit(habitId: habitId, userId: user.id);
      await _ref.read(notificationServiceProvider).cancelHabitReminder(habitId);
      await _syncReminders();
      return 'Habit deleted';
    });
  }

  Future<void> _syncReminders() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return;
    final enabled =
        _ref.read(userProfileProvider).value?.notificationsEnabled ?? true;
    final habits = await _ref.read(habitRepositoryProvider).getHabits(user.id);
    await _ref
        .read(notificationServiceProvider)
        .syncReminders(habits, enabled: enabled);
  }

  Future<bool> _run(Future<String> Function() action) async {
    state = const MutationState(loading: true);
    try {
      final result = await action();
      state = MutationState(message: result);
      return true;
    } catch (error) {
      state = MutationState(error: error.toString());
      return false;
    }
  }
}
