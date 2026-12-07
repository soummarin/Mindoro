import 'package:mindoro/features/profile/data/models/app_theme_mode.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.theme,
    this.gender,
    required this.onboardingCompleted,
  });

  final String id;
  final String? email;
  final AppThemeMode theme;
  final String? gender;
  final bool onboardingCompleted;

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      email: map['email'] as String?,
      theme: AppThemeMode.fromDb(map['theme'] as String?),
      gender: map['gender'] as String?,
      onboardingCompleted: map['onboarding_completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'theme': theme.toDb(),
      'gender': gender,
      'onboarding_completed': onboardingCompleted,
    };
  }

  UserProfile copyWith({
    String? id,
    String? email,
    AppThemeMode? theme,
    String? gender,
    bool? onboardingCompleted,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      theme: theme ?? this.theme,
      gender: gender ?? this.gender,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }
}
