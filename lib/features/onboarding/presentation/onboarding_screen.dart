import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/features/pomodoro/data/models/pomodoro_settings.dart';
import 'package:mindoro/features/profile/data/models/app_theme_mode.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _page = 0;
  String? _gender;
  AppThemeMode _theme = AppThemeMode.dark;
  double _focus = 25;
  double _break = 5;
  double _sessions = 4;
  bool _saving = false;

  Future<void> _finish() async {
    setState(() => _saving = true);
    try {
      final profileRepo = ref.read(profileRepositoryProvider);
      final pomodoroRepo = ref.read(pomodoroSettingsRepositoryProvider);
      await profileRepo.updateProfile(
        userId: widget.userId,
        theme: _theme.toDb(),
        includeGender: true,
        gender: _gender,
        onboardingCompleted: true,
      );
      await pomodoroRepo.upsert(
        PomodoroSettings(
          userId: widget.userId,
          focusMinutes: _focus.round(),
          breakMinutes: _break.round(),
          sessionsPerLongBreak: _sessions.round(),
          alarmSound: 'bell',
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: _page > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                onPressed: () => setState(() => _page -= 1),
              )
            : null,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: MindoroColors.darkBgGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom segmented progress bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Row(
                  children: List.generate(3, (index) {
                    final isActive = index <= _page;
                    return Expanded(
                      child: Container(
                        height: 6,
                        margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          color: isActive
                              ? MindoroColors.indigo
                              : MindoroColors.navySurface,
                          boxShadow: isActive ? MindoroColors.glowShadow : null,
                        ),
                      ).animate(target: isActive ? 1 : 0).shimmer(duration: 1000.ms),
                    );
                  }),
                ),
              ),
              
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.05, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: switch (_page) {
                    0 => _GenderStep(
                        key: const ValueKey(0),
                        gender: _gender,
                        onChanged: (g) => setState(() => _gender = g),
                      ),
                    1 => _ThemeStep(
                        key: const ValueKey(1),
                        theme: _theme,
                        onChanged: (t) => setState(() => _theme = t),
                      ),
                    _ => _StudyStep(
                        key: const ValueKey(2),
                        focus: _focus,
                        breakM: _break,
                        sessions: _sessions,
                        onFocus: (v) => setState(() => _focus = v),
                        onBreak: (v) => setState(() => _break = v),
                        onSessions: (v) => setState(() => _sessions = v),
                      ),
                  },
                ),
              ),
              
              // Bottom Navigation
              Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: MindoroColors.accentGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: MindoroColors.purpleGlowShadow,
                  ),
                  child: FilledButton(
                    onPressed: _saving
                        ? null
                        : () async {
                            if (_page < 2) {
                              setState(() => _page += 1);
                            } else {
                              await _finish();
                            }
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : Text(
                            _page < 2 ? 'Continue' : 'Start studying',
                            style: const TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Step 1: Gender ──────────────────────────────────────────────────────────

class _GenderStep extends StatelessWidget {
  const _GenderStep({
    super.key,
    required this.gender,
    required this.onChanged,
  });

  final String? gender;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Text(
          'Tell us about yourself',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
              ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
        const SizedBox(height: 8),
        Text(
          'This helps us personalize your experience.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: MindoroColors.textSecondary,
              ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
        const SizedBox(height: 48),
        
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            _GenderCard(
              emoji: '👩',
              label: 'Female',
              selected: gender == 'female',
              onTap: () => onChanged('female'),
            ),
            _GenderCard(
              emoji: '👨',
              label: 'Male',
              selected: gender == 'male',
              onTap: () => onChanged('male'),
            ),
            _GenderCard(
              emoji: '✨',
              label: 'Non-binary',
              selected: gender == 'non_binary',
              onTap: () => onChanged('non_binary'),
            ),
            _GenderCard(
              emoji: '🤍',
              label: 'Prefer not to say',
              selected: gender == 'prefer_not',
              onTap: () => onChanged('prefer_not'),
            ),
          ],
        ).animate().fadeIn(delay: 300.ms).scale(begin: const Offset(0.95, 0.95)),
      ],
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        color: selected ? MindoroColors.navySurface : null,
        borderOpacity: selected ? 0.8 : 0.12,
        child: Container(
          decoration: BoxDecoration(
            border: selected ? Border.all(color: MindoroColors.indigo.withValues(alpha: 0.5), width: 1.5) : null,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(emoji, style: const TextStyle(fontSize: 40)),
                    const SizedBox(height: 12),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: selected ? Colors.white : MindoroColors.textSecondary,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Positioned(
                  top: 0,
                  right: 0,
                  child: Icon(Icons.check_circle_rounded, color: MindoroColors.indigo, size: 20),
                ).animate().scale(curve: Curves.easeOutBack),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Step 2: Theme ───────────────────────────────────────────────────────────

class _ThemeStep extends StatelessWidget {
  const _ThemeStep({
    super.key,
    required this.theme,
    required this.onChanged,
  });

  final AppThemeMode theme;
  final ValueChanged<AppThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Text(
          'Choose your vibe',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
              ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
        const SizedBox(height: 8),
        Text(
          'You can always change this later in Settings.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: MindoroColors.textSecondary,
              ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
        const SizedBox(height: 32),
        
        _ThemePreviewCard(
          title: 'Midnight',
          themeMode: AppThemeMode.dark,
          bgColor: MindoroColors.navy,
          accentColor: MindoroColors.indigo,
          surfaceColor: MindoroColors.navyCard,
          selected: theme == AppThemeMode.dark,
          onTap: () => onChanged(AppThemeMode.dark),
        ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1),
        
        const SizedBox(height: 16),
        
        _ThemePreviewCard(
          title: 'Daylight',
          themeMode: AppThemeMode.light,
          bgColor: MindoroColors.lightBg,
          accentColor: MindoroColors.indigoMuted,
          surfaceColor: MindoroColors.lightCard,
          selected: theme == AppThemeMode.light,
          onTap: () => onChanged(AppThemeMode.light),
        ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1),
        
        const SizedBox(height: 16),
        
        _ThemePreviewCard(
          title: 'Neon Purple',
          themeMode: AppThemeMode.girly,
          bgColor: MindoroColors.neonBg,
          accentColor: MindoroColors.purple,
          surfaceColor: MindoroColors.neonCard,
          selected: theme == AppThemeMode.girly,
          onTap: () => onChanged(AppThemeMode.girly),
        ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1),
      ],
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.title,
    required this.themeMode,
    required this.bgColor,
    required this.accentColor,
    required this.surfaceColor,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final AppThemeMode themeMode;
  final Color bgColor;
  final Color accentColor;
  final Color surfaceColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        transform: selected ? (Matrix4.identity()..scale(1.02)) : Matrix4.identity(),
        child: GlassCard(
          padding: const EdgeInsets.all(2),
          borderOpacity: selected ? 0.8 : 0.12,
          color: selected ? accentColor.withValues(alpha: 0.1) : null,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: bgColor,
              border: selected ? Border.all(color: accentColor, width: 2) : null,
              boxShadow: selected ? [
                BoxShadow(color: accentColor.withValues(alpha: 0.3), blurRadius: 20)
              ] : null,
            ),
            child: Stack(
              children: [
                // Mini preview UI
                Positioned(
                  right: -20,
                  bottom: -20,
                  child: Container(
                    width: 140,
                    height: 100,
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.all(12),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accentColor.withValues(alpha: 0.2),
                          ),
                          child: Center(
                            child: Icon(Icons.bolt, color: accentColor, size: 20),
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          height: 8,
                          width: 80,
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Label
                Positioned(
                  left: 24,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accentColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          title,
                          style: TextStyle(
                            color: themeMode == AppThemeMode.light ? MindoroColors.textPrimaryLight : Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                if (selected)
                  Positioned(
                    top: 16,
                    right: 16,
                    child: Icon(Icons.check_circle_rounded, color: accentColor),
                  ).animate().scale(curve: Curves.easeOutBack),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Step 3: Study Rhythm ────────────────────────────────────────────────────

class _StudyStep extends StatelessWidget {
  const _StudyStep({
    super.key,
    required this.focus,
    required this.breakM,
    required this.sessions,
    required this.onFocus,
    required this.onBreak,
    required this.onSessions,
  });

  final double focus;
  final double breakM;
  final double sessions;
  final ValueChanged<double> onFocus;
  final ValueChanged<double> onBreak;
  final ValueChanged<double> onSessions;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 16),
        Text(
          'Set your rhythm',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
              ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1, end: 0),
        const SizedBox(height: 8),
        Text(
          'Customizing your flow maximizes productivity.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: MindoroColors.textSecondary,
              ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),
        const SizedBox(height: 48),
        
        _StepperCard(
          title: 'Focus Length',
          value: focus.round(),
          unit: 'min',
          icon: Icons.local_fire_department_rounded,
          color: MindoroColors.error,
          min: 10,
          max: 90,
          step: 5,
          onChanged: (v) => onFocus(v.toDouble()),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
        
        const SizedBox(height: 16),
        
        _StepperCard(
          title: 'Short Break',
          value: breakM.round(),
          unit: 'min',
          icon: Icons.coffee_rounded,
          color: MindoroColors.success,
          min: 3,
          max: 30,
          step: 1,
          onChanged: (v) => onBreak(v.toDouble()),
        ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
        
        const SizedBox(height: 16),
        
        _StepperCard(
          title: 'Sessions before Long Break',
          value: sessions.round(),
          unit: 'rounds',
          icon: Icons.repeat_rounded,
          color: MindoroColors.indigo,
          min: 1,
          max: 10,
          step: 1,
          onChanged: (v) => onSessions(v.toDouble()),
        ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.1),
      ],
    );
  }
}

class _StepperCard extends StatelessWidget {
  const _StepperCard({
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
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.15),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  '$value $unit',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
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
                color: MindoroColors.textSecondary,
                disabledColor: MindoroColors.textSecondary.withValues(alpha: 0.3),
              ),
              SizedBox(
                width: 32,
                child: Center(
                  child: Text(
                    '$value',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: value < max ? () => onChanged(value + step) : null,
                icon: const Icon(Icons.add_circle_outline),
                color: MindoroColors.textSecondary,
                disabledColor: MindoroColors.textSecondary.withValues(alpha: 0.3),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
