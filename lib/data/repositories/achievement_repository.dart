import '../../core/config/app_config.dart';
import '../../data/models/achievement.dart';
import '../services/data_source.dart';
import '../services/firestore_data_source.dart';
import '../services/local_data_source.dart';

class AchievementRepository {
  AchievementRepository(this._dataSource);

  factory AchievementRepository.create() {
    return AchievementRepository(
      AppConfig.useFirebase ? FirestoreDataSource() : LocalDataSource(),
    );
  }

  final HabitDataSource _dataSource;

  Stream<List<Achievement>> watchAchievements(String userId) {
    return _dataSource.watchAchievements(userId);
  }

  Future<List<Achievement>> getAchievements(String userId) async {
    final achievements = await _dataSource.watchAchievements(userId).first;
    return achievements;
  }

  Future<void> unlock(Achievement achievement) {
    return _dataSource.unlockAchievement(achievement);
  }
}
