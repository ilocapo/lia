import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

import 'helpers/fakes.dart';

/// The "offer an object" journey, country by country, on the preview examples
/// (no Supabase): Les Colombes is verified and misses 14 notebooks.
void main() {
  late FakeBackend backend;
  setUp(() => backend = FakeBackend());
  tearDown(() => backend.dispose());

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

  /// Scrolls the step down to [finder], like a person would.
  Future<void> see(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  /// Prices use a narrow no-break space ("7 €"): compare with a plain space.
  Finder price(String text, {bool contains = false}) =>
      find.byWidgetPredicate((w) {
        if (w is! Text) return false;
        final t = (w.data ?? '').replaceAll(RegExp('[\u202f\u00a0]'), ' ');
        return contains ? t.contains(text) : t == text;
      });

  final plus = find.byWidgetPredicate(
    (w) => w is LiaIcon && w.pathData == LiaIconPaths.plus,
  );

  /// A signed-in donor living in [country], on "Comment voulez-vous aider ?".
  Future<void> openHelp(
    WidgetTester tester, {
    String country = 'BJ',
    String locale = 'fr',
  }) async {
    backend.addExistingAccount('ayaba@exemple.com');
    backend.signIn('ayaba@exemple.com');
    await tester.pumpWidget(
      await testApp(backend, {
        'settings.splashSeen': true,
        'settings.locale': locale,
        'settings.country': country,
        'entry.installOffered': true,
      }),
    );
    await settle(tester);
    await tester.tap(find.text(locale == 'en' ? 'Explore' : 'Explorer').last);
    await settle(tester);
    await tapOn(tester, find.text('Orphelinat Les Colombes'));
    await tapOn(
      tester,
      find.text(locale == 'en' ? 'Help Les Colombes' : 'Aider Les Colombes'),
    );
    await tapOn(
      tester,
      find.text(locale == 'en' ? 'Give an object' : 'Offrir un objet'),
    );
  }

  Future<void> addOneNotebook(WidgetTester tester) async {
    await tester.tap(plus.first);
    await settle(tester);
  }

  Future<void> next(WidgetTester tester) =>
      tapOn(tester, find.text('Continuer'));

  Future<void> engageAndSend(WidgetTester tester) async {
    await see(tester, find.textContaining('Je m\'engage'));
    await tapOn(tester, find.textContaining('Je m\'engage'));
    await tapOn(tester, find.text('Envoyer ma proposition'));
  }

  testWidgets('"Comment aider ?" offers the ways to help', (tester) async {
    backend.addExistingAccount('ayaba@exemple.com');
    backend.signIn('ayaba@exemple.com');
    await tester.pumpWidget(
      await testApp(backend, {...readyPrefs, 'entry.installOffered': true}),
    );
    await settle(tester);
    await tester.tap(find.text('Explorer').last);
    await settle(tester);
    await tapOn(tester, find.text('Orphelinat Les Colombes'));
    await tapOn(tester, find.text('Aider Les Colombes'));
    expect(find.text('Comment voulez-vous aider ?'), findsOneWidget);
    expect(find.text('Offrir un objet'), findsOneWidget);
    expect(find.text('Donner de l\'argent'), findsOneWidget);
    expect(find.text('Aider chaque mois'), findsOneWidget);
    expect(find.text('Donner du temps'), findsOneWidget);
    await see(tester, find.text('Aider à plusieurs'));
    expect(find.text('Aider à plusieurs'), findsOneWidget);
  });

  testWidgets('Bénin: relay point, a day, review, sent', (tester) async {
    await openHelp(tester);
    expect(find.text('Que pouvez-vous offrir ?'), findsOneWidget);
    // Nothing chosen: no way forward.
    FilledButton cont() => tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Continuer'),
        matching: find.byType(FilledButton),
      ),
    );
    expect(cont().onPressed, isNull);
    await addOneNotebook(tester);
    expect(find.text('1 article'), findsOneWidget);
    // In Benin the weight is not shown (nothing travels far).
    expect(find.textContaining('≈'), findsNothing);
    await next(tester);

    expect(
      find.text('Comment vos articles vont-ils voyager ?'),
      findsOneWidget,
    );
    expect(find.text('Au point relais Lia de Fidjrossè'), findsOneWidget);
    expect(find.text('Je le remets moi-même'), findsOneWidget);
    expect(find.text('Colis groupé depuis la France'), findsNothing);
    await next(tester);

    expect(find.text('Quand pouvez-vous déposer ?'), findsOneWidget);
    expect(find.text('Le matin, de 9 h à 12 h'), findsOneWidget);
    await tapOn(tester, find.text('L\'après-midi, de 14 h à 18 h'));
    await next(tester);

    expect(find.text('Tout est bon ?'), findsOneWidget);
    expect(find.text('1 cahier'), findsOneWidget);
    await see(tester, find.text('Livré à l\'association chaque jeudi'));
    expect(find.text('Livré à l\'association chaque jeudi'), findsOneWidget);
    expect(find.text('L\'après-midi, de 14 h à 18 h'), findsOneWidget);
    // The commitment must be ticked before sending.
    final send = find.ancestor(
      of: find.text('Envoyer ma proposition'),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(send).onPressed, isNull);
    await engageAndSend(tester);

    expect(find.text('Le lien est fait.'), findsOneWidget);
    expect(find.textContaining('Orphelinat'), findsNothing);
    expect(
      find.textContaining(
        'Les Colombes a bien reçu votre proposition : 1 cahier',
      ),
      findsOneWidget,
    );
    await see(tester, find.text('Vous déposez, on vous remet un code'));
    expect(find.text('Vous déposez, on vous remet un code'), findsOneWidget);
  });

  testWidgets('Bénin: handing it over yourself', (tester) async {
    await openHelp(tester);
    await addOneNotebook(tester);
    await next(tester);
    await tapOn(tester, find.text('Je le remets moi-même'));
    await next(tester);
    expect(find.text('Quand pouvez-vous passer ?'), findsOneWidget);
    await next(tester);
    expect(find.text('Je le remets moi-même'), findsOneWidget);
  });

  testWidgets('France: grouped parcel, departure, drop-off point, cost', (
    tester,
  ) async {
    await openHelp(tester, country: 'FR');
    await addOneNotebook(tester);
    // From abroad the parcel weight is shown (1 notebook weighs 250 g: 1 kg).
    expect(find.text('1 article · ≈ 1 kg'), findsOneWidget);
    await next(tester);

    expect(find.text('Colis groupé depuis la France'), findsOneWidget);
    expect(find.text('Valise solidaire'), findsOneWidget);
    await see(tester, find.text('Je viens au Bénin'));
    expect(find.text('Je viens au Bénin'), findsOneWidget);
    expect(find.text('Au point relais Lia de Fidjrossè'), findsNothing);
    expect(
      find.text(
        'Les frais de transport sont indiqués avant de valider. La valise solidaire est gratuite.',
      ),
      findsOneWidget,
    );
    await next(tester);

    expect(find.text('Choisissez un départ'), findsOneWidget);
    expect(find.textContaining('Colis groupé · '), findsWidgets);
    expect(price('7 € le kilo'), findsWidgets);
    expect(find.text('180 kg encore disponibles'), findsOneWidget);
    await next(tester);

    expect(find.text('Où déposer votre colis ?'), findsOneWidget);
    expect(find.text('Afro Market, 12 rue Myrha'), findsOneWidget);
    await see(tester, find.textContaining('Lyon 7e'));
    expect(find.textContaining('Lyon 7e'), findsOneWidget);
    await see(tester, find.text('Poids estimé'));
    expect(find.text('Poids estimé'), findsOneWidget);
    await see(tester, price('7 €'));
    expect(price('7 €'), findsOneWidget); // 1 kg × 7 €
    // Two more kilos: 21 €.
    await tester.tap(plus.at(0));
    await tester.pump();
    await tester.tap(plus.at(0));
    await settle(tester);
    expect(price('21 €'), findsOneWidget);
    await next(tester);

    expect(find.text('Tout est bon ?'), findsOneWidget);
    await see(tester, price('transport 21 €', contains: true));
    expect(price('transport 21 €', contains: true), findsOneWidget);
    await engageAndSend(tester);
    expect(find.text('Le lien est fait.'), findsOneWidget);
    expect(
      find.textContaining('Vous déposez votre colis avant le'),
      findsOneWidget,
    );
  });

  testWidgets('France: solidarity suitcase, free, meet the traveller', (
    tester,
  ) async {
    await openHelp(tester, country: 'FR');
    await addOneNotebook(tester);
    await next(tester);
    await tapOn(tester, find.text('Valise solidaire'));
    await next(tester);
    expect(find.text('Koffi part à Cotonou'), findsOneWidget);
    expect(find.text('Gratuit'), findsWidgets);
    await next(tester);
    expect(find.text('Rencontrer Koffi D.'), findsOneWidget);
    expect(find.text('Remise à Paris 11e ou à Montreuil'), findsOneWidget);
    expect(find.text('Le voyageur ne demande rien'), findsOneWidget);
    expect(find.text('Poids estimé'), findsNothing);
    await next(tester);
    expect(find.text('Rencontrer Koffi D.'), findsOneWidget);
    expect(find.textContaining('gratuit', findRichText: true), findsNothing);
  });

  testWidgets('France: coming to Benin yourself asks for the dates', (
    tester,
  ) async {
    await openHelp(tester, country: 'FR');
    await addOneNotebook(tester);
    await next(tester);
    await see(tester, find.text('Je viens au Bénin'));
    await tapOn(tester, find.text('Je viens au Bénin'));
    await next(tester);
    expect(find.text('Quand venez-vous au Bénin ?'), findsOneWidget);
    expect(find.text('Arrivée'), findsOneWidget);
    await next(tester);
    expect(find.text('Pendant votre séjour'), findsOneWidget);
  });

  testWidgets('Togo: coach from Lomé at a flat price in F CFA', (tester) async {
    await openHelp(tester, country: 'TG');
    await addOneNotebook(tester);
    await next(tester);
    expect(find.text('Colis par car depuis Lomé'), findsOneWidget);
    await see(tester, find.text('Je viens au Bénin'));
    expect(find.text('Je viens au Bénin'), findsOneWidget);
    expect(find.text('Colis groupé depuis la France'), findsNothing);
    await next(tester);
    expect(find.text('Car du mardi'), findsOneWidget);
    await see(tester, find.text('Car du vendredi'));
    expect(find.text('Car du vendredi'), findsOneWidget);
    expect(price('2 000 F CFA le colis'), findsWidgets);
    await next(tester);
    expect(
      find.textContaining('Gare routière d\'Agbalépédogan'),
      findsOneWidget,
    );
    await see(tester, find.text('Un prix par colis, payé au guichet'));
    expect(find.text('Un prix par colis, payé au guichet'), findsOneWidget);
    expect(find.text('Poids estimé'), findsNothing);
  });

  testWidgets('quantities stop at what is really missing', (tester) async {
    await openHelp(tester);
    for (var i = 0; i < 20; i++) {
      await tester.tap(plus.first);
      await tester.pump();
    }
    await settle(tester);
    expect(find.text('14'), findsOneWidget); // 14 notebooks are missing
    expect(find.text('Il en manque 14'), findsOneWidget);
  });

  testWidgets('something else can be added, then removed', (tester) async {
    await openHelp(tester);
    await tapOn(tester, find.text('+ Proposer autre chose'));
    await tester.enterText(find.byType(TextField), 'une trousse');
    await tapOn(tester, find.text('Ajouter'));
    expect(find.text('une trousse'), findsOneWidget);
    expect(find.text('1 article'), findsOneWidget);
    await tapOn(tester, find.text('Retirer'));
    expect(find.text('une trousse'), findsNothing);
    expect(find.text('0 article'), findsNothing);
  });

  testWidgets('the back button keeps what was typed', (tester) async {
    await openHelp(tester);
    await addOneNotebook(tester);
    await next(tester);
    expect(
      find.text('Comment vos articles vont-ils voyager ?'),
      findsOneWidget,
    );
    await tapOn(tester, find.byTooltip('Retour'));
    expect(find.text('Que pouvez-vous offrir ?'), findsOneWidget);
    expect(find.text('1 article'), findsOneWidget);
  });

  testWidgets('"Modifier" goes back to the step and keeps the rest', (
    tester,
  ) async {
    await openHelp(tester);
    await addOneNotebook(tester);
    await next(tester);
    await next(tester);
    await next(tester);
    expect(find.text('Tout est bon ?'), findsOneWidget);
    await tapOn(tester, find.text('Modifier').first);
    expect(find.text('Que pouvez-vous offrir ?'), findsOneWidget);
    expect(find.text('1 article'), findsOneWidget);
  });

  testWidgets('in English', (tester) async {
    await openHelp(tester, country: 'FR', locale: 'en');
    expect(find.text('What can you give?'), findsOneWidget);
    await tester.tap(plus.first);
    await settle(tester);
    expect(find.text('1 item · ≈ 1 kg'), findsOneWidget);
    await tapOn(tester, find.text('Continue'));
    expect(find.text('How will your items travel?'), findsOneWidget);
    expect(find.text('Grouped parcel from France'), findsOneWidget);
  });
}
