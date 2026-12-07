import 'dart:async';

import 'package:mindoro/features/profile/data/models/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class ProfileRepository {
  Future<UserProfile?> fetchProfile(String userId);

  Stream<UserProfile?> watchProfile(String userId);

  Future<void> updateProfile({
    required String userId,
    String? email,
    String? theme,
    bool includeGender = false,
    String? gender,
    bool? onboardingCompleted,
  });
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<UserProfile?> fetchProfile(String userId) async {
    final row = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (row == null) {
      await _ensureRow(userId);
      final again = await _client
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      if (again == null) return null;
      return UserProfile.fromMap(again);
    }
    return UserProfile.fromMap(row);
  }

  Future<void> _ensureRow(String userId) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.from('users').upsert(
      {
        'id': userId,
        'email': user.email,
        'theme': 'dark',
        'onboarding_completed': false,
      },
      onConflict: 'id',
    );
  }

  @override
  Stream<UserProfile?> watchProfile(String userId) {
    final controller = StreamController<UserProfile?>.broadcast();

    Future<void> emit() async {
      final profile = await fetchProfile(userId);
      if (!controller.isClosed) controller.add(profile);
    }

    emit();

    final channel = _client.channel('public:users:$userId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'users',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'id',
          value: userId,
        ),
        callback: (_) => emit(),
      )
      ..subscribe();

    controller.onCancel = () {
      _client.removeChannel(channel);
    };

    return controller.stream;
  }

  @override
  Future<void> updateProfile({
    required String userId,
    String? email,
    String? theme,
    bool includeGender = false,
    String? gender,
    bool? onboardingCompleted,
  }) async {
    final payload = <String, dynamic>{
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    if (email != null) payload['email'] = email;
    if (theme != null) payload['theme'] = theme;
    if (includeGender) payload['gender'] = gender;
    if (onboardingCompleted != null) {
      payload['onboarding_completed'] = onboardingCompleted;
    }
    await _client.from('users').update(payload).eq('id', userId);
  }
}
