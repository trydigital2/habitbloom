import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../models/achievement.dart';
import '../models/app_user.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import 'data_source.dart';

class FirestoreDataSource implements HabitDataSource {
  FirestoreDataSource() : _firestore = FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users {
    return _firestore.collection(AppConfig.usersCollection);
  }

  CollectionReference<Map<String, dynamic>> get _habits {
    return _firestore.collection(AppConfig.habitsCollection);
  }

  CollectionReference<Map<String, dynamic>> get _logs {
    return _firestore.collection(AppConfig.logsCollection);
  }

  CollectionReference<Map<String, dynamic>> get _achievements {
    return _firestore.collection(AppConfig.achievementsCollection);
  }

  @override
  Stream<List<Habit>> watchHabits(String userId) {
    return _habits
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => _mapHabits(snapshot));
  }

  @override
  Stream<List<HabitLog>> watchLogs(String userId) {
    return _logs
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => _mapLogs(snapshot));
  }

  @override
  Stream<List<Achievement>> watchAchievements(String userId) {
    return _achievements
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => _mapAchievements(snapshot));
  }

  @override
  Stream<AppUser?> watchUser(String userId) {
    return _users.doc(userId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      return AppUser.fromJson(data..putIfAbsent('id', () => userId));
    });
  }

  @override
  Future<List<Habit>> getHabits(String userId) async {
    final snapshot = await _habits.where('userId', isEqualTo: userId).get();
    return _mapHabits(snapshot);
  }

  @override
  Future<List<HabitLog>> getLogs(String userId) async {
    final snapshot = await _logs.where('userId', isEqualTo: userId).get();
    return _mapLogs(snapshot);
  }

  @override
  Future<List<HabitLog>> getLogsForHabit({
    required String habitId,
    required String userId,
  }) async {
    final snapshot = await _logs
        .where('userId', isEqualTo: userId)
        .where('habitId', isEqualTo: habitId)
        .get();
    return _mapLogs(snapshot);
  }

  @override
  Future<String> addHabit(Habit habit) async {
    try {
      final reference = _habits.doc();
      await reference.set(habit.copyWith(id: reference.id).toJson());
      return reference.id;
    } catch (error) {
      throw StorageException(
        'Could not save the habit',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> updateHabit(Habit habit) async {
    try {
      await _habits.doc(habit.id).set(habit.toJson(), SetOptions(merge: true));
    } catch (error) {
      throw StorageException(
        'Could not update the habit',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> deleteHabit({
    required String habitId,
    required String userId,
  }) async {
    try {
      final logs = await getLogsForHabit(habitId: habitId, userId: userId);
      final batch = _firestore.batch();
      batch.delete(_habits.doc(habitId));
      for (final log in logs) {
        batch.delete(_logs.doc(log.id));
      }
      await batch.commit();
    } catch (error) {
      throw StorageException(
        'Could not delete the habit',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> setCompletion(HabitLog log) async {
    try {
      await _logs.doc(log.id).set(log.toJson(), SetOptions(merge: true));
    } catch (error) {
      throw StorageException(
        'Could not save your progress',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> removeCompletion(String logId) async {
    try {
      await _logs.doc(logId).delete();
    } catch (error) {
      throw StorageException(
        'Could not undo your progress',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> unlockAchievement(Achievement achievement) async {
    try {
      await _achievements
          .doc(achievement.id)
          .set(achievement.toJson(), SetOptions(merge: true));
    } catch (error) {
      throw StorageException(
        'Could not unlock the achievement',
        code: error.toString(),
      );
    }
  }

  @override
  Future<AppUser?> getUser(String userId) async {
    final snapshot = await _users.doc(userId).get();
    final data = snapshot.data();
    if (data == null) return null;
    return AppUser.fromJson(data..putIfAbsent('id', () => userId));
  }

  @override
  Future<void> upsertUser(AppUser user) async {
    try {
      await _users.doc(user.id).set(user.toJson(), SetOptions(merge: true));
    } catch (error) {
      throw StorageException(
        'Could not save your profile',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> updateFcmToken(String userId, String? token) async {
    try {
      await _users.doc(userId).set(<String, dynamic>{
        'fcmToken': token,
      }, SetOptions(merge: true));
    } catch (error) {
      throw StorageException(
        'Could not update notification settings',
        code: error.toString(),
      );
    }
  }

  @override
  Future<void> deleteAllUserData(String userId) async {
    try {
      final habitDocs = await _habits.where('userId', isEqualTo: userId).get();
      final logDocs = await _logs.where('userId', isEqualTo: userId).get();
      final achievementDocs = await _achievements
          .where('userId', isEqualTo: userId)
          .get();
      final docs = <DocumentReference<Map<String, dynamic>>>[
        _users.doc(userId),
        ...habitDocs.docs.map((doc) => doc.reference),
        ...logDocs.docs.map((doc) => doc.reference),
        ...achievementDocs.docs.map((doc) => doc.reference),
      ];
      for (var start = 0; start < docs.length; start += 450) {
        final batch = _firestore.batch();
        for (final doc in docs.skip(start).take(450)) {
          batch.delete(doc);
        }
        await batch.commit();
      }
    } catch (error) {
      throw StorageException(
        'Could not delete your data',
        code: error.toString(),
      );
    }
  }

  List<Habit> _mapHabits(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map(
          (doc) => Habit.fromJson(doc.data()..putIfAbsent('id', () => doc.id)),
        )
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  List<HabitLog> _mapLogs(QuerySnapshot<Map<String, dynamic>> snapshot) {
    return snapshot.docs
        .map(
          (doc) =>
              HabitLog.fromJson(doc.data()..putIfAbsent('id', () => doc.id)),
        )
        .toList()
      ..sort((a, b) => a.completionDate.compareTo(b.completionDate));
  }

  List<Achievement> _mapAchievements(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.docs
        .map(
          (doc) =>
              Achievement.fromJson(doc.data()..putIfAbsent('id', () => doc.id)),
        )
        .toList()
      ..sort((a, b) => b.unlockedAt.compareTo(a.unlockedAt));
  }
}
