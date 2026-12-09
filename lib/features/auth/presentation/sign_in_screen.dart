import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/core/config/supabase_env.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/features/auth/presentation/sign_up_screen.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).signIn(
            email: _email.text.trim(),
            password: _password.text,
          );
    } on StateError catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _launchDemo() {
    ref.read(demoModeProvider.notifier).state = true;
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Social login coming soon!'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: MindoroColors.darkBgGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Graduation Cap Icon
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: MindoroColors.navySurface,
                          boxShadow: MindoroColors.glowShadow,
                        ),
                        child: const Icon(
                          Icons.school_rounded,
                          size: 48,
                          color: MindoroColors.indigo,
                        ),
                      ).animate()
                       .scale(duration: 600.ms, curve: Curves.easeOutBack)
                       .fadeIn(),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    Text(
                      'Welcome back',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: Colors.white,
                          ),
                    ).animate().slideY(begin: 0.1, end: 0).fadeIn(delay: 100.ms),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      'Continue building your study streak.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: MindoroColors.textSecondary,
                          ),
                    ).animate().slideY(begin: 0.1, end: 0).fadeIn(delay: 200.ms),

                    const SizedBox(height: 24),

                    // Instant Portfolio Demo Mode Banner / CTA
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      borderRadius: 20,
                      color: MindoroColors.indigo.withValues(alpha: 0.10),
                      borderOpacity: 0.35,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: MindoroColors.indigo.withValues(alpha: 0.2),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: MindoroColors.indigoLight,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      SupabaseEnv.isInitialized
                                          ? 'Instant Interactive Demo'
                                          : 'Offline Portfolio Demo Ready',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Explore Pomodoro timer, tasks, analytics & themes without signing up.',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: MindoroColors.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Container(
                            decoration: BoxDecoration(
                              gradient: MindoroColors.accentGradient,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: MindoroColors.purpleGlowShadow,
                            ),
                            child: FilledButton.icon(
                              onPressed: _loading ? null : _launchDemo,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(double.infinity, 48),
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                              label: const Text(
                                'Try Interactive Demo',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.05, end: 0),

                    const SizedBox(height: 24),
                    
                    GlassCard(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Enter email';
                              if (!v.contains('@')) return 'Enter a valid email';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _password,
                            obscureText: _obscurePassword,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                  color: MindoroColors.textSecondary,
                                ),
                                onPressed: () {
                                  setState(() => _obscurePassword = !_obscurePassword);
                                },
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Enter password';
                              return null;
                            },
                          ),
                          
                          if (_error != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: scheme.error.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: scheme.error.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error_outline, color: scheme.error, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: TextStyle(color: scheme.error, fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn().slideY(begin: -0.1),
                          ],
                          
                          const SizedBox(height: 24),
                          
                          Container(
                            decoration: BoxDecoration(
                              gradient: MindoroColors.accentGradient,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: MindoroColors.purpleGlowShadow,
                            ),
                            child: FilledButton(
                              onPressed: _loading ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation(Colors.white),
                                      ),
                                    )
                                  : const Text('Continue', style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05, end: 0),
                    
                    const SizedBox(height: 32),
                    
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'or continue with',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: MindoroColors.textMuted,
                                ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ).animate().fadeIn(delay: 400.ms),
                    
                    const SizedBox(height: 24),
                    
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _showComingSoon,
                            icon: const Icon(Icons.apple, color: Colors.white),
                            label: const Text('Apple', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _showComingSoon,
                            icon: const Icon(Icons.g_mobiledata_rounded, color: Colors.white, size: 28),
                            label: const Text('Google', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 500.ms),
                    
                    const SizedBox(height: 48),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextStyle(color: MindoroColors.textSecondary),
                        ),
                        GestureDetector(
                          onTap: _loading
                              ? null
                              : () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const SignUpScreen(),
                                    ),
                                  );
                                },
                          child: const Text(
                            'Create one',
                            style: TextStyle(
                              color: MindoroColors.indigo,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ).animate().fadeIn(delay: 600.ms),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
