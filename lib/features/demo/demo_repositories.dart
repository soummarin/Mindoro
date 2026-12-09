import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/features/auth/data/auth_repository.dart';
import 'package:mindoro/features/pomodoro/data/models/pomodoro_settings.dart';
import 'package:mindoro/features/pomodoro/data/models/session_day.dart';
import 'package:mindoro/features/pomodoro/data/pomodoro_settings_repository.dart';
import 'package:mindoro/features/pomodoro/data/session_history_repository.dart';
import 'package:mindoro/features/pomodoro/presentation/linked_task_provider.dart';
import 'package:mindoro/features/profile/data/models/app_theme_mode.dart';
import 'package:mindoro/features/profile/data/models/user_profile.dart';
import 'package:mindoro/features/profile/data/profile_repository.dart';
import 'package:mindoro/features/tasks/data/models/task_item.dart';
import 'package:mindoro/features/tasks/data/task_repository.dart';
import 'package:uuid/uuid.dart';

/// Incremented on sign-out so each fresh demo tour starts with clean sample data.
final demoSessionNonceProvider = StateProvider<int>((ref) => 0);

class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._ref);

  final Ref _ref;

  void enterDemoMode() {
    _ref.read(demoModeProvider.notifier).state = true;
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    throw StateError(
      'No Supabase backend configured. Tap "Try Interactive Demo" below to explore Mindoro.',
    );
  }

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    throw StateError(
      'No Supabase backend configured. Use "Try Interactive Demo" on the sign-in screen.',
    );
  }

  @override
  Future<void> signOut() async {
    final linked = _ref.read(linkedTaskProvider.notifier);
    final nonce = _ref.read(demoSessionNonceProvider.notifier);
    final demo = _ref.read(demoModeProvider.notifier);
    linked.state = null;
    nonce.state++;
    demo.state = false;
  }
}

class DemoProfileRepository implements ProfileRepository {
  DemoProfileRepository()
      : _profile = const UserProfile(
          id: 'demo-user',
          email: 'demo@mindoro.app',
          theme: AppThemeMode.dark,
          gender: 'prefer_not',
          onboardingCompleted: true,
        );

  UserProfile _profile;
  final Set<VoidCallback> _listeners = {};

  void _notify() {
    for (final listener in List<VoidCallback>.from(_listeners)) {
      listener();
    }
  }

  @override
  Future<UserProfile?> fetchProfile(String userId) async => _profile;

  @override
  Stream<UserProfile?> watchProfile(String userId) {
    return Stream<UserProfile?>.multi((controller) {
      void emit() {
        if (!controller.isClosed) {
          controller.add(_profile);
        }
      }

      emit();
      _listeners.add(emit);
      controller.onCancel = () => _listeners.remove(emit);
    });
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
    _profile = UserProfile(
      id: _profile.id,
      email: email ?? _profile.email,
      theme: theme != null ? AppThemeMode.fromDb(theme) : _profile.theme,
      gender: includeGender ? gender : _profile.gender,
      onboardingCompleted: onboardingCompleted ?? _profile.onboardingCompleted,
    );
    _notify();
  }
}

class DemoTaskRepository implements TaskRepository {
  DemoTaskRepository() {
    final now = DateTime.now();
    _tasks = [
      TaskItem(
        id: 'demo-task-1',
        userId: 'demo-user',
        title: 'System Design & Architecture Review',
        completed: false,
        expectedRounds: 3,
        completedRounds: 2,
        colorHex: '#673AB7',
        createdAt: now.subtract(const Duration(minutes: 45)),
      ),
      TaskItem(
        id: 'demo-task-2',
        userId: 'demo-user',
        title: 'Algorithms & Data Structures Practice',
        completed: false,
        expectedRounds: 4,
        completedRounds: 1,
        colorHex: '#2196F3',
        createdAt: now.subtract(const Duration(minutes: 30)),
      ),
      TaskItem(
        id: 'demo-task-3',
        userId: 'demo-user',
        title: 'Polish Flutter Glassmorphism UI',
        completed: true,
        expectedRounds: 2,
        completedRounds: 2,
        colorHex: '#4CAF50',
        createdAt: now.subtract(const Duration(minutes: 20)),
      ),
      TaskItem(
        id: 'demo-task-4',
        userId: 'demo-user',
        title: 'Write Unit & Widget Tests',
        completed: false,
        expectedRounds: 2,
        completedRounds: 0,
        colorHex: '#FF9800',
        createdAt: now.subtract(const Duration(minutes: 10)),
      ),
    ];
  }

  static const _uuid = Uuid();
  late List<TaskItem> _tasks;
  final Set<VoidCallback> _listeners = {};

  void _notify() {
    for (final listener in List<VoidCallback>.from(_listeners)) {
      listener();
    }
  }

  @override
  Future<List<TaskItem>> fetchTasks(String userId) async {
    return List<TaskItem>.unmodifiable(_tasks);
  }

  @override
  Stream<List<TaskItem>> watchTasks(String userId) {
    return Stream<List<TaskItem>>.multi((controller) {
      void emit() {
        if (!controller.isClosed) {
          controller.add(List<TaskItem>.unmodifiable(_tasks));
        }
      }

      emit();
      _listeners.add(emit);
      controller.onCancel = () => _listeners.remove(emit);
    });
  }

  @override
  Future<TaskItem> createTask({
    required String userId,
    required String title,
    int expectedRounds = 1,
    String? colorHex,
  }) async {
    final task = TaskItem(
      id: _uuid.v4(),
      userId: userId,
      title: title,
      completed: false,
      expectedRounds: expectedRounds,
      completedRounds: 0,
      colorHex: colorHex,
      createdAt: DateTime.now(),
    );
    _tasks = [task, ..._tasks];
    _notify();
    return task;
  }

  @override
  Future<void> updateTask(TaskItem task) async {
    _tasks = [
      for (final item in _tasks) item.id == task.id ? task : item,
    ];
    _notify();
  }

  @override
  Future<void> deleteTask(String taskId) async {
    _tasks = _tasks.where((t) => t.id != taskId).toList();
    _notify();
  }
}

class DemoPomodoroSettingsRepository implements PomodoroSettingsRepository {
  DemoPomodoroSettingsRepository()
      : _settings = const PomodoroSettings(
          userId: 'demo-user',
          focusMinutes: 25,
          breakMinutes: 5,
          sessionsPerLongBreak: 4,
          alarmSound: 'bell',
        );

  PomodoroSettings _settings;
  final Set<VoidCallback> _listeners = {};

  void _notify() {
    for (final listener in List<VoidCallback>.from(_listeners)) {
      listener();
    }
  }

  @override
  Future<PomodoroSettings> fetch(String userId) async => _settings;

  @override
  Stream<PomodoroSettings> watch(String userId) {
    return Stream<PomodoroSettings>.multi((controller) {
      void emit() {
        if (!controller.isClosed) {
          controller.add(_settings);
        }
      }

      emit();
      _listeners.add(emit);
      controller.onCancel = () => _listeners.remove(emit);
    });
  }

  @override
  Future<void> upsert(PomodoroSettings settings) async {
    _settings = settings;
    _notify();
  }
}

class DemoSessionHistoryRepository implements SessionHistoryRepository {
  DemoSessionHistoryRepository() {
    final now = DateTime.now().toUtc();
    String fmt(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    _days = [
      SessionDay(date: fmt(now), completedSessions: 3),
      SessionDay(
        date: fmt(now.subtract(const Duration(days: 1))),
        completedSessions: 4,
      ),
      SessionDay(
        date: fmt(now.subtract(const Duration(days: 2))),
        completedSessions: 2,
      ),
      SessionDay(
        date: fmt(now.subtract(const Duration(days: 4))),
        completedSessions: 3,
      ),
      SessionDay(
        date: fmt(now.subtract(const Duration(days: 5))),
        completedSessions: 2,
      ),
    ];
  }

  late List<SessionDay> _days;
  final Set<VoidCallback> _listeners = {};

  String _todayUtc() {
    final now = DateTime.now().toUtc();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  void _notify() {
    for (final listener in List<VoidCallback>.from(_listeners)) {
      listener();
    }
  }

  SessionStats _buildStats() {
    final today = _todayUtc();
    final todaySessions = _days
        .where((e) => e.date == today)
        .fold<int>(0, (a, b) => a + b.completedSessions);
    final weekTotal = _days
        .where((e) {
          final d = DateTime.parse('${e.date}T00:00:00Z');
          final diff = DateTime.now().toUtc().difference(d).inDays;
          return diff >= 0 && diff < 7;
        })
        .fold<int>(0, (a, b) => a + b.completedSessions);
    return SessionStats(
      todaySessions: todaySessions,
      lastSevenDaysTotal: weekTotal,
      recent: List<SessionDay>.unmodifiable(_days),
    );
  }

  @override
  Future<int> todayCount(String userId) async {
    final today = _todayUtc();
    final row = _days.where((e) => e.date == today).firstOrNull;
    return row?.completedSessions ?? 0;
  }

  @override
  Future<void> incrementToday(String userId) async {
    final today = _todayUtc();
    final idx = _days.indexWhere((e) => e.date == today);
    if (idx == -1) {
      _days = [SessionDay(date: today, completedSessions: 1), ..._days];
    } else {
      final updated = SessionDay(
        date: today,
        completedSessions: _days[idx].completedSessions + 1,
      );
      _days = [
        for (int i = 0; i < _days.length; i++) i == idx ? updated : _days[i],
      ];
    }
    _notify();
  }

  @override
  Future<SessionStats> loadStats(String userId) async => _buildStats();

  @override
  Stream<SessionStats> watchStats(String userId) {
    return Stream<SessionStats>.multi((controller) {
      void emit() {
        if (!controller.isClosed) {
          controller.add(_buildStats());
        }
      }

      emit();
      _listeners.add(emit);
      controller.onCancel = () => _listeners.remove(emit);
    });
  }
}
