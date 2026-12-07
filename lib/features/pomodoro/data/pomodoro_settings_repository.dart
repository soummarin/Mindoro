import 'dart:async';

import 'package:mindoro/features/pomodoro/data/models/pomodoro_settings.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class PomodoroSettingsRepository {
  Future<PomodoroSettings> fetch(String userId);

  Stream<PomodoroSettings> watch(String userId);

  Future<void> upsert(PomodoroSettings settings);
}

class SupabasePomodoroSettingsRepository implements PomodoroSettingsRepository {
  SupabasePomodoroSettingsRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<PomodoroSettings> fetch(String userId) async {
    final row = await _client
        .from('pomodoro_settings')
        .select()
        .eq('user_id', userId)
        .maybeSingle();
    if (row == null) {
      await _client.from('pomodoro_settings').upsert({
        'user_id': userId,
        'focus_time': 25,
        'break_time': 5,
        'sessions': 4,
        'alarm_sound': 'bell',
      });
      final again = await _client
          .from('pomodoro_settings')
          .select()
          .eq('user_id', userId)
          .single();
      return PomodoroSettings.fromMap(Map<String, dynamic>.from(again));
    }
    return PomodoroSettings.fromMap(Map<String, dynamic>.from(row));
  }

  @override
  Stream<PomodoroSettings> watch(String userId) {
    final controller = StreamController<PomodoroSettings>.broadcast();

    Future<void> emit() async {
      final s = await fetch(userId);
      if (!controller.isClosed) controller.add(s);
    }

    emit();

    final channel = _client.channel('public:pomodoro_settings:$userId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'pomodoro_settings',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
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
  Future<void> upsert(PomodoroSettings settings) async {
    await _client.from('pomodoro_settings').upsert({
      ...settings.toUpsertMap(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
