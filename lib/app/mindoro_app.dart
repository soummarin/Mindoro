import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/app/main_shell.dart';
import 'package:mindoro/app/theme/app_theme.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/features/auth/presentation/sign_in_screen.dart';
import 'package:mindoro/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mindoro/features/profile/data/models/app_theme_mode.dart';
import 'package:mindoro/features/profile/presentation/user_profile_providers.dart';
import 'package:mindoro/features/splash/presentation/splash_screen.dart';

final _bootstrapProvider = FutureProvider<void>((ref) async {
  await Future<void>.delayed(const Duration(milliseconds: 2200));
});

class MindoroApp extends ConsumerWidget {
  const MindoroApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boot = ref.watch(_bootstrapProvider);
    final auth = ref.watch(authSessionProvider);
    final user = ref.watch(currentUserProvider);

    return boot.when(
      loading: () => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(AppThemeMode.dark),
        home: const SplashScreen(),
      ),
      error: (_, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(AppThemeMode.dark),
        home: const SplashScreen(),
      ),
      data: (_) {
        if (user != null) {
          return _AuthedApp(userId: user.id);
        }
        return auth.when(
          loading: () => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(AppThemeMode.dark),
            home: const SplashScreen(),
          ),
          error: (e, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(AppThemeMode.dark),
            home: const SignInScreen(),
          ),
          data: (_) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(AppThemeMode.dark),
            home: const SignInScreen(),
          ),
        );
      },
    );
  }
}

class _AuthedApp extends ConsumerWidget {
  const _AuthedApp({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileStreamProvider(userId));

    return profileAsync.when(
      loading: () => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(AppThemeMode.dark),
        home: const SplashScreen(),
      ),
      error: (e, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(AppThemeMode.dark),
        home: Scaffold(body: Center(child: Text('Profile error: $e'))),
      ),
      data: (profile) {
        final theme = buildAppTheme(profile?.theme ?? AppThemeMode.dark);
        final Widget home;
        if (profile == null || !profile.onboardingCompleted) {
          home = OnboardingScreen(userId: userId);
        } else {
          home = MainShell(userId: userId);
        }
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: home,
        );
      },
    );
  }
}
