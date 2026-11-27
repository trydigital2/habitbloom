import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';
import '../../data/models/app_user.dart';
import '../services/auth_service.dart';
import '../services/data_source.dart';
import '../services/firebase_service.dart';
import '../services/firestore_data_source.dart';
import '../services/local_data_source.dart';

class AuthRepository {
  AuthRepository({required this.authService, required this.dataSource});

  factory AuthRepository.create() {
    if (AppConfig.useFirebase) {
      return AuthRepository(
        authService: FirebaseAuthService(),
        dataSource: FirestoreDataSource(),
      );
    }
    return AuthRepository(
      authService: LocalAuthService(),
      dataSource: LocalDataSource(),
    );
  }

  final AuthService authService;
  final HabitDataSource dataSource;

  Stream<AppUser?> watchAuthState() {
    return authService.authStateChanges.asyncMap(
      (user) async => user == null ? null : _syncUser(user),
    );
  }

  Future<AppUser?> currentUser() async {
    final user = await authService.currentUser();
    if (user == null) return null;
    return _syncUser(user);
  }

  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = await authService.signIn(email: email, password: password);
    return _syncUser(user);
  }

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final user = await authService.signUp(
      name: name,
      email: email,
      password: password,
    );
    return _syncUser(user);
  }

  Future<AppUser> signInWithGoogle() async {
    final user = await authService.signInWithGoogle();
    return _syncUser(user);
  }

  Future<String?> sendPasswordResetEmail(String email) {
    return authService.sendPasswordResetEmail(email.trim());
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return authService.resetPassword(
      email: email.trim(),
      code: code.trim(),
      newPassword: newPassword,
    );
  }

  Future<void> signOut() => authService.signOut();

  Future<AppUser> updateProfile({
    required String name,
    String? profileImage,
    bool clearProfileImage = false,
  }) async {
    final current = await currentUser();
    if (current == null) throw const AppException('You need to be signed in');
    final image = clearProfileImage
        ? null
        : profileImage ?? current.profileImage;
    await authService.updateProfile(name: name, photoUrl: image);
    final updated = current.copyWith(
      name: name,
      profileImage: image,
      profileImageCleared: clearProfileImage,
    );
    await dataSource.upsertUser(updated);
    return updated;
  }

  Future<AppUser> updateUser(AppUser user) async {
    await dataSource.upsertUser(user);
    return user;
  }

  Future<void> deleteAccount() async {
    final user = await currentUser();
    if (user == null) return;
    try {
      await dataSource.deleteAllUserData(user.id);
      await authService.deleteAccount();
    } catch (error) {
      throw FirebaseService.mapError(error, 'Could not delete your account');
    }
  }

  Future<AppUser> _syncUser(AppUser authUser) async {
    final existing = await dataSource.getUser(authUser.id);
    final merged = AppUser(
      id: authUser.id,
      name: authUser.name,
      email: authUser.email,
      profileImage: authUser.profileImage ?? existing?.profileImage,
      createdAt: existing?.createdAt ?? authUser.createdAt,
      onboardingComplete: existing?.onboardingComplete ?? false,
      notificationsEnabled: existing?.notificationsEnabled ?? true,
      themeMode: existing?.themeMode ?? 'system',
      fcmToken: existing?.fcmToken,
    );
    await dataSource.upsertUser(merged);
    return merged;
  }
}
