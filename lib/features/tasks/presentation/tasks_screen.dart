import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/features/pomodoro/presentation/linked_task_provider.dart';
import 'package:mindoro/features/tasks/data/models/task_item.dart';
import 'package:mindoro/features/tasks/presentation/tasks_providers.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key, required this.userId});

  final String userId;

  Future<void> _openEditor(
    BuildContext context,
    WidgetRef ref, {
    TaskItem? existing,
  }) async {
    final controller = TextEditingController(text: existing?.title ?? '');
    int expectedRounds = existing?.expectedRounds ?? 1;
    String? colorHex = existing?.colorHex;
    final formKey = GlobalKey<FormState>();
    final repo = ref.read(taskRepositoryProvider);
    
    // predefined colors
    const colors = [
      '#F44336', '#E91E63', '#9C27B0', '#673AB7', '#3F51B5', 
      '#2196F3', '#00BCD4', '#4CAF50', '#8BC34A', '#FFEB3B', 
      '#FF9800', '#FF5722'
    ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final isDark = Theme.of(ctx).brightness == Brightness.dark;
            final onSurface = Theme.of(ctx).colorScheme.onSurface;
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: GlassCard(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                color: isDark
                    ? MindoroColors.navyCard.withValues(alpha: 0.94)
                    : Colors.white.withValues(alpha: 0.96),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              existing == null ? 'New task' : 'Edit task',
                              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            if (existing != null)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: MindoroColors.error),
                                onPressed: () async {
                                  await repo.deleteTask(existing.id);
                                  if (ref.read(linkedTaskProvider)?.id == existing.id) {
                                    ref.read(linkedTaskProvider.notifier).state = null;
                                  }
                                  if (ctx.mounted) Navigator.pop(ctx);
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: controller,
                          autofocus: true,
                          decoration: const InputDecoration(
                            labelText: 'What do you want to accomplish?',
                            prefixIcon: Icon(Icons.check_circle_outline),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Enter a title';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Expected Rounds', style: Theme.of(ctx).textTheme.titleMedium),
                            Container(
                              decoration: BoxDecoration(
                                color: isDark
                                    ? MindoroColors.navySurface.withValues(alpha: 0.7)
                                    : MindoroColors.lightCard,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: onSurface.withValues(alpha: 0.12),
                                ),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: expectedRounds > 1
                                        ? () => setState(() => expectedRounds--)
                                        : null,
                                    icon: const Icon(Icons.remove_rounded),
                                    color: isDark
                                        ? MindoroColors.textSecondary
                                        : MindoroColors.textSecondaryLight,
                                    disabledColor: MindoroColors.textMuted.withValues(alpha: 0.3),
                                    iconSize: 20,
                                    padding: const EdgeInsets.all(8),
                                    constraints: const BoxConstraints(),
                                  ),
                                  SizedBox(
                                    width: 32,
                                    child: Center(
                                      child: Text(
                                        '$expectedRounds',
                                        style: TextStyle(
                                          color: onSurface,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: expectedRounds < 10
                                        ? () => setState(() => expectedRounds++)
                                        : null,
                                    icon: const Icon(Icons.add_rounded),
                                    color: isDark
                                        ? MindoroColors.textSecondary
                                        : MindoroColors.textSecondaryLight,
                                    disabledColor: MindoroColors.textMuted.withValues(alpha: 0.3),
                                    iconSize: 20,
                                    padding: const EdgeInsets.all(8),
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Text('Color', style: Theme.of(ctx).textTheme.titleSmall),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => setState(() => colorHex = null),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colorHex == null ? onSurface : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(Icons.block, size: 16),
                                ),
                              ),
                              for (final hex in colors)
                                GestureDetector(
                                  onTap: () => setState(() => colorHex = hex),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    margin: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(int.parse(hex.replaceFirst('#', '0xFF'))),
                                      border: Border.all(
                                        color: colorHex == hex ? onSurface : Colors.transparent,
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Container(
                          decoration: BoxDecoration(
                            gradient: MindoroColors.accentGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: MindoroColors.purpleGlowShadow,
                          ),
                          child: FilledButton(
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;
                              if (existing == null) {
                                await repo.createTask(
                                  userId: userId,
                                  title: controller.text.trim(),
                                  expectedRounds: expectedRounds,
                                  colorHex: colorHex,
                                );
                              } else {
                                final updated = existing.copyWith(
                                  title: controller.text.trim(),
                                  expectedRounds: expectedRounds,
                                  colorHex: colorHex,
                                  clearColor: colorHex == null,
                                );
                                await repo.updateTask(updated);
                                if (ref.read(linkedTaskProvider)?.id == existing.id) {
                                  ref.read(linkedTaskProvider.notifier).state = updated;
                                }
                              }
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                            ),
                            child: const Text('Save Task', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksStreamProvider(userId));
    final repo = ref.watch(taskRepositoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Text(
                  'Tasks',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.05, end: 0),
              ),
            ),
            
            tasksAsync.when(
              data: (tasks) {
                if (tasks.isEmpty) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDark ? MindoroColors.navySurface : MindoroColors.lightCard,
                                boxShadow: MindoroColors.glowShadow,
                              ),
                              child: const Icon(
                                Icons.add_task_rounded,
                                size: 48,
                                color: MindoroColors.indigo,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No tasks yet',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Capture what you want to study and stay organized.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                                  ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 200.ms).scale(curve: Curves.easeOutBack),
                    ),
                  );
                }
                
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final task = tasks[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
                        child: Dismissible(
                          key: ValueKey(task.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: const LinearGradient(
                                colors: [Colors.transparent, MindoroColors.error],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                            child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 28),
                          ),
                          onDismissed: (_) {
                            repo.deleteTask(task.id);
                            if (ref.read(linkedTaskProvider)?.id == task.id) {
                              ref.read(linkedTaskProvider.notifier).state = null;
                            }
                          },
                          child: GlassCard(
                            padding: EdgeInsets.zero,
                            borderRadius: 16,
                            color: isDark 
                                ? MindoroColors.navyCard.withValues(alpha: task.completed ? 0.3 : 0.8)
                                : MindoroColors.lightCard.withValues(alpha: task.completed ? 0.5 : 1),
                            borderOpacity: task.completed ? 0.05 : 0.15,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              leading: GestureDetector(
                                onTap: () {
                                  final updated = task.copyWith(completed: !task.completed);
                                  repo.updateTask(updated);
                                  if (ref.read(linkedTaskProvider)?.id == task.id) {
                                    ref.read(linkedTaskProvider.notifier).state =
                                        updated.completed ? null : updated;
                                  }
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: task.completed ? (task.colorHex != null ? Color(int.parse(task.colorHex!.replaceFirst('#', '0xFF'))) : MindoroColors.indigo) : Colors.transparent,
                                    border: Border.all(
                                      color: task.colorHex != null ? Color(int.parse(task.colorHex!.replaceFirst('#', '0xFF'))) : MindoroColors.indigo.withValues(alpha: task.completed ? 1.0 : 0.5),
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    size: 16,
                                    color: task.completed ? Colors.white : Colors.transparent,
                                  ),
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
                              subtitle: task.expectedRounds > 1 ? Text(
                                '${task.completedRounds} / ${task.expectedRounds} rounds',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: MindoroColors.textSecondary,
                                ),
                              ) : null,
                              trailing: IconButton(
                                icon: Icon(
                                  Icons.more_vert_rounded,
                                  color: isDark ? MindoroColors.textMuted : MindoroColors.textMutedLight,
                                ),
                                onPressed: () => _openEditor(context, ref, existing: task),
                              ),
                            ),
                          ),
                        ).animate(delay: (index * 40).ms).fadeIn(duration: 300.ms).slideX(begin: 0.05, end: 0, curve: Curves.easeOut),
                      );
                    },
                    childCount: tasks.length,
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
              error: (e, _) => SliverToBoxAdapter(
                child: Center(child: Text('Error: $e')),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: MindoroColors.accentGradient,
            boxShadow: MindoroColors.purpleGlowShadow,
          ),
          child: FloatingActionButton.extended(
            onPressed: () => _openEditor(context, ref),
            backgroundColor: Colors.transparent,
            elevation: 0,
            highlightElevation: 0,
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text('Task', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ).animate().scale(delay: 500.ms, curve: Curves.easeOutBack),
      ),
    );
  }
}
