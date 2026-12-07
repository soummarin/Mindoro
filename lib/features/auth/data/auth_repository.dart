import 'package:supabase_flutter/supabase_flutter.dart';

class SignUpResult {
  const SignUpResult({required this.hasActiveSession});

  final bool hasActiveSession;
}

abstract interface class AuthRepository {
  Future<void> signIn({
    required String email,
    required String password,
  });

  Future<SignUpResult> signUp({
    required String email,
    required String password,
  });

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<SignUpResult> signUp({
    required String email,
    required String password,
  }) async {
    final res = await _client.auth.signUp(email: email, password: password);
    return SignUpResult(hasActiveSession: res.session != null);
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}
