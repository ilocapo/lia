// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Lia';

  @override
  String get back => 'Retour';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get retry => 'Réessayer';

  @override
  String get offlineMessage =>
      'Pas de connexion pour l\'instant. Vérifiez votre réseau, puis réessayez.';

  @override
  String get splashGetStarted => 'Commencer · Get started';

  @override
  String get splashSkipHint => 'Touchez l\'écran pour passer';

  @override
  String get languageTitle => 'Votre langue';

  @override
  String get languageSubtitle =>
      'Choose your language · Vous pourrez tout changer plus tard.';

  @override
  String get languageFrenchHint => 'Continuer en français';

  @override
  String get languageEnglishHint => 'Continue in English';

  @override
  String get countryQuestion => 'Où vivez-vous ?';

  @override
  String get countryOther => 'Autre pays';

  @override
  String get textSizeLabel => 'Taille du texte';

  @override
  String get textSizeNormal => 'Normale';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeExtraLarge => 'Très grande';

  @override
  String get welcomeEyebrow => 'Bonne arrivée sur Lia';

  @override
  String get welcomeTitle => 'Les besoins réels, les gestes qui comptent.';

  @override
  String get welcomeBody =>
      'Des orphelinats et des associations du Bénin, visités un par un. Vous voyez ce qui leur manque, vous aidez comme vous pouvez, d\'ici ou de loin.';

  @override
  String get welcomeCreateAccount => 'Créer mon compte';

  @override
  String get welcomeHaveAccount => 'J\'ai déjà un compte';

  @override
  String get welcomeGuest => 'Découvrir sans compte';

  @override
  String get welcomeAssociation => 'Vous êtes une association ?';

  @override
  String get comingSoon => 'Cet écran arrive bientôt.';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabExplore => 'Explorer';

  @override
  String get tabNews => 'Actus';

  @override
  String get tabMe => 'Moi';

  @override
  String get adminTitle => 'Lia · Équipe';

  @override
  String get adminSubtitle =>
      'Le back-office de l\'équipe Lia arrive en phase 9.';
}
