import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia/app/entry_redirect.dart';
import 'package:lia/app/entry_state.dart';
import 'package:lia/app/routes.dart';
import 'package:lia/features/install/data/install_environment.dart';
import 'package:lia_core/lia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

void main() {
  group('redirect', () {
    const ready = AppSettings(splashSeen: true, locale: Locale('fr'));
    String? go(
      String location, {
      bool available = true,
      EntryState entry = const EntryState(),
      String? user,
    }) => entryRedirect(
      location: location,
      settings: ready,
      entry: entry,
      userId: AsyncData(user),
      profile: AsyncData(
        user == null
            ? null
            : Profile(
                id: 'u1',
                firstName: 'Ayaba',
                adultConfirmedAt: DateTime(2026),
              ),
      ),
      installAvailable: available,
    );

    test('offered once, before the value screen', () {
      expect(go(Routes.welcome), Routes.install);
      expect(go(Routes.install), isNull);
    });
    test('never offered again after "Plus tard"', () {
      expect(
        go(Routes.welcome, entry: const EntryState(installOffered: true)),
        isNull,
      );
    });
    test('already installed, or not on the web: nothing to show', () {
      expect(go(Routes.welcome, available: false), isNull);
      expect(go(Routes.install, available: false), Routes.welcome);
    });
    test('someone already signed in is not interrupted', () {
      expect(go(Routes.welcome, user: 'u1'), Routes.home);
    });
  });

  group('screen', () {
    late FakeBackend backend;
    setUp(() => backend = FakeBackend());
    tearDown(() => backend.dispose());

    Future<void> open(
      WidgetTester tester,
      InstallEnvironment env, [
      Map<String, Object> prefs = readyPrefs,
    ]) async {
      await tester.pumpWidget(await testApp(backend, prefs, env));
      await tester.pumpAndSettle();
    }

    testWidgets('iPhone and Safari: the three steps, then "Plus tard"', (
      tester,
    ) async {
      await open(tester, FakeInstallEnvironment());
      expect(find.text('Gardez Lia sur votre téléphone'), findsOneWidget);
      expect(
        find.text('Touchez le bouton Partager, en bas de l\'écran.'),
        findsOneWidget,
      );
      expect(
        find.text('Faites défiler, puis touchez « Sur l\'écran d\'accueil ».'),
        findsOneWidget,
      );
      expect(
        find.text('Touchez « Ajouter », en haut à droite.'),
        findsOneWidget,
      );
      expect(find.text('Installer Lia'), findsNothing);

      await tester.tap(find.text('Plus tard'));
      await tester.pumpAndSettle();
      expect(find.text('Créer mon compte'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('entry.installOffered'), isTrue);
    });

    testWidgets('once answered, it never comes back', (tester) async {
      await open(tester, FakeInstallEnvironment(), {
        ...readyPrefs,
        'entry.installOffered': true,
      });
      expect(find.text('Créer mon compte'), findsOneWidget);
      expect(find.text('Gardez Lia sur votre téléphone'), findsNothing);
    });

    testWidgets('already installed (standalone): nothing is shown', (
      tester,
    ) async {
      await open(tester, FakeInstallEnvironment(isStandalone: true));
      expect(find.text('Créer mon compte'), findsOneWidget);
      expect(find.text('Gardez Lia sur votre téléphone'), findsNothing);
    });

    testWidgets('iPhone with another browser: asks to open Safari', (
      tester,
    ) async {
      await open(tester, FakeInstallEnvironment(isIosSafari: false));
      expect(find.textContaining('Ouvrez Lia dans Safari'), findsOneWidget);
      expect(find.text('Plus tard'), findsOneWidget);
    });

    testWidgets('Android with Chrome: the native install button', (
      tester,
    ) async {
      final env = FakeInstallEnvironment(
        platform: InstallPlatform.android,
        canPrompt: true,
      );
      await open(tester, env);
      await tester.tap(find.text('Installer Lia'));
      await tester.pumpAndSettle();
      expect(env.prompts, 1);
      expect(find.text('C\'est fait !'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();
      expect(find.text('Créer mon compte'), findsOneWidget);
    });

    testWidgets('Android without the button: the menu steps', (tester) async {
      await open(
        tester,
        FakeInstallEnvironment(platform: InstallPlatform.android),
      );
      expect(
        find.text('Touchez les trois points du menu, en haut à droite.'),
        findsOneWidget,
      );
    });

    testWidgets('declining the browser dialog keeps the screen', (
      tester,
    ) async {
      final env = FakeInstallEnvironment(
        platform: InstallPlatform.android,
        canPrompt: true,
        accepts: false,
      );
      await open(tester, env);
      await tester.tap(find.text('Installer Lia'));
      await tester.pumpAndSettle();
      expect(find.text('Gardez Lia sur votre téléphone'), findsOneWidget);
      expect(find.text('Plus tard'), findsOneWidget);
    });

    testWidgets('English', (tester) async {
      await open(tester, FakeInstallEnvironment(), {
        'settings.splashSeen': true,
        'settings.locale': 'en',
      });
      expect(find.text('Keep Lia on your phone'), findsOneWidget);
      expect(find.text('Later'), findsOneWidget);
    });

    testWidgets('a small phone draws it without overflow', (tester) async {
      // Test fonts are much wider than Geist: the real "one screen, no
      // scrolling" check is done in a browser (see docs/JOURNAL.md).
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester, FakeInstallEnvironment());
      expect(tester.takeException(), isNull);
      expect(find.text('Plus tard'), findsOneWidget);
    });
  });
}
