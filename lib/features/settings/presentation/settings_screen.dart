import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/core/constants/pomodoro_constants.dart';
import 'package:mindoro/core/notifications/notifications_service.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/features/pomodoro/data/models/pomodoro_settings.dart';
import 'package:mindoro/features/pomodoro/presentation/pomodoro_providers.dart';
import 'package:mindoro/features/profile/data/models/app_theme_mode.dart';
import 'package:mindoro/features/profile/presentation/user_profile_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, required this.userId});

  final String userId;

  void _confirmSignOut(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        title: const Text('Sign out'),
        content: const Text('Are you sure you want to sign out of your account?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MindoroColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authRepositoryProvider).signOut();
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileStreamProvider(userId));
    final pomodoroAsync = ref.watch(pomodoroSettingsStreamProvider(userId));
    final isDemo = ref.watch(demoModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Text(
                  'Settings',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.05, end: 0),
              ),
            ),
            
            SliverToBoxAdapter(
              child: profileAsync.when(
                data: (profile) {
                  if (profile == null) return const SizedBox.shrink();
                  
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Appearance',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                              ),
                        ).animate().fadeIn(delay: 100.ms),
                        
                        const SizedBox(height: 12),
                        
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          child: Row(
                            children: [
                              _CompactThemeCard(
                                title: 'Midnight',
                                themeMode: AppThemeMode.dark,
                                bgColor: MindoroColors.navy,
                                accentColor: MindoroColors.indigo,
                                selected: profile.theme == AppThemeMode.dark,
                                onTap: () => ref.read(profileRepositoryProvider).updateProfile(
                                      userId: userId, theme: AppThemeMode.dark.toDb(),
                                    ),
                              ),
                              const SizedBox(width: 12),
                              _CompactThemeCard(
                                title: 'Daylight',
                                themeMode: AppThemeMode.light,
                                bgColor: MindoroColors.lightBg,
                                accentColor: MindoroColors.indigoMuted,
                                selected: profile.theme == AppThemeMode.light,
                                onTap: () => ref.read(profileRepositoryProvider).updateProfile(
                                      userId: userId, theme: AppThemeMode.light.toDb(),
                                    ),
                              ),
                              const SizedBox(width: 12),
                              _CompactThemeCard(
                                title: 'Neon Purple',
                                themeMode: AppThemeMode.girly,
                                bgColor: MindoroColors.neonBg,
                                accentColor: MindoroColors.purple,
                                selected: profile.theme == AppThemeMode.girly,
                                onTap: () => ref.read(profileRepositoryProvider).updateProfile(
                                      userId: userId, theme: AppThemeMode.girly.toDb(),
                                    ),
                              ),
                            ],
                          ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        Text(
                          'Pomodoro',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                              ),
                        ).animate().fadeIn(delay: 300.ms),
                        
                        const SizedBox(height: 12),
                        
                        pomodoroAsync.when(
                          data: (settings) => _PomodoroSettingsEditor(userId: userId, settings: settings).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (e, _) => Text('Error: $e'),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'Long breaks are always $kLongBreakMinutes minutes.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: isDark ? MindoroColors.textMuted : MindoroColors.textMutedLight,
                                ),
                          ),
                        ).animate().fadeIn(delay: 450.ms),
                        
                        const SizedBox(height: 32),
                        
                        Text(
                          'Account',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                              ),
                        ).animate().fadeIn(delay: 500.ms),
                        
                        const SizedBox(height: 12),
                        
                        GlassCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isDark ? MindoroColors.navySurface : MindoroColors.lightCard,
                                    ),
                                    child: const Icon(Icons.person_outline_rounded, color: MindoroColors.indigo),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isDemo ? 'Interactive Demo Mode' : 'Logged in as',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: isDemo
                                                    ? MindoroColors.indigo
                                                    : (isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight),
                                                fontWeight: isDemo ? FontWeight.w600 : null,
                                              ),
                                        ),
                                        Text(
                                          profile.email ?? 'Unknown',
                                          style: Theme.of(context).textTheme.titleMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (isDemo) ...[
                                const SizedBox(height: 16),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    ref.read(profileRepositoryProvider).updateProfile(
                                          userId: userId,
                                          onboardingCompleted: false,
                                        );
                                  },
                                  icon: const Icon(Icons.auto_awesome_rounded),
                                  label: const Text('Replay Onboarding Flow'),
                                ),
                              ],
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () => _confirmSignOut(context, ref),
                                icon: const Icon(Icons.logout_rounded, color: MindoroColors.error),
                                label: Text(
                                  isDemo ? 'Exit Demo' : 'Sign out',
                                  style: const TextStyle(color: MindoroColors.error),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: MindoroColors.error.withValues(alpha: 0.3)),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),
                        
                        const SizedBox(height: 120),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                )),
                error: (e, _) => Text('Error loading profile: $e'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactThemeCard extends StatelessWidget {
  const _CompactThemeCard({
    required this.title,
    required this.themeMode,
    required this.bgColor,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final AppThemeMode themeMode;
  final Color bgColor;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 110,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accentColor : (Theme.of(context).brightness == Brightness.dark ? MindoroColors.borderDark : MindoroColors.borderLight),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected ? [
            BoxShadow(color: accentColor.withValues(alpha: 0.2), blurRadius: 12)
          ] : null,
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accentColor.withValues(alpha: 0.2),
              ),
              child: selected 
                  ? Icon(Icons.check, color: accentColor, size: 18)
                  : const SizedBox(),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: themeMode == AppThemeMode.light ? MindoroColors.textPrimaryLight : Colors.white,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PomodoroSettingsEditor extends ConsumerStatefulWidget {
  const _PomodoroSettingsEditor({
    required this.userId,
    required this.settings,
  });

  final String userId;
  final PomodoroSettings settings;

  @override
  ConsumerState<_PomodoroSettingsEditor> createState() => _PomodoroSettingsEditorState();
}

class _PomodoroSettingsEditorState extends ConsumerState<_PomodoroSettingsEditor> {
  late double _focus;
  late double _break;
  late double _sessions;
  late String _alarmSound;

  @override
  void initState() {
    super.initState();
    _focus = widget.settings.focusMinutes.toDouble();
    _break = widget.settings.breakMinutes.toDouble();
    _sessions = widget.settings.sessionsPerLongBreak.toDouble();
    _alarmSound = widget.settings.alarmSound;
  }

  @override
  void didUpdateWidget(covariant _PomodoroSettingsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.userId != widget.settings.userId) return;
    _focus = widget.settings.focusMinutes.toDouble();
    _break = widget.settings.breakMinutes.toDouble();
    _sessions = widget.settings.sessionsPerLongBreak.toDouble();
    _alarmSound = widget.settings.alarmSound;
  }

  Future<void> _persist() async {
    await ref.read(pomodoroSettingsRepositoryProvider).upsert(
          PomodoroSettings(
            userId: widget.userId,
            focusMinutes: _focus.round(),
            breakMinutes: _break.round(),
            sessionsPerLongBreak: _sessions.round(),
            alarmSound: _alarmSound,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SettingsStepper(
          title: 'Focus Length',
          value: _focus.round(),
          unit: 'min',
          icon: Icons.local_fire_department_rounded,
          color: MindoroColors.error,
          min: 10,
          max: 90,
          step: 5,
          onChanged: (v) {
            setState(() => _focus = v.toDouble());
            _persist();
          },
        ),
        const SizedBox(height: 12),
        _SettingsStepper(
          title: 'Short Break',
          value: _break.round(),
          unit: 'min',
          icon: Icons.coffee_rounded,
          color: MindoroColors.success,
          min: 3,
          max: 30,
          step: 1,
          onChanged: (v) {
            setState(() => _break = v.toDouble());
            _persist();
          },
        ),
        const SizedBox(height: 12),
        _SettingsStepper(
          title: 'Rounds',
          value: _sessions.round(),
          unit: 'rounds',
          icon: Icons.repeat_rounded,
          color: MindoroColors.indigo,
          min: 1,
          max: 10,
          step: 1,
          onChanged: (v) {
            setState(() => _sessions = v.toDouble());
            _persist();
          },
        ),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: 16,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: MindoroColors.purple.withValues(alpha: 0.15),
                ),
                child: const Icon(Icons.music_note_rounded, color: MindoroColors.purple, size: 20),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Alarm Sound',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _alarmSound,
                  items: const [
                    DropdownMenuItem(value: 'bell', child: Text('Bell')),
                    DropdownMenuItem(value: 'chime', child: Text('Chime')),
                    DropdownMenuItem(value: 'digital', child: Text('Digital')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _alarmSound = v);
                      _persist();
                      NotificationsService.playSound(v);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsStepper extends StatelessWidget {
  const _SettingsStepper({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    required this.min,
    required this.max,
    required this.step,
    required this.onChanged,
  });

  final String title;
  final int value;
  final String unit;
  final IconData icon;
  final Color color;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      borderRadius: 16,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.15),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  '$value $unit',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          
          // Stepper Controls
          Row(
            children: [
              IconButton(
                onPressed: value > min ? () => onChanged(value - step) : null,
                icon: const Icon(Icons.remove_circle_outline),
                color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                visualDensity: VisualDensity.compact,
              ),
              SizedBox(
                width: 28,
                child: Center(
                  child: Text(
                    '$value',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              IconButton(
                onPressed: value < max ? () => onChanged(value + step) : null,
                icon: const Icon(Icons.add_circle_outline),
                color: isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
