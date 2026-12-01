import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../features/association/ui/association_entry_screen.dart';
import '../features/association/ui/association_join_screen.dart';
import '../features/auth/ui/code_screen.dart';
import '../features/auth/ui/notifications_permission_screen.dart';
import '../features/auth/ui/profile_setup_screen.dart';
import '../features/auth/ui/sign_in_screen.dart';
import '../features/entry/ui/guide_screen.dart';
import '../features/entry/ui/language_screen.dart';
import '../features/entry/ui/splash_screen.dart';
import '../features/entry/ui/welcome_screen.dart';
import '../features/discover/ui/association_screen.dart';
import '../features/discover/ui/explorer_screen.dart';
import '../features/discover/ui/trust_screen.dart';
import '../features/give/ui/link_done_screen.dart';
import '../features/home/ui/home_screen.dart';
import '../features/install/data/install_environment.dart';
import '../features/install/ui/install_screen.dart';
import '../features/shell/ui/coming_soon_screen.dart';
import '../features/shell/ui/home_shell.dart';
import 'entry_redirect.dart';
import 'entry_state.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run the redirect whenever the session, the profile or the entry state change.
  final refresh = ValueNotifier(0);
  void bump(Object? _, Object? _) => refresh.value++;
  ref.listen(currentUserIdProvider, bump);
  ref.listen(profileProvider, bump);
  ref.listen(entryStateProvider, bump);
  ref.listen(appSettingsProvider.select((s) => (s.splashSeen, s.locale)), bump);
  ref.onDispose(refresh.dispose);

  GoRoute soon(String path) => GoRoute(
    path: path,
    builder: (_, s) => ComingSoonScreen(path: s.uri.path),
  );

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: refresh,
    redirect: (context, state) {
      final target = entryRedirect(
        location: state.matchedLocation,
        settings: ref.read(appSettingsProvider),
        entry: ref.read(entryStateProvider),
        userId: ref.read(currentUserIdProvider),
        profile: ref.read(profileProvider),
        installAvailable: ref.read(installEnvironmentProvider).canOffer,
      );
      return target;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.language, builder: (_, _) => const LanguageScreen()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: Routes.guide, builder: (_, _) => const GuideScreen()),
      GoRoute(path: Routes.install, builder: (_, _) => const InstallScreen()),
      GoRoute(
        path: Routes.signIn,
        builder: (_, _) => const SignInScreen(),
        routes: [
          GoRoute(path: 'code', builder: (_, _) => const CodeScreen()),
          GoRoute(
            path: 'profile',
            builder: (_, _) => const ProfileSetupScreen(),
          ),
          GoRoute(
            path: 'notifications',
            builder: (_, _) => const NotificationsPermissionScreen(),
          ),
        ],
      ),
      GoRoute(
        path: Routes.associationEntry,
        builder: (_, _) => const AssociationEntryScreen(),
        routes: [
          GoRoute(
            path: 'join',
            builder: (_, _) => const AssociationJoinScreen(),
            routes: [
              GoRoute(
                path: 'sent',
                builder: (_, _) => const AssociationJoinSentScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'activate',
            builder: (_, s) => ComingSoonScreen(path: s.uri.path),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.explore,
                builder: (_, s) => ExplorerScreen(
                  initialCategory: s.uri.queryParameters['category'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(routes: [soon(Routes.news)]),
          StatefulShellBranch(routes: [soon(Routes.me)]),
        ],
      ),
      soon(Routes.helpNow),
      soon(Routes.messages),
      soon(Routes.notifications),
      GoRoute(
        path: '/a/:slug',
        builder: (_, s) => AssociationScreen(slug: s.pathParameters['slug']!),
        routes: [
          GoRoute(
            path: 'help',
            builder: (_, s) => ComingSoonScreen(path: s.uri.path),
          ),
          GoRoute(
            path: 'give/done',
            // The real flow arrives in step 4b; until then the preview shows an
            // example, and a real project shows the placeholder.
            builder: (context, s) {
              if (LiaEnv.hasSupabase) return ComingSoonScreen(path: s.uri.path);
              final l = AppLocalizations.of(context);
              return LinkDoneScreen(
                name: 'Aïssatou',
                detail: 'Votre colis part de Paris le 12 janvier.',
                steps: [
                  LinkStep(
                    title: l.linkStepSent,
                    detail: "L'association est prévenue",
                    done: true,
                  ),
                  LinkStep(
                    title: l.linkStepDrop,
                    detail: 'Avant le 10 janvier',
                  ),
                  LinkStep(title: l.linkStepDepart, detail: '12 janvier'),
                  LinkStep(
                    title: l.linkStepDelivered,
                    detail: 'Vous serez prévenue',
                  ),
                ],
                onFollow: () => context.go(Routes.home),
              );
            },
          ),
        ],
      ),
      GoRoute(path: Routes.trust, builder: (_, _) => const TrustScreen()),
      soon(Routes.legalTerms),
      soon(Routes.legalPrivacy),
    ],
  );
  // The place where a guest wanted to help (pendingRoute) is kept until
  // sign-out or the next request: a refresh re-runs the redirect from the
  // last navigated address, and must keep landing on the same page.
  ref.onDispose(router.dispose);
  return router;
});
