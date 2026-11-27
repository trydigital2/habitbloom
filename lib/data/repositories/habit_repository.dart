import '../../core/config/app_config.dart';
import '../../data/models/habit.dart';
import '../services/data_source.dart';
import '../services/firestore_data_source.dart';
import '../services/local_data_source.dart';

class HabitRepository {
  HabitRepository(this._dataSource);

  factory HabitRepository.create() {
    return HabitRepository(
      AppConfig.useFirebase ? FirestoreDataSource() : LocalDataSource(),
    );
  }

  final HabitDataSource _dataSource;

  Stream<List<Habit>> watchHabits(String userId) =>
      _dataSource.watchHabits(userId);

  Future<List<Habit>> getHabits(String userId) => _dataSource.getHabits(userId);

  Future<Habit> addHabit(Habit habit) async {
    final id = await _dataSource.addHabit(habit);
    return habit.copyWith(id: id);
  }

  Future<void> updateHabit(Habit habit) => _dataSource.updateHabit(habit);

  Future<void> setActive(
    String habitId, {
    required bool isActive,
    required String userId,
  }) async {
    final habits = await _dataSource.getHabits(userId);
    final habit = habits.where((item) => item.id == habitId).firstOrNull;
    if (habit == null) return;
    await _dataSource.updateHabit(habit.copyWith(isActive: isActive));
  }

  Future<void> deleteHabit({required String habitId, required String userId}) {
    return _dataSource.deleteHabit(habitId: habitId, userId: userId);
  }
}
