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
  String get optional => 'facultatif';

  @override
  String get offlineMessage =>
      'Pas de connexion pour l\'instant. Vérifiez votre réseau, puis réessayez.';

  @override
  String get genericError => 'Ça n\'a pas marché. Réessayez dans un instant.';

  @override
  String get comingSoon => 'Cet écran arrive bientôt.';

  @override
  String get brandTagline => 'Chaque geste compte, à votre rythme.';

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
  String get languageFonHint => 'Bientôt : Lia vous guide à voix haute en fon';

  @override
  String get soonBadge => 'Bientôt';

  @override
  String get fonSheetTitle => 'Le fon arrive bientôt';

  @override
  String get fonSheetBody =>
      'Nous préparons un assistant qui lira chaque écran à voix haute en fon, pour celles et ceux qui préfèrent écouter plutôt que lire. En attendant, l\'app s\'affiche en français.';

  @override
  String get fonSheetYes => 'Continuer en français, et me prévenir';

  @override
  String get fonSheetNo => 'Fermer';

  @override
  String get fonChosen =>
      'Guide audio en fon demandé. Nous vous préviendrons dès qu\'il sera prêt ; en attendant, l\'app est en français.';

  @override
  String get countryQuestion => 'Où vivez-vous ?';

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
  String get welcomeAssociation => 'Vous êtes une association ?';

  @override
  String get installTitle => 'Gardez Lia sur votre téléphone';

  @override
  String get installBody =>
      'Ajoutez Lia à votre écran d\'accueil : vous la retrouvez en un geste, comme une application. Rien à télécharger dans un magasin.';

  @override
  String get installButton => 'Installer Lia';

  @override
  String get installLater => 'Plus tard';

  @override
  String get installIosSafari =>
      'Sur iPhone, cela se fait depuis Safari. Ouvrez Lia dans Safari pour continuer.';

  @override
  String get installIosStep1 =>
      'Touchez le bouton Partager, en bas de l\'écran.';

  @override
  String get installIosStep2 =>
      'Faites défiler, puis touchez « Sur l\'écran d\'accueil ».';

  @override
  String get installIosStep3 => 'Touchez « Ajouter », en haut à droite.';

  @override
  String get installAndroidStep1 =>
      'Touchez les trois points du menu, en haut à droite.';

  @override
  String get installAndroidStep2 =>
      'Touchez « Installer l\'application » ou « Ajouter à l\'écran d\'accueil ».';

  @override
  String get installOtherBody =>
      'Dans le menu de votre navigateur, choisissez « Installer Lia » ou « Ajouter à l\'écran d\'accueil ».';

  @override
  String get installDoneTitle => 'C\'est fait !';

  @override
  String get installDoneBody =>
      'Lia est sur votre écran d\'accueil. Ouvrez-la à partir de là, quand vous voulez.';

  @override
  String installStepNumber(int number) {
    return 'Étape $number';
  }

  @override
  String get demoNote =>
      'Version de démonstration : les associations et les besoins affichés sont des exemples.';

  @override
  String get exploreTitle => 'Explorer';

  @override
  String get exploreSearchHint => 'Un besoin, une ville…';

  @override
  String get exploreSearchClear => 'Effacer la recherche';

  @override
  String get exploreAllCities => 'Tout le Bénin';

  @override
  String get exploreVerifiedOnly => 'Vérifiées sur place uniquement';

  @override
  String exploreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count associations',
      one: '1 association',
    );
    return '$_temp0';
  }

  @override
  String get verifiedBadge => 'Vérifiée';

  @override
  String get visitPlanned => 'Visite prévue';

  @override
  String exploreEmptyTitle(String query) {
    return 'Rien pour « $query »';
  }

  @override
  String get exploreEmptyFilters => 'ces filtres';

  @override
  String get exploreEmptyBody =>
      'Aucune association vérifiée ne demande cela pour le moment. Élargissez la recherche, ou revenez bientôt : les besoins changent chaque semaine.';

  @override
  String get exploreWiden => 'Tout le Bénin, sans filtre';

  @override
  String get exploreErrorTitle => 'La connexion ne passe pas';

  @override
  String get exploreErrorBody =>
      'Les associations n\'ont pas pu s\'afficher. Vos filtres sont gardés, on réessaie quand vous voulez.';

  @override
  String get orgTabNeeds => 'Besoins';

  @override
  String get orgTabAbout => 'Présentation';

  @override
  String orgHosts(String who) {
    return 'accueille $who';
  }

  @override
  String orgVerifiedOn(String date) {
    return 'Visitée et vérifiée le $date';
  }

  @override
  String get orgVerifiedHow =>
      'Notre équipe est allée sur place. Comment on vérifie';

  @override
  String get orgPending =>
      'Vérification en cours : notre équipe passe bientôt. En attendant, les dons ne sont pas encore possibles.';

  @override
  String orgHelp(String short) {
    return 'Aider $short';
  }

  @override
  String orgNeedsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count besoins',
      one: '1 besoin',
    );
    return '$_temp0';
  }

  @override
  String get orgUrgent => 'Prioritaire';

  @override
  String orgReceived(int have, int want) {
    return '$have sur $want reçus';
  }

  @override
  String get orgHostsLabel => 'Accueille';

  @override
  String get orgSince => 'Depuis';

  @override
  String get orgTeam => 'Équipe';

  @override
  String get orgLead => 'Responsable';

  @override
  String get orgDoes => 'Ce qu\'ils font';

  @override
  String get orgNoNeeds =>
      'Pas de besoin publié pour le moment. Revenez bientôt.';

  @override
  String get orgNotFound =>
      'Cette association n\'existe pas ou n\'est plus visible.';

  @override
  String get orgBack => 'Retour à l\'exploration';

  @override
  String get linkDoneTitle => 'Le lien est fait.';

  @override
  String linkDoneBody(String name, String detail) {
    return 'Merci, $name. $detail';
  }

  @override
  String linkDoneBodyAnon(String detail) {
    return 'Merci. $detail';
  }

  @override
  String get linkFollow => 'Suivre mon colis';

  @override
  String get linkStepSent => 'Proposition envoyée';

  @override
  String get linkStepDrop => 'Dépôt au point relais';

  @override
  String get linkStepDepart => 'Départ vers le Bénin';

  @override
  String get linkStepDelivered => 'Remis à l\'association';

  @override
  String helpContext(String org) {
    return 'Pour $org';
  }

  @override
  String get helpTitle => 'Comment voulez-vous aider ?';

  @override
  String get helpSub => 'Chaque geste compte autant.';

  @override
  String get helpObjectTitle => 'Offrir un objet';

  @override
  String get helpObjectBody =>
      'Cahiers, vêtements, matériel : ce qui manque vraiment, neuf ou en très bon état.';

  @override
  String get helpMoneyTitle => 'Donner de l\'argent';

  @override
  String get helpMoneyBody =>
      'L\'association achète exactement ce qu\'il faut, et vous envoie la facture et une photo.';

  @override
  String get helpMonthlyTitle => 'Aider chaque mois';

  @override
  String get helpMonthlyBody => 'Scolarité, colis mensuel, soutien';

  @override
  String get helpTimeTitle => 'Donner du temps';

  @override
  String get helpTimeBody => 'À distance ou sur place';

  @override
  String get helpGroupTitle => 'Aider à plusieurs';

  @override
  String get helpGroupBody =>
      'Lancez une collecte avec votre famille, vos amis ou vos collègues';

  @override
  String get giveStepWhat => 'Quoi';

  @override
  String get giveStepHow => 'Comment';

  @override
  String get giveStepWhen => 'Quand';

  @override
  String get giveStepDeparture => 'Départ';

  @override
  String get giveStepReview => 'Vérifier';

  @override
  String giveStepOf(int n, int total) {
    return 'Étape $n sur $total';
  }

  @override
  String get giveWhatTitle => 'Que pouvez-vous offrir ?';

  @override
  String giveMissing(int count) {
    return 'Il en manque $count';
  }

  @override
  String get giveLess => 'Un de moins';

  @override
  String get giveMore => 'Un de plus';

  @override
  String get giveOther => '+ Proposer autre chose';

  @override
  String get giveOtherTitle => 'Que souhaitez-vous offrir d\'autre ?';

  @override
  String get giveOtherHint => 'Ex. : une trousse';

  @override
  String get giveAdd => 'Ajouter';

  @override
  String get giveRemove => 'Retirer';

  @override
  String get giveCondition => 'État des articles';

  @override
  String get giveNew => 'Neufs';

  @override
  String get giveGood => 'Très bon état';

  @override
  String giveItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String giveKgApprox(int kg) {
    return '≈ $kg kg';
  }

  @override
  String get giveHowTitle => 'Comment vos articles vont-ils voyager ?';

  @override
  String get modeRelayTitle => 'Au point relais Lia de Fidjrossè';

  @override
  String get modeRelayBody =>
      'Ouvert du lundi au samedi, de 9 h à 18 h. Notre équipe livre l\'association chaque jeudi.';

  @override
  String get modeInPersonTitle => 'Je le remets moi-même';

  @override
  String get modeInPersonBody =>
      'À l\'association, sur un rendez-vous fixé avec la responsable.';

  @override
  String get modeGroupedTitle => 'Colis groupé depuis la France';

  @override
  String get modeGroupedBody =>
      'Vous déposez votre colis dans un point partenaire (Paris, Lyon, Marseille, Bruxelles). Il part en avion avec les autres, une fois par mois.';

  @override
  String get modeSuitcaseTitle => 'Valise solidaire';

  @override
  String get modeSuitcaseBody =>
      'Un voyageur qui part au Bénin emporte vos articles dans ses kilos libres. Gratuit.';

  @override
  String get modeCoachTitle => 'Colis par car depuis Lomé';

  @override
  String get modeCoachBody =>
      'Vous déposez à la gare routière d\'Agbalépédogan. Arrivée le lendemain au relais de Cotonou.';

  @override
  String get modeTripTitle => 'Je viens au Bénin';

  @override
  String get modeTripBody =>
      'Vous remettez vous-même vos articles pendant votre séjour, sur rendez-vous.';

  @override
  String get giveHowTip =>
      'Les frais de transport sont indiqués avant de valider. La valise solidaire est gratuite.';

  @override
  String get giveDepartureTitle => 'Choisissez un départ';

  @override
  String get giveDepSubGrouped =>
      'Un départ par mois en avion, et un conteneur par trimestre pour les gros volumes.';

  @override
  String get giveDepSubSuitcase =>
      'Des voyageurs qui partent au Bénin et offrent leurs kilos libres.';

  @override
  String get giveDepSubCoach => 'Le car part deux fois par semaine de Lomé.';

  @override
  String get giveDeposit => 'Dépôt';

  @override
  String get giveDeparture => 'Départ';

  @override
  String get giveArrival => 'Arrivée';

  @override
  String giveDepositBefore(String date) {
    return 'Dépôt avant le $date';
  }

  @override
  String get giveFree => 'Gratuit';

  @override
  String givePerKg(String price) {
    return '$price le kilo';
  }

  @override
  String givePerParcel(String price) {
    return '$price le colis';
  }

  @override
  String get giveDropTitle => 'Où déposer votre colis ?';

  @override
  String giveDropSub(String date) {
    return 'À déposer avant le $date.';
  }

  @override
  String giveMeetTitle(String who) {
    return 'Rencontrer $who';
  }

  @override
  String giveMeetSub(String route, String date, String who, String deadline) {
    return '$route · $date. $who vous écrira pour fixer un rendez-vous avant le $deadline.';
  }

  @override
  String get giveMeetNote => 'Lieu exact convenu par message';

  @override
  String get giveWeight => 'Poids estimé';

  @override
  String get giveWeightSub => 'Calculé d\'après vos articles, modifiable';

  @override
  String get giveLessKg => 'Moins';

  @override
  String get giveMoreKg => 'Plus';

  @override
  String get giveTransport => 'Participation au transport';

  @override
  String get giveTransportFree => 'Le voyageur ne demande rien';

  @override
  String get giveTransportFlat => 'Un prix par colis, payé au guichet';

  @override
  String giveTransportKg(int kg, String price) {
    return '$kg kg × $price, payée au dépôt par carte ou en espèces';
  }

  @override
  String get giveToPrepare => 'À préparer';

  @override
  String get giveTodo1 => 'Un carton ou un sac bien fermé, 20 kg au maximum';

  @override
  String get giveTodo2 =>
      'Le code écrit sur le carton : nous vous le donnons à la fin';

  @override
  String get giveTodo3 =>
      'Pas de liquides, de médicaments, de piles ni de nourriture';

  @override
  String get giveTripTitle => 'Quand venez-vous au Bénin ?';

  @override
  String get giveTripSub =>
      'L\'association vous proposera un rendez-vous pendant votre séjour.';

  @override
  String get giveArrivalDate => 'Arrivée';

  @override
  String get giveDepartureDate => 'Départ';

  @override
  String get giveTripTip =>
      'Pendant les fêtes, pensez à prévenir tôt : beaucoup de familles viennent en décembre.';

  @override
  String get giveWhenDropTitle => 'Quand pouvez-vous déposer ?';

  @override
  String get giveWhenVisitTitle => 'Quand pouvez-vous passer ?';

  @override
  String get giveWhenRelaySub => 'Point relais de Fidjrossè';

  @override
  String get giveWhenVisitSub =>
      'À l\'association. La responsable confirme sous 24 h.';

  @override
  String get giveDay => 'Jour';

  @override
  String get giveMoment => 'Moment';

  @override
  String get giveMorning => 'Le matin, de 9 h à 12 h';

  @override
  String get giveMorningSub => 'L\'équipe est là tout le temps';

  @override
  String get giveAfternoon => 'L\'après-midi, de 14 h à 18 h';

  @override
  String get giveAfternoonSub => 'Un peu plus de monde en fin de journée';

  @override
  String get giveReminderTip => 'Nous vous envoyons un rappel la veille.';

  @override
  String get giveToday => 'Auj.';

  @override
  String get giveReviewTitle => 'Tout est bon ?';

  @override
  String get giveRowWhat => 'Quoi';

  @override
  String get giveRowHow => 'Comment';

  @override
  String get giveRowWhen => 'Quand';

  @override
  String get giveRowDrop => 'Dépôt';

  @override
  String get giveEdit => 'Modifier';

  @override
  String get giveDuringStay => 'Pendant votre séjour';

  @override
  String giveStayDates(String from, String to) {
    return 'Du $from au $to';
  }

  @override
  String get giveDeliveredThursday => 'Livré à l\'association chaque jeudi';

  @override
  String giveTransportSummary(String cost) {
    return 'transport $cost';
  }

  @override
  String get giveCommitDrop =>
      'Je m\'engage à déposer ces articles à temps pour le départ choisi. Si j\'ai un empêchement, je préviens l\'association.';

  @override
  String get giveCommitCome =>
      'Je m\'engage à apporter ces articles au lieu et au moment choisis. Si j\'ai un empêchement, je préviens l\'association.';

  @override
  String get giveSend => 'Envoyer ma proposition';

  @override
  String get giveSendError =>
      'Votre proposition n\'a pas pu partir et rien n\'a été enregistré. Voulez-vous réessayer ?';

  @override
  String giveDoneDetail(String org, String what) {
    return '$org a bien reçu votre proposition : $what. La responsable vous répond sous 24 h.';
  }

  @override
  String get giveDoneStepConfirm => 'L\'association confirme votre proposition';

  @override
  String get giveDoneStepDropLocal => 'Vous déposez, on vous remet un code';

  @override
  String giveDoneStepDropAbroad(String date) {
    return 'Vous déposez votre colis avant le $date';
  }

  @override
  String get giveDoneStepPhoto => 'Vous recevez la photo à l\'arrivée';

  @override
  String get giveNoItems => 'Aucun article';

  @override
  String get trustTitle => 'Comment on vérifie les associations';

  @override
  String get trustSub =>
      'Aucune association n\'apparaît sur Lia sans être passée par ces quatre étapes.';

  @override
  String get trustStep1Title => 'Le dossier';

  @override
  String get trustStep1Body =>
      'Agrément du ministère des Affaires sociales ou récépissé de déclaration, pièce d\'identité du responsable.';

  @override
  String get trustStep2Title => 'L\'appel';

  @override
  String get trustStep2Body =>
      'Un membre de notre équipe appelle la responsable et une personne du quartier qui la connaît.';

  @override
  String get trustStep3Title => 'La visite sur place';

  @override
  String get trustStep3Body =>
      'Nous visitons les lieux, rencontrons l\'équipe et vérifions chaque besoin publié.';

  @override
  String get trustStep4Title => 'Le suivi';

  @override
  String get trustStep4Body =>
      'Les besoins sont revus chaque mois. Chaque don d\'argent doit être justifié par une facture sous 7 jours.';

  @override
  String get trustTip =>
      'Si une association ne respecte pas ces règles, elle est suspendue et les donateurs concernés sont prévenus.';

  @override
  String guideStep(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get guideSkip => 'Passer';

  @override
  String get guideNext => 'Suivant';

  @override
  String get guidePrevious => 'Étape précédente';

  @override
  String get guideListen => 'Écouter cette étape';

  @override
  String get guideStopListening => 'Arrêter la lecture';

  @override
  String get guide1Title => 'Lia, c\'est quoi ?';

  @override
  String get guide1Body =>
      'Lia vous met en relation avec des orphelinats et des associations du Bénin. Notre équipe les a tous visités.';

  @override
  String get guide2Title => 'Choisissez un besoin';

  @override
  String get guide2Body =>
      'Chaque association dit exactement ce qui lui manque, et combien. Le fil montre ce qui est déjà arrivé. Touchez « J\'aide » pour proposer.';

  @override
  String get guide3Title => 'Donnez un objet ou de l\'argent';

  @override
  String get guide3Body =>
      'Vous choisissez. Pour un objet, l\'app vous dit où et quand le déposer. Pour l\'argent, vous payez comme d\'habitude.';

  @override
  String get guide4Title => 'Suivez chaque étape';

  @override
  String get guide4Body =>
      'Nous vous prévenons par e-mail ou WhatsApp à chaque étape. À la fin, l\'association vous envoie la photo de ce qu\'elle a reçu.';

  @override
  String get guide5Title => 'Vous êtes protégé';

  @override
  String get guide5Body =>
      'Associations vérifiées, factures pour chaque don d\'argent, et une vraie personne pour vous aider si vous en avez besoin.';

  @override
  String get guideNeedExample => 'Cahiers grand format';

  @override
  String get guideOrgExample => 'Les Colombes, Abomey-Calavi';

  @override
  String get helpButton => 'J\'aide';

  @override
  String get guideAnItem => 'Un objet';

  @override
  String get guideItemBenin => 'Au point relais, ou en main propre';

  @override
  String get guideItemTogo => 'Colis par car depuis Lomé';

  @override
  String get guideItemAbroad => 'Colis groupé ou valise d\'un voyageur';

  @override
  String get guideMoney => 'De l\'argent';

  @override
  String get guideMoneyAbroad => 'Carte, Apple Pay, Google Pay';

  @override
  String get trackOffered => 'Proposé';

  @override
  String get trackAccepted => 'Accepté par l\'association';

  @override
  String get trackDroppedOff => 'Déposé';

  @override
  String get trackPhoto => 'Photo de réception';

  @override
  String get guideVerified => 'Visitée et vérifiée';

  @override
  String get guideVerifiedSub => 'par notre équipe, sur place';

  @override
  String get guideReceipt => 'Facture sous 7 jours';

  @override
  String get guideReceiptSub => 'pour chaque don d\'argent';

  @override
  String get guideAdvisor => 'Un conseiller sur WhatsApp';

  @override
  String get signInTitleSignup => 'Créez votre compte';

  @override
  String get signInSubSignup =>
      'Choisissez comme c\'est le plus simple pour vous. Aucun mot de passe.';

  @override
  String get signInTitleLogin => 'Content de vous revoir';

  @override
  String get signInSubLogin => 'Connectez-vous comme la première fois.';

  @override
  String get signInTitleAsso => 'Votre espace association';

  @override
  String get signInSubAsso =>
      'Connectez-vous avec l\'adresse e-mail de la responsable, celle qui a reçu le code d\'invitation.';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get continueWithFacebook => 'Continuer avec Facebook';

  @override
  String get signInOrEmail => 'ou avec votre adresse e-mail';

  @override
  String get emailLabel => 'Adresse e-mail';

  @override
  String get emailPlaceholder => 'prenom@exemple.com';

  @override
  String get emailHelp => 'Vous recevrez un code à 6 chiffres par e-mail.';

  @override
  String get emailMissing =>
      'Entrez votre adresse e-mail pour recevoir le code.';

  @override
  String get emailInvalid =>
      'Vérifiez l\'adresse. Par exemple : prenom@exemple.com';

  @override
  String get sendCode => 'Recevoir le code';

  @override
  String get legalPrefix => 'En continuant, vous acceptez nos ';

  @override
  String get legalTerms => 'Conditions d\'utilisation';

  @override
  String get legalAnd => ' et notre ';

  @override
  String get legalPrivacy => 'Politique de confidentialité';

  @override
  String get legalSuffix =>
      '. Lia est réservé aux personnes de 18 ans et plus.';

  @override
  String get alreadyAccount => 'Déjà un compte ?';

  @override
  String get signInLink => 'Se connecter';

  @override
  String get noAccountYet => 'Pas encore de compte ?';

  @override
  String get createAccountLink => 'Créer un compte';

  @override
  String get tooManyRequests =>
      'Trop de demandes d\'un coup. Attendez une minute, puis réessayez.';

  @override
  String get codeTitle => 'Entrez le code reçu';

  @override
  String codeSubtitle(String email) {
    return 'Envoyé par e-mail à $email.';
  }

  @override
  String codeDigit(int n) {
    return 'Chiffre $n';
  }

  @override
  String get codeWrong =>
      'Ce code ne correspond pas. Vérifiez l\'e-mail, ou demandez un nouveau code.';

  @override
  String codeResendIn(String time) {
    return 'Vous n\'avez rien reçu ? Nouveau code possible dans $time';
  }

  @override
  String get codeResend => 'Recevoir un nouveau code';

  @override
  String get codeResent => 'Nouveau code envoyé.';

  @override
  String get codeCheckSpam =>
      'Pensez à regarder dans les courriers indésirables.';

  @override
  String get codeLocalHint =>
      'Version de test : les e-mails arrivent dans Mailpit (http://localhost:54324 sur le Mac).';

  @override
  String get profileTitle => 'Faisons connaissance';

  @override
  String get profileSubtitle => 'Deux petites questions, et c\'est tout.';

  @override
  String get firstNameLabel => 'Votre prénom';

  @override
  String get firstNamePlaceholder => 'Par exemple : Ayaba';

  @override
  String get firstNameHelp =>
      'Les associations vous remercieront par votre prénom.';

  @override
  String get firstNameMissing =>
      'Dites-nous votre prénom : c\'est ainsi que les associations vous remercieront.';

  @override
  String get cityLabel => 'Votre ville';

  @override
  String get cityPlaceholder => 'Par exemple : Paris';

  @override
  String get adultLabel => 'J\'ai 18 ans ou plus';

  @override
  String get adultMissing =>
      'Lia est réservé aux personnes de 18 ans et plus. Cochez la case si c\'est votre cas.';

  @override
  String get notifTitle => 'On vous prévient à chaque étape ?';

  @override
  String get notifBody =>
      'Quand l\'association accepte, quand votre colis part, quand la photo arrive. Jamais plus d\'un message par jour, et jamais la nuit.';

  @override
  String get notifNewsTitle => 'Nouvelles de Lia par e-mail';

  @override
  String get notifNewsSub => 'Une fois par mois. Facultatif.';

  @override
  String get notifStatsTitle => 'Mesure d\'audience anonyme';

  @override
  String get notifStatsSub => 'Pour améliorer l\'app. Facultatif.';

  @override
  String get notifAllow => 'Activer les notifications';

  @override
  String get notifLater => 'Plus tard';

  @override
  String get tabHome => 'Accueil';

  @override
  String get tabExplore => 'Explorer';

  @override
  String get tabNews => 'Actus';

  @override
  String get tabMe => 'Moi';

  @override
  String get fabLabel => 'Faire un geste';

  @override
  String get messages => 'Messages';

  @override
  String get notifications => 'Notifications';

  @override
  String homeHello(String name) {
    return 'Bonjour $name';
  }

  @override
  String get homeHelloGuest => 'Bonjour';

  @override
  String get guestRibbon => 'Vous découvrez Lia sans compte.';

  @override
  String get guestRibbonButton => 'Créer mon compte';

  @override
  String get guestToast =>
      'Regardez librement. Le compte ne sera demandé qu\'au moment d\'aider.';

  @override
  String needOfDay(String city) {
    return 'Besoin du jour · $city';
  }

  @override
  String needHeroTitle(int count, String unit, String org) {
    return '$count $unit pour $org';
  }

  @override
  String needHeroProgress(int have, int missing) {
    return '$have déjà proposés\nil en manque $missing';
  }

  @override
  String get whatIsMissing => 'Ce qui manque';

  @override
  String get seeAll => 'Tout voir';

  @override
  String get homeLoadError => 'L\'accueil n\'a pas pu se charger.';

  @override
  String get tour1 =>
      'Voici un besoin réel, vérifié par notre équipe. Touchez « J\'aide » pour proposer ce qui manque.';

  @override
  String get tour2 =>
      'Cherchez par catégorie : fournitures, vêtements, hygiène, matériel numérique, savoir-faire.';

  @override
  String get tour3 =>
      'Le bouton jaune + : pour faire un geste à tout moment, depuis n\'importe quel écran.';

  @override
  String get tour4 =>
      'Dans « Moi » : vos dons, leur suivi étape par étape, vos reçus et les réglages.';

  @override
  String tourCounter(int n, int total) {
    return '$n / $total';
  }

  @override
  String get tourDone => 'C\'est compris';

  @override
  String get tourEndToast =>
      'Vous retrouverez cette visite dans Moi, puis Aide.';

  @override
  String get askAccountTitle => 'Pour aider, créez votre compte';

  @override
  String get askAccountMeTitle => 'Votre espace se crée avec votre compte';

  @override
  String get askAccountBody =>
      'Une minute, sans mot de passe. L\'association saura qui remercier, et vous suivrez votre geste jusqu\'au bout.';

  @override
  String get assoEntryTitle => 'Votre association et Lia';

  @override
  String get assoEntrySubtitle =>
      'Pour protéger les donateurs, notre équipe ajoute elle-même chaque association, après une visite sur place.';

  @override
  String get assoInvitedTitle => 'J\'ai reçu une invitation';

  @override
  String get assoInvitedBody =>
      'Notre équipe vous a envoyé un code par WhatsApp après la visite. Activez votre espace en deux minutes.';

  @override
  String get assoJoinTitle => 'Nous voulons rejoindre Lia';

  @override
  String get assoJoinBody =>
      'Présentez-vous en quelques lignes. Nous vous rappelons pour organiser une visite.';

  @override
  String get assoAlreadyActive => 'Espace déjà activé ?';

  @override
  String get assoContactContext => 'Rejoindre Lia';

  @override
  String get assoContactTitle => 'Présentez votre association';

  @override
  String get assoContactSubtitle =>
      'Quelques lignes suffisent. Nous vous rappelons sous 7 jours.';

  @override
  String get assoNameLabel => 'Nom de l\'association';

  @override
  String get assoNamePlaceholder => 'Par exemple : Foyer Saint-Joseph';

  @override
  String get assoKindLabel => 'C\'est plutôt';

  @override
  String get assoKindOrphanage => 'Orphelinat';

  @override
  String get assoKindDayCentre => 'Centre d\'accueil';

  @override
  String get assoKindAssociation => 'Association de quartier';

  @override
  String get assoKindNgo => 'ONG';

  @override
  String get assoCityLabel => 'Ville et quartier';

  @override
  String get assoCityPlaceholder => 'Par exemple : Porto-Novo, Ouando';

  @override
  String get assoLeadLabel => 'Votre nom et votre rôle';

  @override
  String get assoLeadPlaceholder => 'Par exemple : Père Anselme, responsable';

  @override
  String get assoPhoneLabel => 'Votre téléphone';

  @override
  String get assoPhoneHelp => 'De préférence un numéro WhatsApp.';

  @override
  String get assoPhoneInvalid =>
      'Il manque des chiffres. Au Bénin, par exemple : 01 97 12 34 56';

  @override
  String get assoMessageLabel =>
      'Qui accueillez-vous, et de quoi avez-vous besoin ?';

  @override
  String get assoMessagePlaceholder => 'En quelques mots';

  @override
  String get assoFieldMissing => 'Nous en avons besoin pour vous rappeler.';

  @override
  String get assoSend => 'Envoyer ma demande';

  @override
  String get assoSentTitle => 'Merci, nous vous rappelons.';

  @override
  String get assoSentStep1 => 'Un appel de notre équipe, sous 7 jours';

  @override
  String get assoSentStep2 => 'Une visite sur place, avec la responsable';

  @override
  String get assoSentStep3 =>
      'Un message WhatsApp avec votre code pour activer votre espace';

  @override
  String get assoSentBack => 'Retour à l\'accueil';

  @override
  String get adminTitle => 'Lia · Équipe';

  @override
  String get adminSubtitle =>
      'Le back-office de l\'équipe Lia arrive en phase 9.';
}
