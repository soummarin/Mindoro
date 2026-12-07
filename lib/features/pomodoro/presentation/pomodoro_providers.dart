import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/features/pomodoro/data/models/pomodoro_settings.dart';
import 'package:mindoro/features/pomodoro/data/session_history_repository.dart';

final pomodoroSettingsStreamProvider = StreamProvider.autoDispose
    .family<PomodoroSettings, String>((ref, userId) {
  final repo = ref.watch(pomodoroSettingsRepositoryProvider);
  return repo.watch(userId);
});

final sessionStatsStreamProvider =
    StreamProvider.autoDispose.family<SessionStats, String>((ref, userId) {
  final repo = ref.watch(sessionHistoryRepositoryProvider);
  return repo.watchStats(userId);
});
