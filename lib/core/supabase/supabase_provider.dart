import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/core/auth/app_user.dart';
import 'package:mindoro/core/config/supabase_env.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Whether the user has activated the built-in offline Interactive Demo Mode.
final demoModeProvider = StateProvider<bool>((ref) => false);

final supabaseProvider = Provider<SupabaseClient?>((ref) {
  if (!SupabaseEnv.isInitialized) return null;
  return Supabase.instance.client;
});

final authSessionProvider = StreamProvider<Session?>((ref) {
  final client = ref.watch(supabaseProvider);
  if (client == null) {
    return Stream<Session?>.value(null);
  }
  return client.auth.onAuthStateChange.map((event) => event.session);
});

/// Unified authenticated user supporting both live Supabase Auth and Demo Mode.
final currentUserProvider = Provider<AppUser?>((ref) {
  final isDemo = ref.watch(demoModeProvider);
  if (isDemo) {
    return const AppUser(
      id: 'demo-user',
      email: 'demo@mindoro.app',
      isDemo: true,
    );
  }
  final session = ref.watch(authSessionProvider).valueOrNull;
  final user = session?.user;
  if (user == null) return null;
  return AppUser(id: user.id, email: user.email, isDemo: false);
});
