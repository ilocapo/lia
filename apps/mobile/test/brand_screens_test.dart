import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia/features/give/ui/link_done_screen.dart';
import 'package:lia_core/lia_core.dart';

Widget _app(Widget home, {ThemeData? theme}) => MaterialApp(
  theme: theme ?? LiaTheme.light(),
  locale: const Locale('fr'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: home,
);

void main() {
  testWidgets('"Le lien est fait" thanks, lists the steps and follows', (
    tester,
  ) async {
    var followed = false;
    await tester.pumpWidget(
      _app(
        LinkDoneScreen(
          name: 'Aïssatou',
          detail: 'Votre colis part de Paris le 12 janvier.',
          steps: const [
            LinkStep(
              title: 'Proposition envoyée',
              detail: 'Prévenu',
              done: true,
            ),
            LinkStep(title: 'Départ vers le Bénin', detail: '12 janvier'),
          ],
          onFollow: () => followed = true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    expect(find.text('Le lien est fait.'), findsOneWidget);
    expect(
      find.text('Merci, Aïssatou. Votre colis part de Paris le 12 janvier.'),
      findsOneWidget,
    );
    expect(find.text('Proposition envoyée'), findsOneWidget);
    await tester.tap(find.text('Suivre mon colis'));
    expect(followed, isTrue);
  });

  testWidgets('the brand icons and tiles draw in both themes', (tester) async {
    for (final theme in [LiaTheme.light(), LiaTheme.dark()]) {
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Wrap(
              children: [
                for (final p in [
                  LiaBrandIcons.offrir,
                  LiaBrandIcons.donner,
                  LiaBrandIcons.parrainer,
                  LiaBrandIcons.collecte,
                  LiaBrandIcons.accueil,
                  LiaBrandIcons.explorer,
                  LiaBrandIcons.moi,
                  LiaBrandIcons.lienFait,
                  LiaBrandIcons.notifications,
                  LiaBrandIcons.departs,
                  LiaBrandIcons.messages,
                  LiaBrandIcons.verifiee,
                ])
                  LiaIconTile(p),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      expect(find.byType(LiaIconTile), findsNWidgets(12));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the logo and the motif draw', (tester) async {
    await tester.pumpWidget(
      _app(
        const Scaffold(
          body: LiaMotif(
            strength: MotifStrength.present,
            child: Center(child: LiaLogo(width: 200)),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(LiaLogo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
