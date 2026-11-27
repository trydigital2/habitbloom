import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/app_user.dart';
import 'firebase_service.dart';
import 'local_storage_service.dart';

abstract class AuthService {
  Stream<AppUser?> get authStateChanges;
  Future<AppUser?> currentUser();
  Future<AppUser> signIn({required String email, required String password});
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<AppUser> signInWithGoogle();
  Future<String?> sendPasswordResetEmail(String email);
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
  Future<void> signOut();
  Future<void> updateProfile({required String name, String? photoUrl});
  Future<void> deleteAccount();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService() : _auth = FirebaseAuth.instance;

  final FirebaseAuth _auth;
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static bool _googleInitialized = false;

  static Future<GoogleSignInAccount> _authenticateGoogle() async {
    if (!_googleInitialized) {
      await _googleSignIn.initialize();
      _googleInitialized = true;
    }
    return _googleSignIn.authenticate();
  }

  @override
  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().map(
      (user) => user == null ? null : _mapUser(user),
    );
  }

  @override
  Future<AppUser?> currentUser() async {
    final user = _auth.currentUser;
    return user == null ? null : _mapUser(user);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _mapUser(credential.user!);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_mapAuthCode(error.code), code: error.code);
    }
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      await credential.user?.reload();
      return _mapUser(_auth.currentUser!);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_mapAuthCode(error.code), code: error.code);
    }
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    try {
      final account = await _authenticateGoogle();
      final idToken = account.authentication.idToken;
      if (idToken == null) throw const AuthException('Google sign-in failed');
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _auth.signInWithCredential(credential);
      return _mapUser(result.user!);
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_mapAuthCode(error.code), code: error.code);
    } catch (error) {
      throw FirebaseService.mapError(error, 'Google sign-in failed');
    }
  }

  @override
  Future<String?> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (error) {
      throw AuthException(_mapAuthCode(error.code), code: error.code);
    }
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _auth.confirmPasswordReset(
        code: code.trim(),
        newPassword: newPassword,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_mapAuthCode(error.code), code: error.code);
    }
  }

  @override
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  @override
  Future<void> updateProfile({required String name, String? photoUrl}) async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('You need to be signed in');
    try {
      await user.updateDisplayName(name.trim());
      if (photoUrl != null) await user.updatePhotoURL(photoUrl);
      await user.reload();
    } on FirebaseAuthException catch (error) {
      throw AuthException(_mapAuthCode(error.code), code: error.code);
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('You need to be signed in');
    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      if (error.code == 'requires-recent-login') {
        throw const AuthException(
          'Please sign in again before deleting your account',
          code: 'requires-recent-login',
        );
      }
      throw AuthException(_mapAuthCode(error.code), code: error.code);
    }
  }

  AppUser _mapUser(User user) {
    return AppUser(
      id: user.uid,
      name: user.displayName ?? user.email?.split('@').first ?? 'Habit bloomer',
      email: user.email ?? '',
      profileImage: user.photoURL,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
    );
  }

  String _mapAuthCode(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Enter a valid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email or password is incorrect';
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'weak-password':
        return 'Choose a password with at least 6 characters';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'network-request-failed':
        return 'Check your connection and try again';
      default:
        return 'Authentication failed. Please try again';
    }
  }
}

class LocalAuthService implements AuthService {
  LocalAuthService() : _store = LocalStorageService.instance {
    _controller = StreamController<AppUser?>.broadcast(
      onListen: () => unawaited(_emitCurrent()),
    );
  }

  static const String _usersKey = 'auth.users';
  static const String _currentUserIdKey = 'auth.current_user_id';

  final LocalStorageService _store;
  late final StreamController<AppUser?> _controller;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  @override
  Future<AppUser?> currentUser() async {
    final id = await _store.readString(_currentUserIdKey);
    if (id == null || id.isEmpty) return null;
    final users = await _readUsers();
    final record = users[id];
    if (record == null) return null;
    return AppUser.fromJson(record);
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final users = await _readUsers();
    Map<String, dynamic>? record;
    for (final entry in users.entries) {
      final value = entry.value;
      if ((value['email'] as String? ?? '').toLowerCase() ==
          email.trim().toLowerCase()) {
        record = value;
        break;
      }
    }
    if (record == null) {
      throw const AuthException('Email or password is incorrect');
    }
    final salt = (record['salt'] as String?) ?? '';
    final hash = _hash(salt, password);
    if (record['passwordHash'] != hash) {
      throw const AuthException('Email or password is incorrect');
    }
    await _setCurrentUser(record['id'] as String);
    return AppUser.fromJson(record);
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final users = await _readUsers();
    final normalizedEmail = email.trim().toLowerCase();
    for (final record in users.values) {
      if ((record['email'] as String? ?? '').toLowerCase() == normalizedEmail) {
        throw const AuthException('This email is already registered');
      }
    }
    final id = IdGenerator.newId();
    final salt = IdGenerator.newId();
    final user = AppUser(
      id: id,
      name: name.trim(),
      email: normalizedEmail,
      createdAt: DateTime.now(),
    );
    final record = user.toJson();
    record['passwordHash'] = _hash(salt, password);
    record['salt'] = salt;
    users[id] = record;
    await _store.writeMap(_usersKey, users);
    await _setCurrentUser(id);
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final account = await FirebaseAuthService._authenticateGoogle();
    final email = account.email.toLowerCase();
    final users = await _readUsers();
    for (final record in users.values) {
      if ((record['email'] as String? ?? '').toLowerCase() == email) {
        await _setCurrentUser(record['id'] as String);
        return AppUser.fromJson(record);
      }
    }
    final id = IdGenerator.newId();
    final salt = IdGenerator.newId();
    final user = AppUser(
      id: id,
      name: account.displayName ?? email.split('@').first,
      email: email,
      profileImage: account.photoUrl,
      createdAt: DateTime.now(),
    );
    final record = user.toJson();
    record['passwordHash'] = _hash(salt, IdGenerator.newId());
    record['salt'] = salt;
    users[id] = record;
    await _store.writeMap(_usersKey, users);
    await _setCurrentUser(id);
    return user;
  }

  @override
  Future<String?> sendPasswordResetEmail(String email) async {
    final users = await _readUsers();
    MapEntry<String, Map<String, dynamic>>? match;
    for (final entry in users.entries) {
      if ((entry.value['email'] as String? ?? '').toLowerCase() ==
          email.trim().toLowerCase()) {
        match = entry;
        break;
      }
    }
    if (match == null) {
      throw const AuthException('No account found for this email');
    }
    final code =
        (100000 + DateTime.now().microsecondsSinceEpoch.remainder(900000))
            .toString();
    match.value['resetCode'] = code;
    match.value['resetCodeExpiresAt'] = DateTime.now()
        .add(const Duration(minutes: 15))
        .millisecondsSinceEpoch;
    await _store.writeMap(_usersKey, users);
    return code;
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final users = await _readUsers();
    MapEntry<String, Map<String, dynamic>>? match;
    for (final entry in users.entries) {
      if ((entry.value['email'] as String? ?? '').toLowerCase() ==
          email.trim().toLowerCase()) {
        match = entry;
        break;
      }
    }
    if (match == null) {
      throw const AuthException('No account found for this email');
    }
    final savedCode = match.value['resetCode'] as String?;
    final expiresAt = match.value['resetCodeExpiresAt'] as int? ?? 0;
    if (savedCode != code.trim() ||
        expiresAt < DateTime.now().millisecondsSinceEpoch) {
      throw const AuthException('The reset code is invalid or has expired');
    }
    final salt = IdGenerator.newId();
    match.value['salt'] = salt;
    match.value['passwordHash'] = _hash(salt, newPassword);
    match.value.remove('resetCode');
    match.value.remove('resetCodeExpiresAt');
    await _store.writeMap(_usersKey, users);
  }

  @override
  Future<void> signOut() async {
    await _store.remove(_currentUserIdKey);
    await _emitCurrent();
  }

  @override
  Future<void> updateProfile({required String name, String? photoUrl}) async {
    final current = await currentUser();
    if (current == null) throw const AuthException('You need to be signed in');
    final users = await _readUsers();
    final updated = current.copyWith(
      name: name,
      profileImage: photoUrl,
      profileImageCleared: photoUrl == null,
    );
    users[current.id] = updated.toJson()
      ..['passwordHash'] = users[current.id]?['passwordHash']
      ..['salt'] = users[current.id]?['salt'];
    await _store.writeMap(_usersKey, users);
    await _emitCurrent();
  }

  @override
  Future<void> deleteAccount() async {
    final current = await currentUser();
    if (current == null) throw const AuthException('You need to be signed in');
    final users = await _readUsers();
    users.remove(current.id);
    await _store.writeMap(_usersKey, users);
    await _store.remove(_currentUserIdKey);
    await _emitCurrent();
  }

  Future<void> _setCurrentUser(String id) async {
    await _store.writeString(_currentUserIdKey, id);
    await _emitCurrent();
  }

  Future<void> _emitCurrent() async {
    if (!_controller.hasListener) return;
    _controller.add(await currentUser());
  }

  Future<Map<String, Map<String, dynamic>>> _readUsers() async {
    final raw = await _store.readMap(_usersKey);
    return raw.map(
      (key, value) => MapEntry(key, Map<String, dynamic>.from(value as Map)),
    );
  }

  String _hash(String salt, String password) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }
}
