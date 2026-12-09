import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/core/constants/pomodoro_constants.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/features/auth/presentation/sign_in_screen.dart';
import 'package:mindoro/features/pomodoro/application/pomodoro_notifier.dart';
import 'package:mindoro/features/pomodoro/data/models/pomodoro_settings.dart';
import 'package:mindoro/features/pomodoro/presentation/linked_task_provider.dart';
import 'package:mindoro/features/profile/data/models/app_theme_mode.dart';
import 'package:mindoro/features/tasks/data/models/task_item.dart';

void main() {
  group('Widget Tests', () {
    testWidgets('GlassCard renders child widget with correct text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: GlassCard(
              child: Text('Glassmorphism Child'),
            ),
          ),
        ),
      );

      expect(find.text('Glassmorphism Child'), findsOneWidget);
      expect(find.byType(GlassCard), findsOneWidget);
    });

    testWidgets('SignInScreen activates Interactive Demo Mode on tap', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      late ProviderContainer container;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              return const MaterialApp(
                home: SignInScreen(),
              );
            },
          ),
        ),
      );

      container = ProviderScope.containerOf(
        tester.element(find.byType(SignInScreen)),
      );

      await tester.pumpAndSettle();

      expect(find.text('Try Interactive Demo'), findsOneWidget);
      expect(container.read(demoModeProvider), false);

      await tester.tap(find.text('Try Interactive Demo'));
      await tester.pump();

      expect(container.read(demoModeProvider), true);
      expect(container.read(currentUserProvider)?.id, 'demo-user');
    });
  });

  group('Demo Repositories & Providers Tests', () {
    test('DemoTaskRepository supports seeded fetch, create, update, and delete', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(demoModeProvider.notifier).state = true;
      final repo = container.read(taskRepositoryProvider);

      final initial = await repo.fetchTasks('demo-user');
      expect(initial.length, greaterThanOrEqualTo(3));

      final created = await repo.createTask(
        userId: 'demo-user',
        title: 'Prepare Demo',
        expectedRounds: 2,
        colorHex: '#4CAF50',
      );
      expect(created.title, 'Prepare Demo');

      final afterCreate = await repo.fetchTasks('demo-user');
      expect(afterCreate.first.id, created.id);

      await repo.updateTask(created.copyWith(completed: true, clearColor: true));
      final afterUpdate = await repo.fetchTasks('demo-user');
      final updated = afterUpdate.firstWhere((t) => t.id == created.id);
      expect(updated.completed, true);
      expect(updated.colorHex, isNull);

      await repo.deleteTask(created.id);
      final afterDelete = await repo.fetchTasks('demo-user');
      expect(afterDelete.any((t) => t.id == created.id), false);
    });

    test('DemoProfileRepository updates theme and onboarding state', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(demoModeProvider.notifier).state = true;
      final repo = container.read(profileRepositoryProvider);

      final profile = await repo.fetchProfile('demo-user');
      expect(profile?.onboardingCompleted, true);
      expect(profile?.theme, AppThemeMode.dark);

      await repo.updateProfile(
        userId: 'demo-user',
        theme: AppThemeMode.girly.toDb(),
        onboardingCompleted: false,
      );

      final updated = await repo.fetchProfile('demo-user');
      expect(updated?.theme, AppThemeMode.girly);
      expect(updated?.onboardingCompleted, false);
    });

    test('DemoSessionHistoryRepository tracks today and 7-day totals', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(demoModeProvider.notifier).state = true;
      final repo = container.read(sessionHistoryRepositoryProvider);

      final before = await repo.loadStats('demo-user');
      await repo.incrementToday('demo-user');
      final after = await repo.loadStats('demo-user');

      expect(after.todaySessions, before.todaySessions + 1);
      expect(after.lastSevenDaysTotal, before.lastSevenDaysTotal + 1);
    });

    test('DemoAuthRepository signOut clears demo mode and linked task', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(demoModeProvider.notifier).state = true;
      container.read(linkedTaskProvider.notifier).state = TaskItem(
        id: 't1',
        userId: 'demo-user',
        title: 'Task',
        completed: false,
        createdAt: DateTime.now(),
      );

      await container.read(authRepositoryProvider).signOut();

      expect(container.read(demoModeProvider), false);
      expect(container.read(linkedTaskProvider), isNull);
    });
  });

  group('Pomodoro State & Models Unit Tests', () {
    test('PomodoroState initial state is idle and non-running', () {
      final state = PomodoroState.initial();
      expect(state.phase, PomodoroPhase.idle);
      expect(state.remainingSeconds, 0);
      expect(state.isRunning, false);
      expect(state.completedInCycle, 0);
    });

    test('PomodoroNotifier start, pause, completePhaseForDemo, and reset work end-to-end', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(demoModeProvider.notifier).state = true;
      final tasks = await container.read(taskRepositoryProvider).fetchTasks('demo-user');
      final linked = tasks.first;
      container.read(linkedTaskProvider.notifier).state = linked;

      final notifier = container.read(pomodoroControllerProvider('demo-user').notifier);
      final statsBefore = await container.read(sessionHistoryRepositoryProvider).loadStats('demo-user');

      await notifier.start();
      expect(container.read(pomodoroControllerProvider('demo-user')).phase, PomodoroPhase.focus);
      expect(container.read(pomodoroControllerProvider('demo-user')).isRunning, true);

      notifier.pause();
      expect(container.read(pomodoroControllerProvider('demo-user')).isRunning, false);

      await notifier.completePhaseForDemo();
      final afterComplete = container.read(pomodoroControllerProvider('demo-user'));
      expect(afterComplete.phase, PomodoroPhase.shortBreak);
      expect(afterComplete.completedInCycle, 1);

      final statsAfter = await container.read(sessionHistoryRepositoryProvider).loadStats('demo-user');
      expect(statsAfter.todaySessions, statsBefore.todaySessions + 1);
      expect(
        container.read(linkedTaskProvider)?.completedRounds,
        linked.completedRounds + 1,
      );

      await notifier.reset();
      expect(container.read(pomodoroControllerProvider('demo-user')).phase, PomodoroPhase.idle);
    });

    test('PomodoroSettings fromMap and toUpsertMap work correctly', () {
      final map = {
        'user_id': 'u123',
        'focus_time': 30,
        'break_time': 10,
        'sessions': 6,
        'alarm_sound': 'chime',
      };

      final settings = PomodoroSettings.fromMap(map);
      expect(settings.userId, 'u123');
      expect(settings.focusMinutes, 30);
      expect(settings.breakMinutes, 10);
      expect(settings.sessionsPerLongBreak, 6);
      expect(settings.alarmSound, 'chime');

      final upsert = settings.toUpsertMap();
      expect(upsert['user_id'], 'u123');
      expect(upsert['focus_time'], 30);
      expect(upsert['break_time'], 10);
      expect(upsert['sessions'], 6);
      expect(upsert['alarm_sound'], 'chime');
    });

    test('kLongBreakMinutes is 15 minutes', () {
      expect(kLongBreakMinutes, 15);
    });

    test('TaskItem fromMap and toMap roundtrip', () {
      final now = DateTime.now();
      final task = TaskItem(
        id: 't-1',
        userId: 'u-1',
        title: 'Complete homework',
        completed: false,
        expectedRounds: 4,
        completedRounds: 2,
        colorHex: '#4CAF50',
        createdAt: now,
      );

      final map = task.toMap();
      final reconstructed = TaskItem.fromMap(map);
      expect(reconstructed.id, task.id);
      expect(reconstructed.title, task.title);
      expect(reconstructed.expectedRounds, 4);
      expect(reconstructed.completedRounds, 2);
      expect(reconstructed.colorHex, '#4CAF50');
    });
  });
}
