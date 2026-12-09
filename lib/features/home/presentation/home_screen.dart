import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/features/pomodoro/application/pomodoro_notifier.dart';
import 'package:mindoro/features/pomodoro/presentation/linked_task_provider.dart';
import 'package:mindoro/features/pomodoro/presentation/pomodoro_providers.dart';
import 'package:mindoro/features/pomodoro/presentation/widgets/pomodoro_card.dart';
import 'package:mindoro/features/tasks/data/models/task_item.dart';
import 'package:mindoro/features/tasks/presentation/tasks_providers.dart';
import 'package:mindoro/features/profile/presentation/profile_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.userId});

  final String userId;

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksStreamProvider(userId));
    final statsAsync = ref.watch(sessionStatsStreamProvider(userId));
    final pomodoro = ref.watch(pomodoroControllerProvider(userId));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pomodoroSettings = ref.watch(pomodoroSettingsStreamProvider(userId)).valueOrNull;
    final sessionsGoal = pomodoroSettings?.sessionsPerLongBreak ?? 4;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(tasksStreamProvider(userId));
        ref.invalidate(sessionStatsStreamProvider(userId));
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // ── Compact Header ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 8),
              child: statsAsync.when(
                data: (stats) => _CompactHeader(
                  todaySessions: stats.todaySessions,
                  sessionsGoal: sessionsGoal,
                ),
                loading: () => _CompactHeader(todaySessions: 0, sessionsGoal: sessionsGoal),
                error: (_, __) => _CompactHeader(todaySessions: 0, sessionsGoal: sessionsGoal),
              ),
            ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.05, end: 0),
          ),

          // ── Gamified Stat Cards ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: statsAsync.when(
                data: (stats) {
                  final hasStreak = stats.todaySessions > 0;
                  return Row(
                    children: [
                      Expanded(
                        child: _GamifiedStatCard(
                          label: 'Sessions today',
                          value: '${stats.todaySessions}',
                          icon: Icons.bolt_rounded,
                          color: MindoroColors.warning,
                          isActive: hasStreak,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _GamifiedStatCard(
                          label: 'Last 7 days',
                          value: '${stats.lastSevenDaysTotal}',
                          icon: Icons.local_fire_department_rounded,
                          color: MindoroColors.error,
                          isActive: stats.lastSevenDaysTotal > 0,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.1, end: 0);
                },
                loading: () => Row(
                  children: [
                    Expanded(child: _SkeletonCard().animate(onPlay: (c) => c.repeat()).shimmer(duration: 1500.ms)),
                    const SizedBox(width: 16),
                    Expanded(
                        child: _SkeletonCard()
                            .animate(onPlay: (c) => c.repeat())
                            .shimmer(duration: 1500.ms, delay: 200.ms)),
                  ],
                ),
                error: (e, _) => Text('Stats unavailable: $e'),
              ),
            ),
          ),

          // ── Pomodoro Card ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              child: PomodoroCard(userId: userId, state: pomodoro)
                  .animate()
                  .fadeIn(duration: 600.ms, delay: 200.ms)
                  .slideY(begin: 0.1, end: 0),
            ),
          ),

          // ── Time-Blocking Timeline ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Today's Flow",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const Spacer(),
                      statsAsync.maybeWhen(
                        data: (stats) {
                          if (stats.todaySessions == 0) return const SizedBox.shrink();
                          final focusMin = pomodoroSettings?.focusMinutes ?? 25;
                          final totalMin = stats.todaySessions * focusMin;
                          final h = totalMin ~/ 60;
                          final m = totalMin % 60;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: MindoroColors.indigo.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              h > 0 ? '${h}h ${m}m focused' : '${m}m focused',
                              style: const TextStyle(
                                color: MindoroColors.indigo,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          );
                        },
                        orElse: () => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  statsAsync.when(
                    data: (stats) => _TimeBlockTimeline(
                      completedSessions: stats.todaySessions,
                      totalSlots: sessionsGoal.clamp(4, 12),
                      focusMinutes: pomodoroSettings?.focusMinutes ?? 25,
                    ),
                    loading: () => const SizedBox(height: 64),
                    error: (_, __) => const SizedBox(height: 64),
                  ),
                ],
              ).animate().fadeIn(delay: 300.ms),
            ),
          ),

          // ── Today's Tasks ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Row(
                children: [
                  Text(
                    'Tasks',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  tasksAsync.maybeWhen(
                    data: (tasks) {
                      final today = tasks.where((t) => _isToday(t.createdAt)).toList();
                      final completed = today.where((t) => t.completed).length;
                      if (today.isEmpty) return const SizedBox.shrink();
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: MindoroColors.success.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$completed / ${today.length} done',
                          style: const TextStyle(
                            color: MindoroColors.success,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                    orElse: () => const SizedBox.shrink(),
                  ),
                ],
              ).animate().fadeIn(delay: 400.ms),
            ),
          ),

          tasksAsync.when(
            data: (tasks) {
              final today = tasks.where((t) => _isToday(t.createdAt)).toList();
              if (today.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: MindoroColors.indigo.withValues(alpha: 0.1),
                            ),
                            child: const Icon(Icons.task_alt_rounded, color: MindoroColors.indigo, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'All clear for today',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Add tasks from the Tasks tab.',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 500.ms),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final task = today[index];
                    return _HomeTaskTile(
                      task: task,
                      onToggle: () {
                        final updated = task.copyWith(completed: !task.completed);
                        ref.read(taskRepositoryProvider).updateTask(updated);
                        if (ref.read(linkedTaskProvider)?.id == task.id) {
                          ref.read(linkedTaskProvider.notifier).state =
                              updated.completed ? null : updated;
                        }
                      },
                    )
                        .animate(delay: (450 + index * 40).ms)
                        .fadeIn(duration: 400.ms)
                        .slideX(begin: 0.05, end: 0, curve: Curves.easeOut);
                  },
                  childCount: today.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load tasks: $e'),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 140)),
        ],
      ),
    );
  }
}

// ── Compact Header ──

class _CompactHeader extends StatelessWidget {
  const _CompactHeader({
    required this.todaySessions,
    required this.sessionsGoal,
  });

  final int todaySessions;
  final int sessionsGoal;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final dateStr = DateFormat('E, MMM d').format(now);

    return Row(
      children: [
        // Left: Date + micro-summary
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateStr,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: todaySessions > 0 ? MindoroColors.success : MindoroColors.textMuted,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$todaySessions / $sessionsGoal rounds',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ],
        ),
        const Spacer(),
        // Right: Avatar
        GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          },
          child: Container(
            width: 44,
            height: 44,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: MindoroColors.accentGradient,
              boxShadow: [
                BoxShadow(
                  color: MindoroColors.purple.withValues(alpha: 0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _StarsPainter(),
                ),
                const Center(
                  child: Icon(Icons.person_rounded, color: Colors.white, size: 22),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Gamified Stat Card with Streak Glow ──

class _GamifiedStatCard extends StatelessWidget {
  const _GamifiedStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isActive,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Animated glowing icon when active
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isActive ? 0.2 : 0.1),
              shape: BoxShape.circle,
              boxShadow: isActive
                  ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 16)]
                  : null,
            ),
            child: Icon(icon, color: color, size: 20),
          ).animate(
            target: isActive ? 1 : 0,
            onPlay: (controller) {
              if (isActive) controller.repeat(reverse: true);
            },
          ).scaleXY(
            begin: 1.0,
            end: 1.15,
            duration: 1200.ms,
            curve: Curves.easeInOut,
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

// ── Time-Blocking Timeline ──

class _TimeBlockTimeline extends StatelessWidget {
  const _TimeBlockTimeline({
    required this.completedSessions,
    required this.totalSlots,
    required this.focusMinutes,
  });

  final int completedSessions;
  final int totalSlots;
  final int focusMinutes;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final slotCount = max(totalSlots, completedSessions);

    if (completedSessions == 0) {
      // Beautiful empty state with dashed blocks
      return SizedBox(
        height: 64,
        child: Row(
          children: List.generate(slotCount, (i) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: i < slotCount - 1 ? 6 : 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? MindoroColors.borderDark
                        : MindoroColors.borderLight,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.hourglass_empty_rounded,
                    size: 16,
                    color: isDark ? MindoroColors.textMuted.withValues(alpha: 0.4) : MindoroColors.textMutedLight.withValues(alpha: 0.4),
                  ),
                ),
              ),
            );
          }),
        ),
      );
    }

    // Filled + remaining blocks
    return SizedBox(
      height: 64,
      child: Row(
        children: List.generate(slotCount, (i) {
          final isFilled = i < completedSessions;
          // Color cycles through indigo → purple → success for variety
          final blockColors = [
            MindoroColors.indigo,
            MindoroColors.purple,
            MindoroColors.purpleLight,
            MindoroColors.indigoDark,
          ];
          final blockColor = blockColors[i % blockColors.length];

          return Expanded(
            child: AnimatedContainer(
              duration: Duration(milliseconds: 400 + (i * 50)),
              curve: Curves.easeOutBack,
              margin: EdgeInsets.only(right: i < slotCount - 1 ? 6 : 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: isFilled
                    ? LinearGradient(
                        colors: [blockColor.withValues(alpha: 0.6), blockColor],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      )
                    : null,
                border: isFilled
                    ? null
                    : Border.all(
                        color: isDark ? MindoroColors.borderDark : MindoroColors.borderLight,
                        width: 1.5,
                      ),
                boxShadow: isFilled
                    ? [BoxShadow(color: blockColor.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 2))]
                    : null,
              ),
              child: Center(
                child: isFilled
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded, size: 16, color: Colors.white.withValues(alpha: 0.9)),
                          Text(
                            '${focusMinutes}m',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      )
                    : Icon(
                        Icons.hourglass_empty_rounded,
                        size: 16,
                        color: isDark
                            ? MindoroColors.textMuted.withValues(alpha: 0.4)
                            : MindoroColors.textMutedLight.withValues(alpha: 0.4),
                      ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Skeleton Card ──

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 120,
      decoration: BoxDecoration(
        color: isDark ? MindoroColors.navySurface : MindoroColors.lightCard,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

// ── Home Task Tile ──

class _HomeTaskTile extends StatelessWidget {
  const _HomeTaskTile({required this.task, required this.onToggle});

  final TaskItem task;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = task.colorHex != null
        ? Color(int.parse(task.colorHex!.replaceFirst('#', '0xFF')))
        : MindoroColors.indigo;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 5),
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: 16,
        color: isDark
            ? MindoroColors.navyCard.withValues(alpha: task.completed ? 0.3 : 0.8)
            : MindoroColors.lightCard.withValues(alpha: task.completed ? 0.5 : 1),
        borderOpacity: task.completed ? 0.05 : 0.15,
        child: ListTile(
          onTap: onToggle,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          leading: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: task.completed ? accent : Colors.transparent,
              border: Border.all(
                color: task.completed ? accent : accent.withValues(alpha: 0.6),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.check,
              size: 16,
              color: task.completed ? Colors.white : Colors.transparent,
            ),
          ),
          title: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: Theme.of(context).textTheme.titleSmall!.copyWith(
                  decoration: task.completed ? TextDecoration.lineThrough : TextDecoration.none,
                  color: task.completed
                      ? (isDark ? MindoroColors.textMuted : MindoroColors.textMutedLight)
                      : (isDark ? Colors.white : MindoroColors.textPrimaryLight),
                ),
            child: Text(task.title),
          ),
          trailing: task.expectedRounds > 1
              ? Text(
                  '${task.completedRounds}/${task.expectedRounds}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark ? MindoroColors.textMuted : MindoroColors.textMutedLight,
                        fontWeight: FontWeight.w600,
                      ),
                )
              : null,
        ),
      ),
    );
  }
}

// ── Stars Painter ──

class _StarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.6);
    final random = Random(42); // fixed seed for consistent stars
    for (int i = 0; i < 20; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
