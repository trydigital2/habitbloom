import '../../core/utils/json_utils.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.profileImage,
    this.onboardingComplete = false,
    this.notificationsEnabled = true,
    this.themeMode = 'system',
    this.fcmToken,
  });

  final String id;
  final String name;
  final String email;
  final String? profileImage;
  final DateTime createdAt;
  final bool onboardingComplete;
  final bool notificationsEnabled;
  final String themeMode;
  final String? fcmToken;

  AppUser copyWith({
    String? id,
    String? name,
    String? email,
    String? profileImage,
    bool? profileImageCleared,
    DateTime? createdAt,
    bool? onboardingComplete,
    bool? notificationsEnabled,
    String? themeMode,
    String? fcmToken,
    bool? fcmTokenCleared,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImage: profileImageCleared == true
          ? null
          : profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      themeMode: themeMode ?? this.themeMode,
      fcmToken: fcmTokenCleared == true ? null : fcmToken ?? this.fcmToken,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'email': email,
    'profileImage': profileImage,
    'createdAt': createdAt.toIso8601String(),
    'onboardingComplete': onboardingComplete,
    'notificationsEnabled': notificationsEnabled,
    'themeMode': themeMode,
    'fcmToken': fcmToken,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: JsonX.asString(json['id'] ?? json['userId']),
      name: JsonX.asString(json['name']),
      email: JsonX.asString(json['email']),
      profileImage: JsonX.asStringOrNull(json['profileImage']),
      createdAt: JsonX.asDateTime(json['createdAt']),
      onboardingComplete: JsonX.asBool(json['onboardingComplete']),
      notificationsEnabled: JsonX.asBool(json['notificationsEnabled'], true),
      themeMode: JsonX.asString(json['themeMode'], 'system'),
      fcmToken: JsonX.asStringOrNull(json['fcmToken']),
    );
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'HB';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : parts.first.length)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
