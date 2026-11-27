class AppConfig {
  static const bool useFirebase = false;
  static const String appName = 'HabitBloom';
  static const String appVersion = '1.0.0';
  static const String usersCollection = 'users';
  static const String habitsCollection = 'habits';
  static const String logsCollection = 'habit_logs';
  static const String achievementsCollection = 'achievements';
  static const String profileImagesPath = 'profile_images';
  static const int maxTitleLength = 60;
  static const int maxDescriptionLength = 300;
  static const int maxGoalLength = 120;
  static const int maxHabits = 30;
  static const int onboardingPages = 3;
  static const String privacyPolicyUrl = '';
  static const String supportEmail = 'support@habitbloom.app';
}
