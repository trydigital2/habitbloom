import 'package:uuid/uuid.dart';

import '../config/app_config.dart';

class IdGenerator {
  static const Uuid _uuid = Uuid();

  static String newId() => _uuid.v4();

  static String logId({
    required String userId,
    required String habitId,
    required String dateKey,
  }) {
    return '${userId}_${habitId}_$dateKey';
  }

  static String achievementId(String userId, String type) => '${userId}_$type';

  static String profileImagePath(String userId) {
    return '${AppConfig.profileImagesPath}/$userId.jpg';
  }
}
