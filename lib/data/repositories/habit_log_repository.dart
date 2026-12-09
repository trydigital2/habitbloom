import '../../core/config/app_config.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/habit_log.dart';
import '../services/data_source.dart';
import '../services/firestore_data_source.dart';
import '../services/local_data_source.dart';

class HabitLogRepository {
  HabitLogRepository(this._dataSource);

  factory HabitLogRepository.create() {
    return HabitLogRepository(
      AppConfig.useFirebase ? FirestoreDataSource() : LocalDataSource(),
    );
  }

  final HabitDataSource _dataSource;

  Stream<List<HabitLog>> watchLogs(String userId) =>
      _dataSource.watchLogs(userId);

  Future<List<HabitLog>> getLogs(String userId) => _dataSource.getLogs(userId);

  Future<List<HabitLog>> getLogsForHabit({
    required String habitId,
    required String userId,
  }) {
    return _dataSource.getLogsForHabit(habitId: habitId, userId: userId);
  }

  Future<HabitLog?> getCompletion({
    required String userId,
    required String habitId,
    required DateTime day,
  }) async {
    final logs = await getLogsForHabit(habitId: habitId, userId: userId);
    final key = DateUtilsX.dateKey(day);
    return logs
        .where((log) => log.isCompleted && log.completionDate == key)
        .firstOrNull;
  }

  Future<void> complete({
    required String userId,
    required String habitId,
    required DateTime day,
  }) async {
    final log = HabitLog.completed(
      userId: userId,
      habitId: habitId,
      dateKey: DateUtilsX.dateKey(day),
      id: IdGenerator.logId(
        userId: userId,
        habitId: habitId,
        dateKey: DateUtilsX.dateKey(day),
      ),
    );
    await _dataSource.setCompletion(log);
  }

  Future<void> undo({
    required String userId,
    required String habitId,
    required DateTime day,
  }) async {
    final id = IdGenerator.logId(
      userId: userId,
      habitId: habitId,
      dateKey: DateUtilsX.dateKey(day),
    );
    await _dataSource.removeCompletion(id);
  }
}
