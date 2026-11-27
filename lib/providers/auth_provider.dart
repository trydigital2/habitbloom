import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/app_user.dart';
import 'core_providers.dart';
import 'mutation_state.dart';

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).watchAuthState();
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

final userProfileProvider = StreamProvider<AppUser?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream<AppUser?>.value(null);
  return ref.watch(userRepositoryProvider).watchUser(user.id);
});

final authControllerProvider =
    StateNotifierProvider<AuthController, MutationState>((ref) {
  return AuthController(ref);
});

class AuthController extends StateNotifier<MutationState> {
  AuthController(this._ref) : super(MutationState.initial);

  final Ref _ref;

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    return _run(() async {
      await _ref.read(authRepositoryProvider).signIn(
            email: email,
            password: password,
          );
      _invalidateUserData();
      return 'Welcome back';
    });
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return _run(() async {
      await _ref.read(authRepositoryProvider).signUp(
            name: name,
            email: email,
            password: password,
          );
      _invalidateUserData();
      return 'Your account is ready';
    });
  }

  Future<bool> signInWithGoogle() async {
    return _run(() async {
      await _ref.read(authRepositoryProvider).signInWithGoogle();
      _invalidateUserData();
      return 'Signed in with Google';
    });
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    return _run(() async {
      await _ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      return 'Password reset email sent';
    });
  }

  Future<String?> requestPasswordReset(String email) async {
    state = const MutationState(loading: true);
    try {
      final code = await _ref.read(authRepositoryProvider).sendPasswordResetEmail(email);
      state = const MutationState(message: 'Reset instructions sent');
      return code;
    } catch (error) {
      state = MutationState(error: _message(error));
      return null;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    return _run(() async {
      await _ref.read(authRepositoryProvider).resetPassword(
            email: email,
            code: code,
            newPassword: newPassword,
          );
      return 'Password updated. You can sign in now.';
    });
  }

  Future<bool> updateUser(AppUser user) async {
    return _run(() async {
      await _ref.read(authRepositoryProvider).updateUser(user);
      _ref.invalidate(userProfileProvider);
      return 'Profile updated';
    });
  }

  Future<bool> completeOnboarding() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return false;
    return updateUser(user.copyWith(onboardingComplete: true)).then((success) {
      if (success) _ref.invalidate(authStateProvider);
      return success;
    });
  }

  Future<bool> deleteAccount() async {
    return _run(() async {
      await _ref.read(authRepositoryProvider).deleteAccount();
      _invalidateUserData();
      return 'Account deleted';
    });
  }

  Future<void> signOut() async {
    state = const MutationState(loading: true);
    try {
      await _ref.read(authRepositoryProvider).signOut();
      _invalidateUserData();
      state = MutationState.initial;
    } catch (error) {
      state = MutationState(error: _message(error));
    }
  }

  Future<bool> _run(Future<String> Function() action) async {
    state = const MutationState(loading: true);
    try {
      final message = await action();
      state = MutationState(message: message);
      return true;
    } catch (error) {
      state = MutationState(error: _message(error));
      return false;
    }
  }

  void _invalidateUserData() {
    _ref.invalidate(authStateProvider);
    _ref.invalidate(userProfileProvider);
  }

  String _message(Object error) {
    final text = error.toString();
    if (text.length > 140) return 'Something went wrong. Please try again.';
    return text;
  }
}
