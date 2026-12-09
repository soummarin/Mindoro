import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/core/constants/pomodoro_constants.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/features/pomodoro/application/pomodoro_notifier.dart';
import 'package:mindoro/features/pomodoro/presentation/linked_task_provider.dart';
import 'package:mindoro/features/pomodoro/presentation/pomodoro_providers.dart';

import 'package:mindoro/features/tasks/presentation/tasks_providers.dart';

class PomodoroCard extends ConsumerWidget {
  const PomodoroCard({
    super.key,
    required this.userId,
    required this.state,
  });

  final String userId;
  final PomodoroState state;

  String _format(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _phaseLabel(PomodoroPhase phase) {
    return switch (phase) {
      PomodoroPhase.idle => 'Ready',
      PomodoroPhase.focus => 'Focus',
      PomodoroPhase.shortBreak => 'Short Break',
      PomodoroPhase.longBreak => 'Long Break',
    };
  }

  Color _phaseColor(PomodoroPhase phase) {
    return switch (phase) {
      PomodoroPhase.idle => MindoroColors.indigo,
      PomodoroPhase.focus => MindoroColors.error,
      PomodoroPhase.shortBreak => MindoroColors.success,
      PomodoroPhase.longBreak => MindoroColors.purple,
    };
  }

  IconData _phaseIcon(PomodoroPhase phase) {
    return switch (phase) {
      PomodoroPhase.idle => Icons.play_circle_outline_rounded,
      PomodoroPhase.focus => Icons.local_fire_department_rounded,
      PomodoroPhase.shortBreak => Icons.coffee_rounded,
      PomodoroPhase.longBreak => Icons.self_improvement_rounded,
    };
  }

  int _totalSecondsForPhase(PomodoroPhase phase, PomodoroSettingsLike s) {
    return switch (phase) {
      PomodoroPhase.focus => s.focusMinutes * 60,
      PomodoroPhase.shortBreak => s.breakMinutes * 60,
      PomodoroPhase.longBreak => kLongBreakMinutes * 60,
      PomodoroPhase.idle => 1,
    };
  }

  void _openTaskSelector(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          minChildSize: 0.3,
          maxChildSize: 0.7,
          builder: (ctx, scrollController) {
            return Consumer(
              builder: (ctx, modalRef, _) {
                final tasksAsync = modalRef.watch(tasksStreamProvider(userId));
                final isDark = Theme.of(ctx).brightness == Brightness.dark;
                return GlassCard(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  color: isDark
                      ? MindoroColors.navyCard.withValues(alpha: 0.94)
                      : Colors.white.withValues(alpha: 0.95),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: MindoroColors.textMuted,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        'Link a task',
                        style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stay focused on what matters.',
                        style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                              color: isDark
                                  ? MindoroColors.textSecondary
                                  : MindoroColors.textSecondaryLight,
                            ),
                      ),
                      const SizedBox(height: 16),
                      // Unlink option
                      ListTile(
                        dense: true,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        leading: Icon(Icons.link_off_rounded,
                            color: MindoroColors.textMuted, size: 20),
                        title: Text(
                          'No task (free focus)',
                          style: TextStyle(
                            color: isDark
                                ? MindoroColors.textSecondary
                                : MindoroColors.textSecondaryLight,
                            fontSize: 14,
                          ),
                        ),
                        onTap: () {
                          modalRef.read(linkedTaskProvider.notifier).state =
                              null;
                          Navigator.pop(ctx);
                        },
                      ),
                      const Divider(height: 16),
                      Expanded(
                        child: tasksAsync.when(
                          data: (tasks) {
                            final incomplete =
                                tasks.where((t) => !t.completed).toList();
                            if (incomplete.isEmpty) {
                              return Center(
                                child: Text(
                                  'No incomplete tasks.\nCreate one in the Tasks tab.',
                                  textAlign: TextAlign.center,
                                  style:
                                      TextStyle(color: MindoroColors.textMuted),
                                ),
                              );
                            }
                            return ListView.builder(
                              controller: scrollController,
                              itemCount: incomplete.length,
                              itemBuilder: (ctx, i) {
                                final task = incomplete[i];
                                final dotColor = task.colorHex != null
                                    ? Color(int.parse(
                                        task.colorHex!.replaceFirst('#', '0xFF')))
                                    : MindoroColors.indigo;
                                return ListTile(
                                  dense: true,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  leading: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: dotColor,
                                    ),
                                  ),
                                  title: Text(
                                    task.title,
                                    style: const TextStyle(fontSize: 14),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: task.expectedRounds > 1
                                      ? Text(
                                          '${task.completedRounds}/${task.expectedRounds}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: MindoroColors.textMuted,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        )
                                      : null,
                                  onTap: () {
                                    modalRef
                                        .read(linkedTaskProvider.notifier)
                                        .state = task;
                                    Navigator.pop(ctx);
                                  },
                                );
                              },
                            );
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Center(child: Text('Error: $e')),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(pomodoroControllerProvider(userId).notifier);
    final settings = ref.watch(pomodoroSettingsStreamProvider(userId)).valueOrNull;
    final linkedTask = ref.watch(linkedTaskProvider);
    final isDemo = ref.watch(demoModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final s = PomodoroSettingsLike(
      focusMinutes: settings?.focusMinutes ?? 25,
      breakMinutes: settings?.breakMinutes ?? 5,
    );
    final displaySeconds = state.phase == PomodoroPhase.idle
        ? s.focusMinutes * 60
        : state.remainingSeconds;
    final total = _totalSecondsForPhase(state.phase, s).clamp(1, 99999);
    final progress = state.phase == PomodoroPhase.idle
        ? 0.0
        : 1 - (state.remainingSeconds / total).clamp(0.0, 1.0);

    final phaseColor = _phaseColor(state.phase);
    final isPaused = !state.isRunning && state.phase != PomodoroPhase.idle;

    return Stack(
      children: [
        GlassCard(
          padding: const EdgeInsets.all(24),
          color: isDark
              ? MindoroColors.navyCard.withValues(alpha: 0.6)
              : MindoroColors.lightCard.withValues(alpha: 0.6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              Row(
                children: [
                  Text(
                    'Pomodoro',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: phaseColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: phaseColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      _phaseLabel(state.phase),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: phaseColor,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // ── Linked Task Chip ──
              GestureDetector(
                onTap: () => _openTaskSelector(context, ref),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: linkedTask != null
                        ? phaseColor.withValues(alpha: 0.08)
                        : (isDark ? MindoroColors.navySurface : MindoroColors.lightSurface),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: linkedTask != null
                          ? phaseColor.withValues(alpha: 0.25)
                          : (isDark ? MindoroColors.borderDark : MindoroColors.borderLight),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (linkedTask != null) ...[
                        // Checkbox to complete the task
                        GestureDetector(
                          onTap: () async {
                            final repo = ref.read(taskRepositoryProvider);
                            await repo.updateTask(
                              linkedTask.copyWith(completed: true),
                            );
                            ref.read(linkedTaskProvider.notifier).state = null;
                          },
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: phaseColor, width: 2),
                            ),
                            child: const Icon(Icons.check, size: 12, color: Colors.transparent),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Focusing on',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: phaseColor.withValues(alpha: 0.7),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                linkedTask.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(Icons.swap_horiz_rounded, size: 18, color: MindoroColors.textMuted),
                      ] else ...[
                        Icon(Icons.add_circle_outline_rounded, size: 18, color: MindoroColors.textMuted),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Link a task to stay focused',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: isDark ? MindoroColors.textMuted : MindoroColors.textMutedLight,
                                  fontStyle: FontStyle.italic,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Timer Display ──
              Row(
                children: [
                  // Time text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _format(displaySeconds),
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -2,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.repeat_rounded,
                                size: 16,
                                color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight),
                            const SizedBox(width: 6),
                            Text(
                              'Round ${state.completedInCycle + 1} of ${settings?.sessionsPerLongBreak ?? 4}',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // ── Animated Circular Progress ──
                  SizedBox(
                    height: 100,
                    width: 100,
                    child: _AnimatedProgressRing(
                      progress: progress,
                      phaseColor: phaseColor,
                      isRunning: state.isRunning,
                      phase: state.phase,
                      icon: _phaseIcon(state.phase),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Controls ──
              Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: state.isRunning ? null : MindoroColors.accentGradient,
                        color: state.isRunning
                            ? (isDark ? MindoroColors.navySurface : MindoroColors.lightSurface)
                            : null,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: state.isRunning ? null : MindoroColors.purpleGlowShadow,
                      ),
                      child: FilledButton.icon(
                        onPressed: () async {
                          if (state.isRunning) {
                            notifier.pause();
                          } else {
                            await notifier.start();
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor:
                              state.isRunning ? (isDark ? Colors.white : MindoroColors.textPrimaryLight) : Colors.white,
                        ),
                        icon: Icon(
                          state.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        ),
                        label: Text(state.isRunning ? 'Pause' : 'Start Focus'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (isDemo && state.phase != PomodoroPhase.idle) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? MindoroColors.navySurface : MindoroColors.lightSurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: IconButton(
                        tooltip: 'Demo: finish phase now',
                        onPressed: notifier.completePhaseForDemo,
                        icon: const Icon(Icons.fast_forward_rounded),
                        color: phaseColor,
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? MindoroColors.navySurface : MindoroColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: IconButton(
                      tooltip: 'Reset timer',
                      onPressed: notifier.reset,
                      icon: const Icon(Icons.restart_alt_rounded),
                      color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ── Pause Freeze Overlay ──
        if (isPaused)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(
                  color: (isDark ? MindoroColors.navy : Colors.white).withValues(alpha: 0.72),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: phaseColor.withValues(alpha: 0.15),
                            boxShadow: [
                              BoxShadow(color: phaseColor.withValues(alpha: 0.2), blurRadius: 30),
                            ],
                          ),
                          child: Icon(Icons.pause_rounded, color: phaseColor, size: 40),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Paused · ${_format(state.remainingSeconds)}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark ? Colors.white : MindoroColors.textPrimaryLight,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap to resume',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: isDark
                                    ? MindoroColors.textSecondary
                                    : MindoroColors.textSecondaryLight,
                              ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FilledButton.icon(
                              onPressed: () => notifier.start(),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('Resume'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(140, 48),
                                backgroundColor: phaseColor,
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton.icon(
                              onPressed: notifier.reset,
                              icon: const Icon(Icons.restart_alt_rounded),
                              label: const Text('Reset'),
                            ),
                          ],
                        ),
                      ],
                    ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.95, 0.95)),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ── Animated Progress Ring with particle effects ──

class _AnimatedProgressRing extends StatefulWidget {
  const _AnimatedProgressRing({
    required this.progress,
    required this.phaseColor,
    required this.isRunning,
    required this.phase,
    required this.icon,
  });

  final double progress;
  final Color phaseColor;
  final bool isRunning;
  final PomodoroPhase phase;
  final IconData icon;

  @override
  State<_AnimatedProgressRing> createState() => _AnimatedProgressRingState();
}

class _AnimatedProgressRingState extends State<_AnimatedProgressRing> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (widget.isRunning) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _AnimatedProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRunning && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isRunning && _pulseController.isAnimating) {
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final pulseScale = widget.isRunning ? 1.0 + (_pulseController.value * 0.04) : 1.0;
        final glowOpacity = widget.isRunning ? 0.15 + (_pulseController.value * 0.25) : 0.1;

        return Transform.scale(
          scale: pulseScale,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Glow behind the ring
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: widget.phaseColor.withValues(alpha: glowOpacity),
                      blurRadius: widget.isRunning ? 30 : 12,
                      spreadRadius: widget.isRunning ? 4 : 0,
                    ),
                  ],
                ),
              ),

              // Gradient ring
              CustomPaint(
                painter: _GradientRingPainter(
                  progress: widget.progress,
                  color: widget.phaseColor,
                  isIdle: widget.phase == PomodoroPhase.idle,
                ),
              ),

              // Center icon with dynamic opacity based on progress
              Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.phaseColor.withValues(alpha: 0.08 + (widget.progress * 0.12)),
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.phaseColor.withValues(alpha: 0.5 + (widget.progress * 0.5)),
                    size: 28,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GradientRingPainter extends CustomPainter {
  _GradientRingPainter({
    required this.progress,
    required this.color,
    required this.isIdle,
  });

  final double progress;
  final Color color;
  final bool isIdle;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 10) / 2;
    const strokeWidth = 8.0;

    // Track
    final trackPaint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    if (isIdle || progress <= 0) return;

    // Gradient arc
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweepAngle = 2 * pi * progress;

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -pi / 2,
        endAngle: -pi / 2 + sweepAngle,
        colors: [
          color.withValues(alpha: 0.4),
          color,
        ],
        stops: const [0.0, 1.0],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -pi / 2, sweepAngle, false, arcPaint);

    // Glowing dot at the tip
    final dotAngle = -pi / 2 + sweepAngle;
    final dotCenter = Offset(
      center.dx + radius * cos(dotAngle),
      center.dy + radius * sin(dotAngle),
    );

    final dotGlow = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(dotCenter, 5, dotGlow);

    final dotSolid = Paint()..color = color;
    canvas.drawCircle(dotCenter, 4, dotSolid);
  }

  @override
  bool shouldRepaint(covariant _GradientRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class PomodoroSettingsLike {
  const PomodoroSettingsLike({
    required this.focusMinutes,
    required this.breakMinutes,
  });

  final int focusMinutes;
  final int breakMinutes;
}
