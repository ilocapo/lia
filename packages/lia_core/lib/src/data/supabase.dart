import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';

/// Connects to Supabase when the app starts. Without configuration (tests,
/// first run) the app still opens: screens that need data show an error.
Future<void> initSupabase() async {
  if (!LiaEnv.hasSupabase) return;
  await Supabase.initialize(
    url: resolveSupabaseUrl(LiaEnv.supabaseUrl, Uri.base),
    publishableKey: LiaEnv.supabaseKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );
}

final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

/// Id of the signed-in user, or null. Overridden in tests.
final currentUserIdProvider = StreamProvider<String?>((ref) async* {
  if (!LiaEnv.hasSupabase) {
    yield null;
    return;
  }
  final auth = ref.watch(supabaseProvider).auth;
  yield auth.currentUser?.id;
  await for (final state in auth.onAuthStateChange) {
    yield state.session?.user.id;
  }
});
