import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mindoro/app/theme/mindoro_colors.dart';
import 'package:mindoro/app/theme/stars_background.dart';
import 'package:mindoro/features/home/presentation/home_screen.dart';
import 'package:mindoro/features/settings/presentation/settings_screen.dart';
import 'package:mindoro/features/tasks/presentation/tasks_screen.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Background Gradient (to handle overscroll / transition areas)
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
            
          // Fluid physics-based page transitions
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.05),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(_currentIndex),
              child: switch (_currentIndex) {
                0 => HomeScreen(userId: widget.userId),
                1 => TasksScreen(userId: widget.userId),
                _ => SettingsScreen(userId: widget.userId),
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildCustomBottomBar(isDark),
    );
  }

  Widget _buildCustomBottomBar(bool isDark) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: isDark 
                    ? MindoroColors.navySurface.withValues(alpha: 0.6)
                    : Colors.white.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDark 
                      ? Colors.white.withValues(alpha: 0.1) 
                      : Colors.black.withValues(alpha: 0.05),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    isSelected: _currentIndex == 0,
                    onTap: () => setState(() => _currentIndex = 0),
                  ),
                  _NavItem(
                    icon: Icons.check_circle_rounded,
                    label: 'Tasks',
                    isSelected: _currentIndex == 1,
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                  _NavItem(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    isSelected: _currentIndex == 2,
                    onTap: () => setState(() => _currentIndex = 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected 
                    ? MindoroColors.purple.withValues(alpha: 0.2)
                    : Colors.transparent,
                boxShadow: isSelected 
                    ? [BoxShadow(color: MindoroColors.purple.withValues(alpha: 0.4), blurRadius: 16)]
                    : null,
              ),
              child: Icon(
                icon,
                color: isSelected 
                    ? MindoroColors.purpleLight
                    : (isDark ? MindoroColors.textSecondary : MindoroColors.textSecondaryLight),
                size: isSelected ? 28 : 24,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: (Theme.of(context).textTheme.labelSmall ?? const TextStyle()).copyWith(
                fontSize: 10,
                letterSpacing: 0,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected 
                    ? MindoroColors.purpleLight
                    : (isDark ? MindoroColors.textMuted : MindoroColors.textMutedLight),
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}
