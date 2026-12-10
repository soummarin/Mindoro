import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/core/constants/pomodoro_constants.dart';
import 'package:mindoro/core/notifications/notifications_service.dart';
import 'package:mindoro/features/pomodoro/data/models/pomodoro_settings.dart';
import 'package:mindoro/features/pomodoro/data/pomodoro_settings_repository.dart';
import 'package:mindoro/features/pomodoro/data/session_history_repository.dart';
import 'package:mindoro/features/pomodoro/presentation/pomodoro_providers.dart';
import 'package:mindoro/features/pomodoro/presentation/linked_task_provider.dart';

enum PomodoroPhase { idle, focus, shortBreak, longBreak }

class PomodoroState {
  const PomodoroState({
    required this.phase,
    required this.remainingSeconds,
    required this.isRunning,
    required this.completedInCycle,
  });

  final PomodoroPhase phase;
  final int remainingSeconds;
  final bool isRunning;
  final int completedInCycle;

  factory PomodoroState.initial() {
    return const PomodoroState(
      phase: PomodoroPhase.idle,
      remainingSeconds: 0,
      isRunning: false,
      completedInCycle: 0,
    );
  }

  PomodoroState copyWith({
    PomodoroPhase? phase,
    int? remainingSeconds,
    bool? isRunning,
    int? completedInCycle,
  }) {
    return PomodoroState(
      phase: phase ?? this.phase,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      completedInCycle: completedInCycle ?? this.completedInCycle,
    );
  }
}

final pomodoroControllerProvider =
    StateNotifierProvider.family<PomodoroNotifier, PomodoroState, String>(
  (ref, userId) => PomodoroNotifier(ref, userId),
);

class PomodoroNotifier extends StateNotifier<PomodoroState>
    with WidgetsBindingObserver {
  PomodoroNotifier(this.ref, this.userId) : super(PomodoroState.initial()) {
    WidgetsBinding.instance.addObserver(this);
    ref.listen<AsyncValue<PomodoroSettings>>(
      pomodoroSettingsStreamProvider(userId),
      (_, next) {
        next.whenData((settings) => _settings = settings);
      },
    );
  }

  final Ref ref;
  final String userId;

  PomodoroSettings _settings = PomodoroSettings(
    userId: '',
    focusMinutes: 25,
    breakMinutes: 5,
    sessionsPerLongBreak: 4,
    alarmSound: 'bell',
  );

  Timer? _timer;
  DateTime? _targetEndTime;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && this.state.isRunning) {
      _tick();
    }
  }

  PomodoroSettingsRepository get _settingsRepo =>
      ref.read(pomodoroSettingsRepositoryProvider);

  SessionHistoryRepository get _historyRepo =>
      ref.read(sessionHistoryRepositoryProvider);

  int _focusSeconds() => _settings.focusMinutes * 60;
  int _shortBreakSeconds() => _settings.breakMinutes * 60;
  int _longBreakSeconds() => kLongBreakMinutes * 60;

  void _setPhase(PomodoroPhase phase, int seconds, {bool running = false}) {
    state = state.copyWith(
      phase: phase,
      remainingSeconds: seconds,
      isRunning: running,
    );
  }

  Future<void> start() async {
    if (state.isRunning) return;
    try {
      _settings = await _settingsRepo.fetch(userId);
    } catch (_) {}

    if (state.phase == PomodoroPhase.idle) {
      _beginFocus();
      return;
    }

    if (state.remainingSeconds <= 0) {
      _beginFocus();
      return;
    }

    _resumeTicker();
    await _scheduleEndNotificationForCurrentPhase();
  }

  void pause() {
    _timer?.cancel();
    _timer = null;
    if (_targetEndTime != null) {
      final diff = _targetEndTime!.difference(DateTime.now()).inSeconds;
      state = state.copyWith(remainingSeconds: diff.clamp(0, 99999));
      _targetEndTime = null;
    }
    NotificationsService.cancelScheduled();
    state = state.copyWith(isRunning: false);
  }

  Future<void> reset() async {
    _timer?.cancel();
    _timer = null;
    _targetEndTime = null;
    await NotificationsService.cancelScheduled();
    state = PomodoroState.initial();
  }

  void _beginFocus() {
    _timer?.cancel();
    final seconds = _focusSeconds();
    _targetEndTime = DateTime.now().add(Duration(seconds: seconds));
    _setPhase(PomodoroPhase.focus, seconds, running: true);
    _resumeTicker();
    unawaited(
      _scheduleEndNotification(
        title: 'Focus complete',
        body: 'Time for a break. Nice work!',
      ),
    );
  }

  void _beginShortBreak() {
    _timer?.cancel();
    final seconds = _shortBreakSeconds();
    _targetEndTime = DateTime.now().add(Duration(seconds: seconds));
    _setPhase(PomodoroPhase.shortBreak, seconds, running: true);
    _resumeTicker();
    unawaited(
      _scheduleEndNotification(
        title: 'Break over',
        body: 'Ready for another focus round?',
      ),
    );
  }

  void _beginLongBreak() {
    _timer?.cancel();
    final seconds = _longBreakSeconds();
    _targetEndTime = DateTime.now().add(Duration(seconds: seconds));
    _setPhase(PomodoroPhase.longBreak, seconds, running: true);
    _resumeTicker();
    unawaited(
      _scheduleEndNotification(
        title: 'Long break complete',
        body: 'Start your next study sprint.',
      ),
    );
  }

  /// Demo helper: fast-forwards the active phase to completion so reviewers
  /// can test stats, timeline blocks, task round tracking, and sound alerts.
  Future<void> completePhaseForDemo() async {
    if (state.phase == PomodoroPhase.idle) return;
    _targetEndTime = null;
    await _onPhaseFinished();
  }

  @visibleForTesting
  void setRemainingForTest(int seconds) {
    _targetEndTime = DateTime.now().add(Duration(seconds: seconds));
    state = state.copyWith(remainingSeconds: seconds);
  }

  void _resumeTicker() {
    _timer?.cancel();
    _targetEndTime ??= DateTime.now().add(Duration(seconds: state.remainingSeconds));
    state = state.copyWith(isRunning: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_targetEndTime == null) return;
    final remaining = _targetEndTime!.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      _targetEndTime = null;
      unawaited(_onPhaseFinished());
    } else {
      state = state.copyWith(remainingSeconds: remaining);
    }
  }

  Future<void> _scheduleEndNotificationForCurrentPhase() async {
    final (title, body) = switch (state.phase) {
      PomodoroPhase.focus => (
          'Focus complete',
          'Time for a break. Nice work!',
        ),
      PomodoroPhase.shortBreak => (
          'Break over',
          'Ready for another focus round?',
        ),
      PomodoroPhase.longBreak => (
          'Long break complete',
          'Start your next study sprint.',
        ),
      PomodoroPhase.idle => ('Mindoro', 'Timer'),
    };
    await _scheduleEndNotification(title: title, body: body);
  }

  Future<void> _scheduleEndNotification({
    required String title,
    required String body,
  }) async {
    if (state.phase == PomodoroPhase.idle) return;
    final when = _targetEndTime ??
        DateTime.now().add(
          Duration(seconds: state.remainingSeconds),
        );
    await NotificationsService.schedulePhaseEnd(
      when: when,
      title: title,
      body: body,
    );
  }

  Future<void> _onPhaseFinished() async {
    _timer?.cancel();
    _timer = null;
    _targetEndTime = null;
    await NotificationsService.cancelScheduled();

    switch (state.phase) {
      case PomodoroPhase.focus:
        try {
          await _historyRepo.incrementToday(userId);
        } catch (e) {
          debugPrint('Failed to increment session history: $e');
        }

        final linkedTask = ref.read(linkedTaskProvider);
        if (linkedTask != null) {
          final updatedTask = linkedTask.copyWith(
            completedRounds: linkedTask.completedRounds + 1,
          );
          try {
            await ref.read(taskRepositoryProvider).updateTask(updatedTask);
          } catch (e) {
            debugPrint('Failed to update linked task: $e');
          }
          ref.read(linkedTaskProvider.notifier).state = updatedTask;
        }

        await NotificationsService.showNow(
          title: 'Focus session done',
          body: 'Take a short break — you earned it.',
          soundName: _settings.alarmSound,
        );
        final nextCycle = state.completedInCycle + 1;
        if (nextCycle >= _settings.sessionsPerLongBreak) {
          state = state.copyWith(completedInCycle: 0);
          _beginLongBreak();
        } else {
          state = state.copyWith(completedInCycle: nextCycle);
          _beginShortBreak();
        }
        break;
      case PomodoroPhase.shortBreak:
        await NotificationsService.showNow(
          title: 'Break finished',
          body: 'Back to focus mode.',
          soundName: _settings.alarmSound,
        );
        _beginFocus();
        break;
      case PomodoroPhase.longBreak:
        await NotificationsService.showNow(
          title: 'Long break finished',
          body: 'Start a new focus session.',
          soundName: _settings.alarmSound,
        );
        _beginFocus();
        break;
      case PomodoroPhase.idle:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }
}
