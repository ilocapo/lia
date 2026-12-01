import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lia/features/discover/ui/association_screen.dart';

import 'helpers/fakes.dart';

/// The four doors of the value screen, end to end, on a fake backend.
void main() {
  late FakeBackend backend;

  setUp(() {
    backend = FakeBackend();
    // Text-to-speech has no platform in tests.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (_) async => null,
        );
  });
  tearDown(() => backend.dispose());

  Future<void> settle(WidgetTester tester) async {
    // A real phone size (iPhone 14/15).
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  // Scrolls to the element first, like a person would (test fonts are wide).
  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(finder);
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField).last, code);
    await settle(tester);
  }

  testWidgets('Créer mon compte: guide, code, profile, notifications, tour', (
    tester,
  ) async {
    await tester.pumpWidget(await testApp(backend, readyPrefs));
    await settle(tester);

    await tapOn(tester, find.text('Créer mon compte'));
    await settle(tester);
    expect(find.text('Étape 1 sur 5'), findsOneWidget);
    expect(find.text('Lia, c\'est quoi ?'), findsOneWidget);

    await tapOn(tester, find.text('Suivant'));
    await settle(tester);
    expect(find.text('Étape 2 sur 5'), findsOneWidget);

    await tapOn(tester, find.text('Passer'));
    await settle(tester);
    expect(find.text('Créez votre compte'), findsOneWidget);

    // The button is never greyed out: it explains what is missing.
    await tapOn(tester, find.text('Recevoir le code'));
    await settle(tester);
    expect(
      find.text('Entrez votre adresse e-mail pour recevoir le code.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'awa@exemple.com');
    await tapOn(tester, find.text('Recevoir le code'));
    await settle(tester);
    expect(backend.sentCodes, ['awa@exemple.com']);
    expect(find.text('Entrez le code reçu'), findsWidgets);

    await enterCode(tester, '000000');
    expect(find.textContaining('Ce code ne correspond pas'), findsOneWidget);

    await enterCode(tester, FakeBackend.goodCode);
    expect(find.text('Faisons connaissance'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Awa');
    await tapOn(tester, find.text('Continuer'));
    await settle(tester);
    expect(find.textContaining('18 ans et plus'), findsOneWidget);

    await tapOn(tester, find.text("J'ai 18 ans ou plus"));
    await tapOn(tester, find.text('Continuer'));
    await settle(tester);
    expect(find.text('On vous prévient à chaque étape ?'), findsOneWidget);
    // Optional boxes are off by default (GDPR).
    expect(
      tester.widgetList<Switch>(find.byType(Switch)).every((s) => !s.value),
      isTrue,
    );

    await tapOn(tester, find.text('Plus tard'));
    await settle(tester);
    expect(find.text('Bonjour Awa'), findsOneWidget);
    expect(backend.profiles['user-awa@exemple.com']?['first_name'], 'Awa');

    // The guided tour runs on the real home screen.
    expect(find.textContaining('Voici un besoin réel'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tapOn(tester, find.text('Suivant'));
      await settle(tester);
    }
    expect(find.textContaining('Dans « Moi »'), findsOneWidget);
    await tapOn(tester, find.text("C'est compris"));
    await settle(tester);
    expect(find.textContaining('Voici un besoin réel'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets("J'ai déjà un compte: straight home, no guide, no tour", (
    tester,
  ) async {
    backend.addExistingAccount('ayaba@exemple.com');
    await tester.pumpWidget(await testApp(backend, readyPrefs));
    await settle(tester);

    await tapOn(tester, find.text("J'ai déjà un compte"));
    await settle(tester);
    expect(find.text('Content de vous revoir'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ayaba@exemple.com');
    await tapOn(tester, find.text('Recevoir le code'));
    await settle(tester);
    await enterCode(tester, FakeBackend.goodCode);

    expect(find.text('Bonjour Ayaba'), findsOneWidget);
    expect(find.textContaining('Voici un besoin réel'), findsNothing);
    expect(find.text('On vous prévient à chaque étape ?'), findsNothing);
  });

  testWidgets(
    'Découvrir sans compte: the account is asked only to help, then back there',
    (tester) async {
      await tester.pumpWidget(
        await testApp(backend, readyPrefs, null, [
          guestHelpAllowedProvider.overrideWithValue(false),
        ]),
      );
      await settle(tester);

      await tapOn(tester, find.text('Découvrir sans compte'));
      await settle(tester);
      expect(find.text('Vous découvrez Lia sans compte.'), findsOneWidget);
      expect(find.text('14 cahiers pour Les Colombes'), findsOneWidget);

      await tapOn(tester, find.text("J'aide"));
      await settle(tester);
      expect(find.text('Pour aider, créez votre compte'), findsOneWidget);

      await tapOn(tester, find.text('Créer mon compte').last);
      await settle(tester);
      // No guide: the person already looked around.
      expect(find.text('Créez votre compte'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'sena@exemple.com');
      await tapOn(tester, find.text('Recevoir le code'));
      await settle(tester);
      await enterCode(tester, FakeBackend.goodCode);

      await tester.enterText(find.byType(TextField).first, 'Sèna');
      await tapOn(tester, find.text("J'ai 18 ans ou plus"));
      await tapOn(tester, find.text('Continuer'));
      await settle(tester);
      await tapOn(tester, find.text('Activer les notifications'));
      await settle(tester);

      // Back exactly where they wanted to help, without the tour.
      expect(find.text('Orphelinat Les Colombes'), findsOneWidget);
      expect(find.text('Aider Les Colombes'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    },
  );

  testWidgets(
    'Vous êtes une association ? A contact request, then the next steps',
    (tester) async {
      await tester.pumpWidget(await testApp(backend, readyPrefs));
      await settle(tester);

      await tapOn(tester, find.text('Vous êtes une association ?'));
      await settle(tester);
      expect(find.text('Votre association et Lia'), findsOneWidget);

      await tapOn(tester, find.text('Nous voulons rejoindre Lia'));
      await settle(tester);
      await tapOn(tester, find.text('Envoyer ma demande'));
      await settle(tester);
      expect(
        find.text('Nous en avons besoin pour vous rappeler.'),
        findsWidgets,
      );

      // Fields are found by their example text, scrolling to each one.
      Future<void> fill(String hint, String text) async {
        final field = find.widgetWithText(TextField, hint);
        await tester.ensureVisible(field);
        await tester.enterText(field, text);
        await tester.pump();
      }

      await fill('Par exemple : Foyer Saint-Joseph', 'Foyer Test');
      await fill('Par exemple : Porto-Novo, Ouando', 'Bohicon');
      await fill(
        'Par exemple : Père Anselme, responsable',
        'Mme Test, responsable',
      );
      await fill('01 97 12 34 56', '97 12 34');
      await tapOn(tester, find.text('Envoyer ma demande'));
      await settle(tester);
      expect(find.textContaining('Il manque des chiffres'), findsOneWidget);

      await fill('01 97 12 34 56', '01 97 12 34 56');
      await tapOn(tester, find.text('Envoyer ma demande'));
      await settle(tester);
      expect(backend.joinRequests.single['phone'], '+2290197123456');
      expect(find.text('Merci, nous vous rappelons.'), findsOneWidget);
    },
  );
}
