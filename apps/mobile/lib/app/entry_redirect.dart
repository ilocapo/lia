import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';

import 'entry_state.dart';
import 'routes.dart';

/// Where the entry journey sends someone who opens [location].
/// Returns null to stay. Pure function, tested in test/entry_redirect_test.dart.
///
/// Order: splash (first launch only) → language → (signed in: profile →
/// notifications for new accounts → home or the pending place) / (signed
/// out: entry screens, or everything in guest mode).
String? entryRedirect({
  required String location,
  required AppSettings settings,
  required EntryState entry,
  required AsyncValue<String?> userId,
  required AsyncValue<Profile?> profile,
}) {
  String? stayOr(String target) => location == target ? null : target;

  if (!settings.splashSeen) return stayOr(Routes.splash);
  if (settings.locale == null) {
    return location == Routes.splash ? null : stayOr(Routes.language);
  }

  final signedIn = userId.value != null;
  if (signedIn) {
    // Wait for the profile before deciding.
    final p = profile.value;
    if (p == null || profile.isLoading && !profile.hasValue) return null;
    if (!p.isComplete) return stayOr(Routes.signInProfile);
    if (entry.onboarding && !entry.notificationsAsked) {
      return stayOr(Routes.signInNotifications);
    }
    if (Routes.isSignInJourney(location) ||
        location == Routes.signInProfile ||
        location == Routes.signInNotifications) {
      return entry.pendingRoute ?? Routes.home;
    }
    return null;
  }

  if (Routes.isEntry(location)) {
    // The rest of the sign-in journey needs a session.
    if (location == Routes.signInProfile ||
        location == Routes.signInNotifications) {
      return Routes.welcome;
    }
    return null;
  }
  if (entry.guest && !Routes.needsAccount(location)) return null;
  return Routes.welcome;
}
