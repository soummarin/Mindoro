import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/app/theme/glass_card.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/app/theme/stars_background.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black),
      ),
      body: Stack(
        children: [
          // Background Gradient
          if (isDark)
            Container(
              decoration: const BoxDecoration(
                gradient: MindoroColors.darkBgGradient,
              ),
            ),
            
          // Stars Background
          if (isDark)
            const Positioned.fill(
              child: StarsBackground(),
            ),
            
          // Content
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Avatar
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: MindoroColors.accentGradient,
                        boxShadow: MindoroColors.purpleGlowShadow,
                      ),
                      child: const Center(
                        child: Icon(Icons.person_rounded, size: 48, color: Colors.white),
                      ),
                    ).animate().scale(curve: Curves.easeOutBack, duration: 500.ms),
                    
                    const SizedBox(height: 24),
                    
                    // Email
                    Text(
                      user?.email ?? 'Unknown user',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.2, end: 0),
                    
                    const SizedBox(height: 8),
                    Text(
                      user?.isDemo == true ? 'Interactive Demo Workspace' : 'Free Plan',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: MindoroColors.indigo,
                            fontWeight: FontWeight.w600,
                          ),
                    ).animate().fadeIn(delay: 300.ms),
                    
                    const SizedBox(height: 48),
                    
                    // Logout Button
                    GlassCard(
                      padding: const EdgeInsets.all(8),
                      borderRadius: 24,
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: MindoroColors.error.withValues(alpha: 0.1),
                          ),
                          child: const Icon(Icons.logout_rounded, color: MindoroColors.error),
                        ),
                        title: const Text('Log out', style: TextStyle(fontWeight: FontWeight.w600, color: MindoroColors.error)),
                        trailing: const Icon(Icons.chevron_right_rounded, color: MindoroColors.error),
                        onTap: () async {
                          final repo = ref.read(authRepositoryProvider);
                          await repo.signOut();
                          if (context.mounted) Navigator.of(context).pop();
                        },
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1, end: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
