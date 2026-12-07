import 'dart:async';

import 'package:mindoro/features/pomodoro/data/models/session_day.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class SessionHistoryRepository {
  Future<int> todayCount(String userId);

  Future<void> incrementToday(String userId);

  Future<SessionStats> loadStats(String userId);

  Stream<SessionStats> watchStats(String userId);
}

class SupabaseSessionHistoryRepository implements SessionHistoryRepository {
  SupabaseSessionHistoryRepository(this._client);

  final SupabaseClient _client;

  String _todayUtc() {
    final now = DateTime.now().toUtc();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<int> todayCount(String userId) async {
    final row = await _client
        .from('session_history')
        .select('completed_sessions')
        .eq('user_id', userId)
        .eq('date', _todayUtc())
        .maybeSingle();
    if (row == null) return 0;
    return row['completed_sessions'] as int? ?? 0;
  }

  @override
  Future<void> incrementToday(String userId) async {
    final date = _todayUtc();
    final existing = await _client
        .from('session_history')
        .select('id, completed_sessions')
        .eq('user_id', userId)
        .eq('date', date)
        .maybeSingle();
    if (existing == null) {
      await _client.from('session_history').insert({
        'user_id': userId,
        'completed_sessions': 1,
        'date': date,
      });
    } else {
      final next = (existing['completed_sessions'] as int? ?? 0) + 1;
      await _client.from('session_history').update({
        'completed_sessions': next,
      }).eq('id', existing['id'] as String);
    }
  }

  @override
  Future<SessionStats> loadStats(String userId) async {
    final rows = await _client
        .from('session_history')
        .select('date, completed_sessions')
        .eq('user_id', userId)
        .order('date', ascending: false)
        .limit(14);
    final list = (rows as List<dynamic>)
        .map((e) => SessionDay.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
    final today = _todayUtc();
    final todaySessions = list
        .where((e) => e.date == today)
        .fold<int>(0, (a, b) => a + b.completedSessions);
    final weekTotal = list
        .where((e) {
          final d = DateTime.parse('${e.date}T00:00:00Z');
          final diff = DateTime.now().toUtc().difference(d).inDays;
          return diff >= 0 && diff < 7;
        })
        .fold<int>(0, (a, b) => a + b.completedSessions);
    return SessionStats(
      todaySessions: todaySessions,
      lastSevenDaysTotal: weekTotal,
      recent: list,
    );
  }

  @override
  Stream<SessionStats> watchStats(String userId) {
    final controller = StreamController<SessionStats>.broadcast();

    Future<void> emit() async {
      final s = await loadStats(userId);
      if (!controller.isClosed) controller.add(s);
    }

    emit();

    final channel = _client.channel('public:session_history:$userId')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'session_history',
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
}

class SessionStats {
  const SessionStats({
    required this.todaySessions,
    required this.lastSevenDaysTotal,
    required this.recent,
  });

  final int todaySessions;
  final int lastSevenDaysTotal;
  final List<SessionDay> recent;
}
