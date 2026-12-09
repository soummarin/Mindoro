import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  bool _obscurePassword = true;
  String? _error;
  double _passwordStrength = 0;

  @override
  void initState() {
    super.initState();
    _password.addListener(_updateStrength);
  }

  @override
  void dispose() {
    _password.removeListener(_updateStrength);
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _updateStrength() {
    final text = _password.text;
    double strength = 0;
    if (text.length >= 6) strength += 0.3;
    if (text.length >= 8) strength += 0.3;
    if (RegExp(r'[A-Z]').hasMatch(text)) strength += 0.2;
    if (RegExp(r'[0-9!@#\$&*~]').hasMatch(text)) strength += 0.2;
    setState(() => _passwordStrength = strength);
  }

  Color get _strengthColor {
    if (_passwordStrength == 0) return Colors.transparent;
    if (_passwordStrength <= 0.3) return MindoroColors.error;
    if (_passwordStrength <= 0.6) return MindoroColors.warning;
    return MindoroColors.success;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ref.read(authRepositoryProvider).signUp(
            email: _email.text.trim(),
            password: _password.text,
          );
      if (!mounted) return;
      if (!res.hasActiveSession) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: MindoroColors.navyCard,
            title: const Text('Check your email'),
            content: Text(
              'A verification email has been sent to ${_email.text.trim()}. '
              'Please confirm your email address before signing in.',
            ),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
      if (mounted) Navigator.of(context).pop();
    } on StateError catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: MindoroColors.darkBgGradient,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Illustration / Icon
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: MindoroColors.navySurface,
                          boxShadow: MindoroColors.glowShadow,
                        ),
                        child: const Icon(
                          Icons.rocket_launch_rounded,
                          size: 48,
                          color: MindoroColors.purpleLight,
                        ),
                      ).animate()
                       .scale(duration: 600.ms, curve: Curves.easeOutBack)
                       .fadeIn(),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    Text(
                      'Start your productivity journey',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                          ),
                    ).animate().slideY(begin: 0.1, end: 0).fadeIn(delay: 100.ms),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      'Join thousands of students who study smarter.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: MindoroColors.textSecondary,
                          ),
                    ).animate().slideY(begin: 0.1, end: 0).fadeIn(delay: 200.ms),
                    
                    const SizedBox(height: 40),
                    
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
                              if (v.length < 6) return 'At least 6 characters';
                              return null;
                            },
                          ),
                          
                          // Password Strength Indicator
                          if (_password.text.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: _passwordStrength,
                                      backgroundColor: MindoroColors.navySurface,
                                      valueColor: AlwaysStoppedAnimation(_strengthColor),
                                      minHeight: 4,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _passwordStrength <= 0.3
                                      ? 'Weak'
                                      : _passwordStrength <= 0.6
                                          ? 'Good'
                                          : 'Strong',
                                  style: TextStyle(
                                    color: _strengthColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ).animate().fadeIn(),
                          ],
                          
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
                                  : const Text('Create account', style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05, end: 0),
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
