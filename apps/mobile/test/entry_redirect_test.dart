import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia/app/entry_redirect.dart';
import 'package:lia/app/entry_state.dart';
import 'package:lia/app/routes.dart';
import 'package:lia_core/lia_core.dart';

void main() {
  const ready = AppSettings(splashSeen: true, locale: Locale('fr'));
  final complete = Profile(
    id: 'u1',
    firstName: 'Ayaba',
    adultConfirmedAt: DateTime(2026),
  );
  const incomplete = Profile(id: 'u1');

  String? go(
    String location, {
    AppSettings settings = ready,
    EntryState entry = const EntryState(),
    String? user,
    Profile? profile,
  }) => entryRedirect(
    location: location,
    settings: settings,
    entry: entry,
    userId: AsyncData(user),
    profile: AsyncData(profile),
  );

  group('first launch', () {
    test('the splash comes first, only once', () {
      expect(go(Routes.home, settings: const AppSettings()), Routes.splash);
      expect(go(Routes.splash, settings: const AppSettings()), isNull);
    });
    test('then the language', () {
      const noLanguage = AppSettings(splashSeen: true);
      expect(go(Routes.home, settings: noLanguage), Routes.language);
      expect(go(Routes.language, settings: noLanguage), isNull);
    });
  });

  group('signed out', () {
    test('entry screens are open', () {
      for (final r in [
        Routes.welcome,
        Routes.guide,
        Routes.signIn,
        Routes.signInCode,
        Routes.associationJoin,
      ]) {
        expect(go(r), isNull, reason: r);
      }
    });
    test('the app itself leads back to the welcome screen', () {
      expect(go(Routes.home), Routes.welcome);
    });
    test('profile and notification steps need a session', () {
      expect(go(Routes.signInProfile), Routes.welcome);
      expect(go(Routes.signInNotifications), Routes.welcome);
    });
    test('guests look around freely, except where an account is needed', () {
      const guest = EntryState(guest: true);
      expect(go(Routes.home, entry: guest), isNull);
      expect(go(Routes.explore, entry: guest), isNull);
      expect(go(Routes.association('les-colombes'), entry: guest), isNull);
      expect(go(Routes.me, entry: guest), Routes.welcome);
      expect(go(Routes.helpNow, entry: guest), Routes.welcome);
    });
  });

  group('signed in', () {
    test('waits for the profile before deciding', () {
      expect(
        entryRedirect(
          location: Routes.signInCode,
          settings: ready,
          entry: const EntryState(),
          userId: const AsyncData('u1'),
          profile: const AsyncLoading(),
        ),
        isNull,
      );
    });
    test('a new account first introduces itself', () {
      expect(
        go(Routes.home, user: 'u1', profile: incomplete),
        Routes.signInProfile,
      );
      expect(
        go(Routes.signInCode, user: 'u1', profile: incomplete),
        Routes.signInProfile,
      );
    });
    test('then sees the notifications screen once', () {
      const onboarding = EntryState(onboarding: true);
      expect(
        go(
          Routes.signInProfile,
          user: 'u1',
          profile: complete,
          entry: onboarding,
        ),
        Routes.signInNotifications,
      );
      const done = EntryState(onboarding: false, notificationsAsked: true);
      expect(
        go(
          Routes.signInNotifications,
          user: 'u1',
          profile: complete,
          entry: done,
        ),
        Routes.home,
      );
    });
    test('"I already have an account" goes straight home', () {
      expect(go(Routes.signInCode, user: 'u1', profile: complete), Routes.home);
      expect(go(Routes.welcome, user: 'u1', profile: complete), Routes.home);
    });
    test('a guest who signed in to help comes back to that place', () {
      final entry = EntryState(
        pendingRoute: Routes.association('les-colombes'),
      );
      expect(
        go(Routes.signInCode, user: 'u1', profile: complete, entry: entry),
        '/a/les-colombes',
      );
    });
    test('the app stays open', () {
      expect(go(Routes.home, user: 'u1', profile: complete), isNull);
      expect(go(Routes.me, user: 'u1', profile: complete), isNull);
    });
  });
}
