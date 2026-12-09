import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/achievement.dart';
import '../data/models/enums.dart';
import '../data/services/achievement_engine.dart';
import 'auth_provider.dart';
import 'core_providers.dart';
import 'mutation_state.dart';

final achievementsProvider = StreamProvider<List<Achievement>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return Stream<List<Achievement>>.value(const <Achievement>[]);
  }
  return ref.watch(achievementRepositoryProvider).watchAchievements(user.id);
});

final unlockedTypesProvider = Provider<Set<AchievementType>>((ref) {
  return ref
          .watch(achievementsProvider)
          .valueOrNull
          ?.map((achievement) => achievement.type)
          .toSet() ??
      const <AchievementType>{};
});

final achievementControllerProvider =
    StateNotifierProvider<AchievementController, MutationState>((ref) {
      return AchievementController(ref);
    });

class AchievementController extends StateNotifier<MutationState> {
  AchievementController(this._ref) : super(MutationState.initial);

  final Ref _ref;

  Future<bool> evaluate() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return false;

    final habits = await _ref.read(habitRepositoryProvider).getHabits(user.id);
    final logs = await _ref.read(habitLogRepositoryProvider).getLogs(user.id);
    final unlocked =
        (await _ref
                .read(achievementRepositoryProvider)
                .getAchievements(user.id))
            .map((achievement) => achievement.type)
            .toSet();
    final earned = AchievementEngine.evaluate(
      habits: habits,
      logs: logs,
      alreadyUnlocked: unlocked,
    );
    if (earned.isEmpty) return false;

    for (final type in earned) {
      final achievement = Achievement.unlocked(userId: user.id, type: type);
      await _ref.read(achievementRepositoryProvider).unlock(achievement);
    }
    state = MutationState(message: 'New achievement unlocked');
    await _notify(earned.first);
    return true;
  }

  Future<void> _notify(AchievementType type) async {
    final enabled =
        _ref.read(userProfileProvider).value?.notificationsEnabled ?? true;
    if (!enabled) return;
    final achievement = Achievement.unlocked(userId: '', type: type);
    await _ref
        .read(notificationServiceProvider)
        .showInstantNotification(
          title: 'Achievement unlocked',
          body: achievement.title,
        );
  }
}
