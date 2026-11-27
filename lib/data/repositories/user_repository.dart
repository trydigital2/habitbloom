import '../../core/config/app_config.dart';
import '../../data/models/app_user.dart';
import '../services/data_source.dart';
import '../services/firestore_data_source.dart';
import '../services/local_data_source.dart';

class UserRepository {
  UserRepository(this._dataSource);

  factory UserRepository.create() {
    return UserRepository(
      AppConfig.useFirebase ? FirestoreDataSource() : LocalDataSource(),
    );
  }

  final HabitDataSource _dataSource;

  Stream<AppUser?> watchUser(String userId) => _dataSource.watchUser(userId);

  Future<AppUser?> getUser(String userId) => _dataSource.getUser(userId);

  Future<void> saveUser(AppUser user) => _dataSource.upsertUser(user);

  Future<void> updateFcmToken(String userId, String? token) {
    return _dataSource.updateFcmToken(userId, token);
  }
}
