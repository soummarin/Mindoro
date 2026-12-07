import 'package:mindoro/core/config/supabase_local.dart';

/// Supabase — project URL and public **anon** key (client-side).
///
/// Priority: `--dart-define=SUPABASE_URL=...` / `SUPABASE_ANON_KEY=...`,
/// otherwise falls back to [supabase_local.dart].
/// When left unconfigured, Mindoro runs seamlessly in Interactive Demo Mode.
class SupabaseEnv {
  static String get url {
    const fromDefine = String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: '',
    );
    if (fromDefine.isNotEmpty) return fromDefine;
    return kSupabaseUrlFallback;
  }

  static String get anonKey {
    const fromDefine = String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: '',
    );
    if (fromDefine.isNotEmpty) return fromDefine;
    return kSupabaseAnonFallback;
  }

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  /// Tracks whether [Supabase.initialize] succeeded at startup.
  static bool isInitialized = false;
}
