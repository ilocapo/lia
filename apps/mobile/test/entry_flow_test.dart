import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia/app/lia_app.dart';
import 'package:lia_core/lia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Widget _app(SharedPreferences prefs) => ProviderScope(
  overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  child: const LiaApp(),
);

void main() {
  testWidgets('first launch: splash, skip, then language screen', (
    tester,
  ) async {
    final prefs = await _prefs({});
    await tester.pumpWidget(_app(prefs));
    await tester.pump();
    expect(find.text('Bienvenue'), findsOneWidget);

    // A tap skips the animation, the second one starts.
    await tester.tap(find.byType(Scaffold));
    await tester.pump();
    await tester.tap(find.text('Commencer · Get started'));
    await tester.pumpAndSettle();

    expect(prefs.getBool('settings.splashSeen'), isTrue);
    expect(find.text('Français'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('choosing English translates the screen at once', (tester) async {
    final prefs = await _prefs({
      'settings.splashSeen': true,
      'settings.locale': 'fr',
    });
    await tester.pumpWidget(_app(prefs));
    await tester.pumpAndSettle();
    // Language already chosen: the app opens on the value screen.
    expect(find.text('Créer mon compte'), findsOneWidget);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.text('Votre langue'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Your language'), findsOneWidget);
    expect(prefs.getString('settings.locale'), 'en');

    await tester.tap(find.text('Togo'));
    await tester.pumpAndSettle();
    expect(prefs.getString('settings.country'), 'TG');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Create my account'), findsOneWidget);
    expect(find.text('Look around first'), findsOneWidget);
  });

  for (final level in TextSizeLevel.values) {
    testWidgets('value screen fits a 320 px wide phone at ${level.name} text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final prefs = await _prefs({
        'settings.splashSeen': true,
        'settings.locale': 'fr',
        'settings.textSize': level.name,
      });
      await tester.pumpWidget(_app(prefs));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Créer mon compte'), findsOneWidget);
    });
  }
}
