import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/app/mindoro_app.dart';
import 'package:mindoro/core/config/supabase_env.dart';
import 'package:mindoro/core/notifications/notifications_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseEnv.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseEnv.url,
        anonKey: SupabaseEnv.anonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      SupabaseEnv.isInitialized = true;
    } catch (e) {
      debugPrint('Supabase init skipped (fallback to Demo Mode): $e');
      SupabaseEnv.isInitialized = false;
    }
  }

  await NotificationsService.init();

  runApp(
    const ProviderScope(
      child: MindoroApp(),
    ),
  );
}
