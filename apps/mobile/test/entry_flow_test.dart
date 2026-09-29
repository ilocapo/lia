import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());
  tearDown(() => backend.dispose());

  testWidgets('first launch: splash, skip, then language screen', (
    tester,
  ) async {
    await tester.pumpWidget(await testApp(backend));
    await tester.pump();
    expect(find.text('Bienvenue'), findsOneWidget);

    // A tap skips the animation, the second one starts.
    await tester.tap(find.byType(Scaffold));
    await tester.pump();
    await tester.tap(find.text('Commencer · Get started'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('settings.splashSeen'), isTrue);
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('choosing English translates the screen at once', (tester) async {
    await tester.pumpWidget(await testApp(backend, readyPrefs));
    await tester.pumpAndSettle();
    // Language already chosen: the app opens on the value screen.
    expect(find.text('Créer mon compte'), findsOneWidget);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('Votre langue'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Your language'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.locale'), 'en');

    await tester.tap(find.text('Togo'));
    await tester.pumpAndSettle();
    expect(prefs.getString('settings.country'), 'TG');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Create my account'), findsOneWidget);
    expect(find.text('Look around first'), findsOneWidget);
  });

  testWidgets('Fon: announced audio guide, the app stays in French', (
    tester,
  ) async {
    await tester.pumpWidget(
      await testApp(backend, {'settings.splashSeen': true}),
    );
    await tester.pumpAndSettle();
    expect(find.text('Fɔngbè'), findsOneWidget);

    await tester.tap(find.text('Fɔngbè'));
    await tester.pumpAndSettle();
    expect(find.text('Fon is coming soon'), findsOneWidget);

    await tester.tap(find.text('Continue in French, and let me know'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.audioGuide'), 'fon');
    expect(prefs.getString('settings.locale'), 'fr');
    expect(find.textContaining('Guide audio en fon demandé'), findsOneWidget);
  });

  for (final level in TextSizeLevel.values) {
    testWidgets('value screen fits a 320 px wide phone at ${level.name} text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        await testApp(backend, {
          ...readyPrefs,
          'settings.textSize': level.name,
        }),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Créer mon compte'), findsOneWidget);
    });
  }
}
