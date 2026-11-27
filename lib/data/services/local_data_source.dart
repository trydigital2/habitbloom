import 'dart:async';

import '../models/achievement.dart';
import '../models/app_user.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import 'data_source.dart';
import 'local_storage_service.dart';

class LocalDataSource implements HabitDataSource {
  LocalDataSource() : _store = LocalStorageService.instance;

  static const String _habitsKey = 'local.habits';
  static const String _logsKey = 'local.habit_logs';
  static const String _achievementsKey = 'local.achievements';
  static const String _usersKey = 'local.users';

  final LocalStorageService _store;
  final Map<String, StreamController<List<Habit>>> _habitControllers = {};
  final Map<String, StreamController<List<HabitLog>>> _logControllers = {};
  final Map<String, StreamController<List<Achievement>>>
  _achievementControllers = {};
  final Map<String, StreamController<AppUser?>> _userControllers = {};

  @override
  Stream<List<Habit>> watchHabits(String userId) {
    return _habitControllers.putIfAbsent(userId, () {
      return StreamController<List<Habit>>.broadcast(
        onListen: () => unawaited(_emitHabits(userId)),
      );
    }).stream;
  }

  @override
  Stream<List<HabitLog>> watchLogs(String userId) {
    return _logControllers.putIfAbsent(userId, () {
      return StreamController<List<HabitLog>>.broadcast(
        onListen: () => unawaited(_emitLogs(userId)),
      );
    }).stream;
  }

  @override
  Stream<List<Achievement>> watchAchievements(String userId) {
    return _achievementControllers.putIfAbsent(userId, () {
      return StreamController<List<Achievement>>.broadcast(
        onListen: () => unawaited(_emitAchievements(userId)),
      );
    }).stream;
  }

  @override
  Stream<AppUser?> watchUser(String userId) {
    return _userControllers.putIfAbsent(userId, () {
      return StreamController<AppUser?>.broadcast(
        onListen: () => unawaited(_emitUser(userId)),
      );
    }).stream;
  }

  @override
  Future<List<Habit>> getHabits(String userId) async {
    final items = await _readHabits();
    return items.where((habit) => habit.userId == userId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<List<HabitLog>> getLogs(String userId) async {
    final items = await _readLogs();
    return items.where((log) => log.userId == userId).toList()
      ..sort((a, b) => a.completionDate.compareTo(b.completionDate));
  }

  @override
  Future<List<HabitLog>> getLogsForHabit({
    required String habitId,
    required String userId,
  }) async {
    final logs = await getLogs(userId);
    return logs.where((log) => log.habitId == habitId).toList();
  }

  @override
  Future<String> addHabit(Habit habit) async {
    final items = await _readHabits();
    final saved = habit.copyWith(id: habit.id.isEmpty ? _newId() : habit.id);
    items.removeWhere((item) => item.id == saved.id);
    items.add(saved);
    await _writeHabits(items);
    await _emitHabits(saved.userId);
    return saved.id;
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    final items = await _readHabits();
    final index = items.indexWhere((item) => item.id == habit.id);
    if (index == -1) return;
    items[index] = habit;
    await _writeHabits(items);
    await _emitHabits(habit.userId);
  }

  @override
  Future<void> deleteHabit({
    required String habitId,
    required String userId,
  }) async {
    final habits = await _readHabits();
    final logs = await _readLogs();
    habits.removeWhere(
      (habit) => habit.id == habitId && habit.userId == userId,
    );
    logs.removeWhere((log) => log.habitId == habitId && log.userId == userId);
    await _writeHabits(habits);
    await _writeLogs(logs);
    await _emitHabits(userId);
    await _emitLogs(userId);
  }

  @override
  Future<void> setCompletion(HabitLog log) async {
    final logs = await _readLogs();
    logs.removeWhere((item) => item.id == log.id);
    logs.add(log);
    await _writeLogs(logs);
    await _emitLogs(log.userId);
  }

  @override
  Future<void> removeCompletion(String logId) async {
    final logs = await _readLogs();
    final target = logs.where((log) => log.id == logId).firstOrNull;
    if (target == null) return;
    logs.removeWhere((log) => log.id == logId);
    await _writeLogs(logs);
    await _emitLogs(target.userId);
  }

  @override
  Future<void> unlockAchievement(Achievement achievement) async {
    final items = await _readAchievements();
    if (items.any((item) => item.id == achievement.id)) return;
    items.add(achievement);
    await _writeAchievements(items);
    await _emitAchievements(achievement.userId);
  }

  @override
  Future<AppUser?> getUser(String userId) async {
    final users = await _store.readMap(_usersKey);
    final record = users[userId];
    if (record == null) return null;
    return AppUser.fromJson(Map<String, dynamic>.from(record as Map));
  }

  @override
  Future<void> upsertUser(AppUser user) async {
    final users = await _store.readMap(_usersKey);
    final existing = users[user.id];
    final updated = user.toJson();
    if (existing is Map) {
      final merged = Map<String, dynamic>.from(existing);
      merged.addAll(updated);
      users[user.id] = merged;
    } else {
      users[user.id] = updated;
    }
    await _store.writeMap(_usersKey, users);
    await _emitUser(user.id);
  }

  @override
  Future<void> updateFcmToken(String userId, String? token) async {
    final user = await getUser(userId);
    if (user == null) return;
    await upsertUser(
      user.copyWith(fcmToken: token, fcmTokenCleared: token == null),
    );
  }

  @override
  Future<void> deleteAllUserData(String userId) async {
    final habits = await _readHabits();
    final logs = await _readLogs();
    final achievements = await _readAchievements();
    final users = await _store.readMap(_usersKey);
    await _writeHabits(habits.where((item) => item.userId != userId).toList());
    await _writeLogs(logs.where((item) => item.userId != userId).toList());
    await _writeAchievements(
      achievements.where((item) => item.userId != userId).toList(),
    );
    users.remove(userId);
    await _store.writeMap(_usersKey, users);
    await _emitUser(userId);
    await _emitHabits(userId);
    await _emitLogs(userId);
    await _emitAchievements(userId);
  }

  Future<List<Habit>> _readHabits() async {
    return (await _store.readList(_habitsKey)).map(Habit.fromJson).toList();
  }

  Future<List<HabitLog>> _readLogs() async {
    return (await _store.readList(_logsKey)).map(HabitLog.fromJson).toList();
  }

  Future<List<Achievement>> _readAchievements() async {
    return (await _store.readList(
      _achievementsKey,
    )).map(Achievement.fromJson).toList();
  }

  Future<void> _writeHabits(List<Habit> items) {
    return _store.writeList(
      _habitsKey,
      items.map((item) => item.toJson()).toList(),
    );
  }

  Future<void> _writeLogs(List<HabitLog> items) {
    return _store.writeList(
      _logsKey,
      items.map((item) => item.toJson()).toList(),
    );
  }

  Future<void> _writeAchievements(List<Achievement> items) {
    return _store.writeList(
      _achievementsKey,
      items.map((item) => item.toJson()).toList(),
    );
  }

  Future<void> _emitUser(String userId) async {
    final controller = _userControllers[userId];
    if (controller == null || !controller.hasListener) return;
    controller.add(await getUser(userId));
  }

  Future<void> _emitHabits(String userId) async {
    final controller = _habitControllers[userId];
    if (controller == null || !controller.hasListener) return;
    controller.add(await getHabits(userId));
  }

  Future<void> _emitLogs(String userId) async {
    final controller = _logControllers[userId];
    if (controller == null || !controller.hasListener) return;
    controller.add(await getLogs(userId));
  }

  Future<void> _emitAchievements(String userId) async {
    final controller = _achievementControllers[userId];
    if (controller == null || !controller.hasListener) return;
    controller.add(
      (await _readAchievements())
          .where((item) => item.userId == userId)
          .toList()
        ..sort((a, b) => b.unlockedAt.compareTo(a.unlockedAt)),
    );
  }

  String _newId() =>
      DateTime.now().microsecondsSinceEpoch.toString() +
      DateTime.now().millisecondsSinceEpoch.remainder(100000).toString();
}
