import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/features/auth/data/auth_repository.dart';
import 'package:mindoro/features/demo/demo_repositories.dart';
import 'package:mindoro/features/pomodoro/data/pomodoro_settings_repository.dart';
import 'package:mindoro/features/pomodoro/data/session_history_repository.dart';
import 'package:mindoro/features/profile/data/profile_repository.dart';
import 'package:mindoro/features/tasks/data/task_repository.dart';

final _demoProfileRepoProvider = Provider<DemoProfileRepository>((ref) {
  ref.watch(demoSessionNonceProvider);
  return DemoProfileRepository();
});

final _demoTaskRepoProvider = Provider<DemoTaskRepository>((ref) {
  ref.watch(demoSessionNonceProvider);
  return DemoTaskRepository();
});

final _demoPomodoroSettingsRepoProvider =
    Provider<DemoPomodoroSettingsRepository>((ref) {
  ref.watch(demoSessionNonceProvider);
  return DemoPomodoroSettingsRepository();
});

final _demoSessionHistoryRepoProvider =
    Provider<DemoSessionHistoryRepository>((ref) {
  ref.watch(demoSessionNonceProvider);
  return DemoSessionHistoryRepository();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  final client = ref.watch(supabaseProvider);
  if (isDemo || client == null) {
    return DemoAuthRepository(ref);
  }
  return SupabaseAuthRepository(client);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  final client = ref.watch(supabaseProvider);
  if (isDemo || client == null) {
    return ref.watch(_demoProfileRepoProvider);
  }
  return SupabaseProfileRepository(client);
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  final client = ref.watch(supabaseProvider);
  if (isDemo || client == null) {
    return ref.watch(_demoTaskRepoProvider);
  }
  return SupabaseTaskRepository(client);
});

final pomodoroSettingsRepositoryProvider =
    Provider<PomodoroSettingsRepository>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  final client = ref.watch(supabaseProvider);
  if (isDemo || client == null) {
    return ref.watch(_demoPomodoroSettingsRepoProvider);
  }
  return SupabasePomodoroSettingsRepository(client);
});

final sessionHistoryRepositoryProvider = Provider<SessionHistoryRepository>(
  (ref) {
    final isDemo = ref.watch(demoModeProvider);
    final client = ref.watch(supabaseProvider);
    if (isDemo || client == null) {
      return ref.watch(_demoSessionHistoryRepoProvider);
    }
    return SupabaseSessionHistoryRepository(client);
  },
);
