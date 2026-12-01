import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

import 'package:lia/features/discover/ui/association_screen.dart';

import 'helpers/fakes.dart';

/// Explore, an association's page and "Comment on vérifie", on the examples of
/// the preview (no Supabase): 4 verified associations and 1 awaiting a visit.
void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());
  tearDown(() => backend.dispose());

  const guestPrefs = <String, Object>{
    ...readyPrefs,
    'entry.guest': true,
    'entry.installOffered': true,
  };

  Future<void> settle(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openExplore(WidgetTester tester) async {
    await tester.pumpWidget(await testApp(backend, guestPrefs));
    await settle(tester);
    await tester.tap(find.text('Explorer').last);
    await settle(tester);
  }

  testWidgets('Explore shows the verified associations first', (tester) async {
    await openExplore(tester);
    expect(find.text('4 associations'), findsOneWidget);
    expect(find.text('Orphelinat Les Colombes'), findsOneWidget);
    expect(find.text('Foyer Saint-Joseph'), findsNothing);
    await tester.scrollUntilVisible(
      find.textContaining('démonstration'),
      300,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    expect(find.textContaining('démonstration'), findsOneWidget);
  });

  testWidgets('turning "verified only" off adds the one awaiting a visit', (
    tester,
  ) async {
    await openExplore(tester);
    await tapOn(tester, find.text('Vérifiées sur place uniquement'));
    expect(find.text('5 associations'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Foyer Saint-Joseph'), 200);
    expect(find.textContaining('Visite prévue'), findsWidgets);
  });

  testWidgets('searching for a need finds its association', (tester) async {
    await openExplore(tester);
    await tester.enterText(find.byType(TextField), 'sandales');
    await settle(tester);
    expect(find.text('1 association'), findsOneWidget);
    expect(find.text('Orphelinat Les Colombes'), findsOneWidget);
  });

  testWidgets('a city narrows the list', (tester) async {
    await openExplore(tester);
    // The city chips scroll sideways: bring Cotonou into view first.
    await tester.scrollUntilVisible(
      find.text('Cotonou'),
      100,
      scrollable: find
          .ancestor(
            of: find.text('Tout le Bénin'),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await settle(tester);
    await tapOn(tester, find.text('Cotonou'));
    expect(find.text('2 associations'), findsOneWidget);
    expect(find.text('Centre Sainte-Famille'), findsOneWidget);
    expect(find.text('Orphelinat Les Colombes'), findsNothing);
  });

  testWidgets('nothing found: a way out, then everything is back', (
    tester,
  ) async {
    await openExplore(tester);
    await tester.enterText(find.byType(TextField), 'piano');
    await settle(tester);
    expect(find.text('Rien pour « piano »'), findsOneWidget);
    await tapOn(tester, find.text('Tout le Bénin, sans filtre'));
    expect(find.text('5 associations'), findsOneWidget);
  });

  testWidgets('the page of an association, then how it was verified', (
    tester,
  ) async {
    await openExplore(tester);
    await tapOn(tester, find.text('Orphelinat Les Colombes'));
    expect(find.text('Cahiers grand format'), findsOneWidget);
    expect(find.text('25 / 38'), findsOneWidget);
    expect(find.text('Aider Les Colombes'), findsOneWidget);

    await tapOn(tester, find.textContaining('Visitée et vérifiée le'));
    expect(find.text('Comment on vérifie les associations'), findsOneWidget);
    expect(find.text('La visite sur place'), findsOneWidget);
  });

  testWidgets('the About tab tells the story', (tester) async {
    await openExplore(tester);
    await tapOn(tester, find.text('Orphelinat Les Colombes'));
    await tapOn(tester, find.text('Présentation'));
    expect(find.textContaining('Fondé en 2009'), findsOneWidget);
    expect(find.text('Ce qu\'ils font'), findsOneWidget);
  });

  testWidgets(
    'with a real database, a guest who wants to help is asked for an account',
    (tester) async {
      await tester.pumpWidget(
        await testApp(backend, guestPrefs, null, [
          guestHelpAllowedProvider.overrideWithValue(false),
        ]),
      );
      await settle(tester);
      await tester.tap(find.text('Explorer').last);
      await settle(tester);
      await tapOn(tester, find.text('Orphelinat Les Colombes'));
      await tapOn(tester, find.text('Aider Les Colombes'));
      expect(find.text('Pour aider, créez votre compte'), findsOneWidget);
    },
  );

  testWidgets('in the preview, a guest may try the journey', (tester) async {
    await openExplore(tester);
    await tapOn(tester, find.text('Orphelinat Les Colombes'));
    await tapOn(tester, find.text('Aider Les Colombes'));
    expect(find.text('Comment voulez-vous aider ?'), findsOneWidget);
  });

  testWidgets('an association not visited yet cannot receive help', (
    tester,
  ) async {
    await openExplore(tester);
    await tapOn(tester, find.text('Vérifiées sur place uniquement'));
    await tester.scrollUntilVisible(find.text('Foyer Saint-Joseph'), 200);
    await tapOn(tester, find.text('Foyer Saint-Joseph'));
    expect(find.textContaining('Vérification en cours'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Aider Saint-Joseph'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('a home category opens Explore on that category', (tester) async {
    await tester.pumpWidget(await testApp(backend, guestPrefs));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Hygiène'), 200);
    await tapOn(tester, find.text('Hygiène'));
    expect(find.text('Hygiène  ×'), findsOneWidget);
    expect(find.text('Centre Sainte-Famille'), findsOneWidget);
    expect(find.text('Orphelinat Les Colombes'), findsNothing);
  });

  testWidgets('in English', (tester) async {
    await tester.pumpWidget(
      await testApp(backend, {...guestPrefs, 'settings.locale': 'en'}),
    );
    await settle(tester);
    await tester.tap(find.text('Explore').last);
    await settle(tester);
    expect(find.text('4 associations'), findsOneWidget);
    expect(find.text('Verified on site only'), findsOneWidget);
    expect(AppLocalizations.supportedLocales, contains(const Locale('en')));
  });
}
