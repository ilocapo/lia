import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../features/entry/ui/language_screen.dart';
import '../features/entry/ui/splash_screen.dart';
import '../features/entry/ui/welcome_screen.dart';
import '../features/shell/ui/coming_soon_screen.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Read once: the router must not be rebuilt when a setting changes.
  final settings = ref.read(appSettingsProvider);
  return GoRouter(
    initialLocation: !settings.splashSeen
        ? Routes.splash
        : settings.locale == null
        ? Routes.language
        : Routes.welcome,
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.language, builder: (_, _) => const LanguageScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      for (final path in [
        Routes.guide,
        Routes.signIn,
        Routes.home,
        Routes.associationEntry,
      ])
        GoRoute(
          path: path,
          builder: (_, _) => ComingSoonScreen(path: path),
        ),
    ],
  );
});
