import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_settings.dart';
import '../models/profile.dart';
import '../theme/lia_text.dart';
import 'supabase.dart';

/// Reads and updates the signed-in user's profile.
abstract class ProfileRepository {
  Future<Profile?> fetch(String userId);

  Future<void> update(String userId, Map<String, Object?> fields);

  /// Copies the device settings (language, country, text size) to the profile.
  Future<void> syncSettings(String userId, AppSettings settings) =>
      update(userId, {
        'language': settings.locale?.languageCode ?? 'fr',
        'country_code': settings.country.code,
        'text_size': switch (settings.textSize) {
          TextSizeLevel.normal => 'normal',
          TextSizeLevel.large => 'large',
          TextSizeLevel.extraLarge => 'extra_large',
        },
      });
}

class SupabaseProfileRepository extends ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Profile?> fetch(String userId) async {
    final row = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return row == null ? null : Profile.fromJson(row);
  }

  @override
  Future<void> update(String userId, Map<String, Object?> fields) async {
    await _client.from('profiles').update(fields).eq('id', userId);
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseProvider)),
);

/// The signed-in user's profile (null when signed out).
final profileProvider = AsyncNotifierProvider<ProfileNotifier, Profile?>(
  ProfileNotifier.new,
);

class ProfileNotifier extends AsyncNotifier<Profile?> {
  @override
  Future<Profile?> build() async {
    final userId = await ref.watch(currentUserIdProvider.future);
    if (userId == null) return null;
    return ref.read(profileRepositoryProvider).fetch(userId);
  }

  /// Saves fields, then reloads the profile.
  Future<void> save(Map<String, Object?> fields) async {
    final current = state.value;
    if (current == null) return;
    await ref.read(profileRepositoryProvider).update(current.id, fields);
    state = AsyncData(
      await ref.read(profileRepositoryProvider).fetch(current.id),
    );
  }
}
