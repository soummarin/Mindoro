import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mindoro/app/providers/repositories_provider.dart';
import 'package:mindoro/core/supabase/supabase_provider.dart';
import 'package:mindoro/features/profile/data/models/user_profile.dart';

final userProfileStreamProvider =
    StreamProvider.autoDispose.family<UserProfile?, String>((ref, userId) {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.watchProfile(userId);
});

final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(currentUserProvider)?.id;
});
