
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/app/theme/stars_background.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: MindoroColors.darkBgGradient,
            ),
          ),
          
          // Floating Particles Background
          const Positioned.fill(
            child: StarsBackground(),
          ),

          // Content
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated Logo
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: MindoroColors.navySurface,
                    boxShadow: MindoroColors.glowShadow,
                  ),
                  child: const Icon(
                    Icons.space_dashboard_rounded,
                    size: 64,
                    color: MindoroColors.indigo,
                  ),
                ).animate()
                 .scale(duration: 800.ms, curve: Curves.easeOutBack)
                 .fadeIn(duration: 600.ms)
                 .shimmer(delay: 1000.ms, duration: 1500.ms),

                const SizedBox(height: 32),

                // Title
                Text(
                  'Mindoro',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                ).animate()
                 .slideY(begin: 0.2, end: 0, duration: 600.ms, delay: 200.ms)
                 .fadeIn(duration: 600.ms, delay: 200.ms),

                const SizedBox(height: 12),

                // Tagline with Staggered Fade
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, word) in ['Focus.', 'Flow.', 'Finish.'].indexed)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          word,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: MindoroColors.indigoLight.withValues(alpha: 0.8),
                              ),
                        ).animate()
                         .fadeIn(duration: 400.ms, delay: (600 + (index * 300)).ms)
                         .slideX(begin: -0.1, end: 0, curve: Curves.easeOut),
                      ),
                  ],
                ),

                const SizedBox(height: 48),

                // Pulsing Loader
                Container(
                  width: 48,
                  height: 48,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: MindoroColors.navyCard,
                    boxShadow: [
                      BoxShadow(
                        color: MindoroColors.indigo.withValues(alpha: 0.2),
                        blurRadius: 16,
                      )
                    ],
                  ),
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation(MindoroColors.indigo),
                  ),
                ).animate()
                 .fadeIn(delay: 1500.ms)
                 .scale(delay: 1500.ms, curve: Curves.easeOutBack),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
