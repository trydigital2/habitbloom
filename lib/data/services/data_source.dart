import '../models/achievement.dart';
import '../models/app_user.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

abstract class HabitDataSource {
  Stream<List<Habit>> watchHabits(String userId);
  Stream<List<HabitLog>> watchLogs(String userId);
  Stream<List<Achievement>> watchAchievements(String userId);
  Stream<AppUser?> watchUser(String userId);

  Future<List<Habit>> getHabits(String userId);
  Future<List<HabitLog>> getLogs(String userId);
  Future<List<HabitLog>> getLogsForHabit({
    required String habitId,
    required String userId,
  });

  Future<String> addHabit(Habit habit);
  Future<void> updateHabit(Habit habit);
  Future<void> deleteHabit({required String habitId, required String userId});

  Future<void> setCompletion(HabitLog log);
  Future<void> removeCompletion(String logId);

  Future<void> unlockAchievement(Achievement achievement);

  Future<AppUser?> getUser(String userId);
  Future<void> upsertUser(AppUser user);
  Future<void> updateFcmToken(String userId, String? token);
  Future<void> deleteAllUserData(String userId);
}
