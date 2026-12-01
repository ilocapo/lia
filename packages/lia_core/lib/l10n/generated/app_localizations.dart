import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Lia'**
  String get appName;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// No description provided for @continueLabel.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueLabel;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @optional.
  ///
  /// In fr, this message translates to:
  /// **'facultatif'**
  String get optional;

  /// No description provided for @offlineMessage.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion pour l\'instant. Vérifiez votre réseau, puis réessayez.'**
  String get offlineMessage;

  /// No description provided for @genericError.
  ///
  /// In fr, this message translates to:
  /// **'Ça n\'a pas marché. Réessayez dans un instant.'**
  String get genericError;

  /// No description provided for @comingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Cet écran arrive bientôt.'**
  String get comingSoon;

  /// No description provided for @brandTagline.
  ///
  /// In fr, this message translates to:
  /// **'Chaque geste compte, à votre rythme.'**
  String get brandTagline;

  /// No description provided for @splashGetStarted.
  ///
  /// In fr, this message translates to:
  /// **'Commencer · Get started'**
  String get splashGetStarted;

  /// No description provided for @splashSkipHint.
  ///
  /// In fr, this message translates to:
  /// **'Touchez l\'écran pour passer'**
  String get splashSkipHint;

  /// No description provided for @languageTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre langue'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Choose your language · Vous pourrez tout changer plus tard.'**
  String get languageSubtitle;

  /// No description provided for @languageFrenchHint.
  ///
  /// In fr, this message translates to:
  /// **'Continuer en français'**
  String get languageFrenchHint;

  /// No description provided for @languageEnglishHint.
  ///
  /// In fr, this message translates to:
  /// **'Continue in English'**
  String get languageEnglishHint;

  /// No description provided for @languageFonHint.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt : Lia vous guide à voix haute en fon'**
  String get languageFonHint;

  /// No description provided for @soonBadge.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt'**
  String get soonBadge;

  /// No description provided for @fonSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le fon arrive bientôt'**
  String get fonSheetTitle;

  /// No description provided for @fonSheetBody.
  ///
  /// In fr, this message translates to:
  /// **'Nous préparons un assistant qui lira chaque écran à voix haute en fon, pour celles et ceux qui préfèrent écouter plutôt que lire. En attendant, l\'app s\'affiche en français.'**
  String get fonSheetBody;

  /// No description provided for @fonSheetYes.
  ///
  /// In fr, this message translates to:
  /// **'Continuer en français, et me prévenir'**
  String get fonSheetYes;

  /// No description provided for @fonSheetNo.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get fonSheetNo;

  /// No description provided for @fonChosen.
  ///
  /// In fr, this message translates to:
  /// **'Guide audio en fon demandé. Nous vous préviendrons dès qu\'il sera prêt ; en attendant, l\'app est en français.'**
  String get fonChosen;

  /// No description provided for @countryQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Où vivez-vous ?'**
  String get countryQuestion;

  /// No description provided for @countryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre pays'**
  String get countryOther;

  /// No description provided for @textSizeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get textSizeLabel;

  /// No description provided for @textSizeNormal.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In fr, this message translates to:
  /// **'Grande'**
  String get textSizeLarge;

  /// No description provided for @textSizeExtraLarge.
  ///
  /// In fr, this message translates to:
  /// **'Très grande'**
  String get textSizeExtraLarge;

  /// No description provided for @welcomeEyebrow.
  ///
  /// In fr, this message translates to:
  /// **'Bonne arrivée sur Lia'**
  String get welcomeEyebrow;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les besoins réels, les gestes qui comptent.'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In fr, this message translates to:
  /// **'Des orphelinats et des associations du Bénin, visités un par un. Vous voyez ce qui leur manque, vous aidez comme vous pouvez, d\'ici ou de loin.'**
  String get welcomeBody;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomeHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get welcomeHaveAccount;

  /// No description provided for @welcomeGuest.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir sans compte'**
  String get welcomeGuest;

  /// No description provided for @welcomeAssociation.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes une association ?'**
  String get welcomeAssociation;

  /// No description provided for @installTitle.
  ///
  /// In fr, this message translates to:
  /// **'Gardez Lia sur votre téléphone'**
  String get installTitle;

  /// No description provided for @installBody.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez Lia à votre écran d\'accueil : vous la retrouvez en un geste, comme une application. Rien à télécharger dans un magasin.'**
  String get installBody;

  /// No description provided for @installButton.
  ///
  /// In fr, this message translates to:
  /// **'Installer Lia'**
  String get installButton;

  /// No description provided for @installLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get installLater;

  /// No description provided for @installIosSafari.
  ///
  /// In fr, this message translates to:
  /// **'Sur iPhone, cela se fait depuis Safari. Ouvrez Lia dans Safari pour continuer.'**
  String get installIosSafari;

  /// No description provided for @installIosStep1.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le bouton Partager, en bas de l\'écran.'**
  String get installIosStep1;

  /// No description provided for @installIosStep2.
  ///
  /// In fr, this message translates to:
  /// **'Faites défiler, puis touchez « Sur l\'écran d\'accueil ».'**
  String get installIosStep2;

  /// No description provided for @installIosStep3.
  ///
  /// In fr, this message translates to:
  /// **'Touchez « Ajouter », en haut à droite.'**
  String get installIosStep3;

  /// No description provided for @installAndroidStep1.
  ///
  /// In fr, this message translates to:
  /// **'Touchez les trois points du menu, en haut à droite.'**
  String get installAndroidStep1;

  /// No description provided for @installAndroidStep2.
  ///
  /// In fr, this message translates to:
  /// **'Touchez « Installer l\'application » ou « Ajouter à l\'écran d\'accueil ».'**
  String get installAndroidStep2;

  /// No description provided for @installOtherBody.
  ///
  /// In fr, this message translates to:
  /// **'Dans le menu de votre navigateur, choisissez « Installer Lia » ou « Ajouter à l\'écran d\'accueil ».'**
  String get installOtherBody;

  /// No description provided for @installDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'C\'est fait !'**
  String get installDoneTitle;

  /// No description provided for @installDoneBody.
  ///
  /// In fr, this message translates to:
  /// **'Lia est sur votre écran d\'accueil. Ouvrez-la à partir de là, quand vous voulez.'**
  String get installDoneBody;

  /// No description provided for @installStepNumber.
  ///
  /// In fr, this message translates to:
  /// **'Étape {number}'**
  String installStepNumber(int number);

  /// No description provided for @demoNote.
  ///
  /// In fr, this message translates to:
  /// **'Version de démonstration : les associations et les besoins affichés sont des exemples.'**
  String get demoNote;

  /// No description provided for @exploreTitle.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get exploreTitle;

  /// No description provided for @exploreSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Un besoin, une ville…'**
  String get exploreSearchHint;

  /// No description provided for @exploreSearchClear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get exploreSearchClear;

  /// No description provided for @exploreAllCities.
  ///
  /// In fr, this message translates to:
  /// **'Tout le Bénin'**
  String get exploreAllCities;

  /// No description provided for @exploreVerifiedOnly.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiées sur place uniquement'**
  String get exploreVerifiedOnly;

  /// No description provided for @exploreCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 association} other{{count} associations}}'**
  String exploreCount(int count);

  /// No description provided for @verifiedBadge.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiée'**
  String get verifiedBadge;

  /// No description provided for @visitPlanned.
  ///
  /// In fr, this message translates to:
  /// **'Visite prévue'**
  String get visitPlanned;

  /// No description provided for @exploreEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien pour « {query} »'**
  String exploreEmptyTitle(String query);

  /// No description provided for @exploreEmptyFilters.
  ///
  /// In fr, this message translates to:
  /// **'ces filtres'**
  String get exploreEmptyFilters;

  /// No description provided for @exploreEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Aucune association vérifiée ne demande cela pour le moment. Élargissez la recherche, ou revenez bientôt : les besoins changent chaque semaine.'**
  String get exploreEmptyBody;

  /// No description provided for @exploreWiden.
  ///
  /// In fr, this message translates to:
  /// **'Tout le Bénin, sans filtre'**
  String get exploreWiden;

  /// No description provided for @exploreErrorTitle.
  ///
  /// In fr, this message translates to:
  /// **'La connexion ne passe pas'**
  String get exploreErrorTitle;

  /// No description provided for @exploreErrorBody.
  ///
  /// In fr, this message translates to:
  /// **'Les associations n\'ont pas pu s\'afficher. Vos filtres sont gardés, on réessaie quand vous voulez.'**
  String get exploreErrorBody;

  /// No description provided for @orgTabNeeds.
  ///
  /// In fr, this message translates to:
  /// **'Besoins'**
  String get orgTabNeeds;

  /// No description provided for @orgTabAbout.
  ///
  /// In fr, this message translates to:
  /// **'Présentation'**
  String get orgTabAbout;

  /// No description provided for @orgHosts.
  ///
  /// In fr, this message translates to:
  /// **'accueille {who}'**
  String orgHosts(String who);

  /// No description provided for @orgVerifiedOn.
  ///
  /// In fr, this message translates to:
  /// **'Visitée et vérifiée le {date}'**
  String orgVerifiedOn(String date);

  /// No description provided for @orgVerifiedHow.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe est allée sur place. Comment on vérifie'**
  String get orgVerifiedHow;

  /// No description provided for @orgPending.
  ///
  /// In fr, this message translates to:
  /// **'Vérification en cours : notre équipe passe bientôt. En attendant, les dons ne sont pas encore possibles.'**
  String get orgPending;

  /// No description provided for @orgHelp.
  ///
  /// In fr, this message translates to:
  /// **'Aider {short}'**
  String orgHelp(String short);

  /// No description provided for @orgNeedsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 besoin} other{{count} besoins}}'**
  String orgNeedsCount(int count);

  /// No description provided for @orgUrgent.
  ///
  /// In fr, this message translates to:
  /// **'Prioritaire'**
  String get orgUrgent;

  /// No description provided for @orgReceived.
  ///
  /// In fr, this message translates to:
  /// **'{have} sur {want} reçus'**
  String orgReceived(int have, int want);

  /// No description provided for @orgHostsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Accueille'**
  String get orgHostsLabel;

  /// No description provided for @orgSince.
  ///
  /// In fr, this message translates to:
  /// **'Depuis'**
  String get orgSince;

  /// No description provided for @orgTeam.
  ///
  /// In fr, this message translates to:
  /// **'Équipe'**
  String get orgTeam;

  /// No description provided for @orgLead.
  ///
  /// In fr, this message translates to:
  /// **'Responsable'**
  String get orgLead;

  /// No description provided for @orgDoes.
  ///
  /// In fr, this message translates to:
  /// **'Ce qu\'ils font'**
  String get orgDoes;

  /// No description provided for @orgNoNeeds.
  ///
  /// In fr, this message translates to:
  /// **'Pas de besoin publié pour le moment. Revenez bientôt.'**
  String get orgNoNeeds;

  /// No description provided for @orgNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette association n\'existe pas ou n\'est plus visible.'**
  String get orgNotFound;

  /// No description provided for @orgBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'exploration'**
  String get orgBack;

  /// No description provided for @linkDoneTitle.
  ///
  /// In fr, this message translates to:
  /// **'Le lien est fait.'**
  String get linkDoneTitle;

  /// No description provided for @linkDoneBody.
  ///
  /// In fr, this message translates to:
  /// **'Merci, {name}. {detail}'**
  String linkDoneBody(String name, String detail);

  /// No description provided for @linkDoneBodyAnon.
  ///
  /// In fr, this message translates to:
  /// **'Merci. {detail}'**
  String linkDoneBodyAnon(String detail);

  /// No description provided for @linkFollow.
  ///
  /// In fr, this message translates to:
  /// **'Suivre mon colis'**
  String get linkFollow;

  /// No description provided for @linkStepSent.
  ///
  /// In fr, this message translates to:
  /// **'Proposition envoyée'**
  String get linkStepSent;

  /// No description provided for @linkStepDrop.
  ///
  /// In fr, this message translates to:
  /// **'Dépôt au point relais'**
  String get linkStepDrop;

  /// No description provided for @linkStepDepart.
  ///
  /// In fr, this message translates to:
  /// **'Départ vers le Bénin'**
  String get linkStepDepart;

  /// No description provided for @linkStepDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Remis à l\'association'**
  String get linkStepDelivered;

  /// No description provided for @helpContext.
  ///
  /// In fr, this message translates to:
  /// **'Pour {org}'**
  String helpContext(String org);

  /// No description provided for @helpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment voulez-vous aider ?'**
  String get helpTitle;

  /// No description provided for @helpSub.
  ///
  /// In fr, this message translates to:
  /// **'Chaque geste compte autant.'**
  String get helpSub;

  /// No description provided for @helpObjectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Offrir un objet'**
  String get helpObjectTitle;

  /// No description provided for @helpObjectBody.
  ///
  /// In fr, this message translates to:
  /// **'Cahiers, vêtements, matériel : ce qui manque vraiment, neuf ou en très bon état.'**
  String get helpObjectBody;

  /// No description provided for @helpMoneyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Donner de l\'argent'**
  String get helpMoneyTitle;

  /// No description provided for @helpMoneyBody.
  ///
  /// In fr, this message translates to:
  /// **'L\'association achète exactement ce qu\'il faut, et vous envoie la facture et une photo.'**
  String get helpMoneyBody;

  /// No description provided for @helpMonthlyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aider chaque mois'**
  String get helpMonthlyTitle;

  /// No description provided for @helpMonthlyBody.
  ///
  /// In fr, this message translates to:
  /// **'Scolarité, colis mensuel, soutien'**
  String get helpMonthlyBody;

  /// No description provided for @helpTimeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Donner du temps'**
  String get helpTimeTitle;

  /// No description provided for @helpTimeBody.
  ///
  /// In fr, this message translates to:
  /// **'À distance ou sur place'**
  String get helpTimeBody;

  /// No description provided for @helpGroupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aider à plusieurs'**
  String get helpGroupTitle;

  /// No description provided for @helpGroupBody.
  ///
  /// In fr, this message translates to:
  /// **'Lancez une collecte avec votre famille, vos amis ou vos collègues'**
  String get helpGroupBody;

  /// No description provided for @giveStepWhat.
  ///
  /// In fr, this message translates to:
  /// **'Quoi'**
  String get giveStepWhat;

  /// No description provided for @giveStepHow.
  ///
  /// In fr, this message translates to:
  /// **'Comment'**
  String get giveStepHow;

  /// No description provided for @giveStepWhen.
  ///
  /// In fr, this message translates to:
  /// **'Quand'**
  String get giveStepWhen;

  /// No description provided for @giveStepDeparture.
  ///
  /// In fr, this message translates to:
  /// **'Départ'**
  String get giveStepDeparture;

  /// No description provided for @giveStepReview.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get giveStepReview;

  /// No description provided for @giveStepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {n} sur {total}'**
  String giveStepOf(int n, int total);

  /// No description provided for @giveWhatTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que pouvez-vous offrir ?'**
  String get giveWhatTitle;

  /// No description provided for @giveMissing.
  ///
  /// In fr, this message translates to:
  /// **'Il en manque {count}'**
  String giveMissing(int count);

  /// No description provided for @giveLess.
  ///
  /// In fr, this message translates to:
  /// **'Un de moins'**
  String get giveLess;

  /// No description provided for @giveMore.
  ///
  /// In fr, this message translates to:
  /// **'Un de plus'**
  String get giveMore;

  /// No description provided for @giveOther.
  ///
  /// In fr, this message translates to:
  /// **'+ Proposer autre chose'**
  String get giveOther;

  /// No description provided for @giveOtherTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que souhaitez-vous offrir d\'autre ?'**
  String get giveOtherTitle;

  /// No description provided for @giveOtherHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. : une trousse'**
  String get giveOtherHint;

  /// No description provided for @giveAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get giveAdd;

  /// No description provided for @giveRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get giveRemove;

  /// No description provided for @giveCondition.
  ///
  /// In fr, this message translates to:
  /// **'État des articles'**
  String get giveCondition;

  /// No description provided for @giveNew.
  ///
  /// In fr, this message translates to:
  /// **'Neufs'**
  String get giveNew;

  /// No description provided for @giveGood.
  ///
  /// In fr, this message translates to:
  /// **'Très bon état'**
  String get giveGood;

  /// No description provided for @giveItemsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 article} other{{count} articles}}'**
  String giveItemsCount(int count);

  /// No description provided for @giveKgApprox.
  ///
  /// In fr, this message translates to:
  /// **'≈ {kg} kg'**
  String giveKgApprox(int kg);

  /// No description provided for @giveHowTitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment vos articles vont-ils voyager ?'**
  String get giveHowTitle;

  /// No description provided for @modeRelayTitle.
  ///
  /// In fr, this message translates to:
  /// **'Au point relais Lia de Fidjrossè'**
  String get modeRelayTitle;

  /// No description provided for @modeRelayBody.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert du lundi au samedi, de 9 h à 18 h. Notre équipe livre l\'association chaque jeudi.'**
  String get modeRelayBody;

  /// No description provided for @modeInPersonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Je le remets moi-même'**
  String get modeInPersonTitle;

  /// No description provided for @modeInPersonBody.
  ///
  /// In fr, this message translates to:
  /// **'À l\'association, sur un rendez-vous fixé avec la responsable.'**
  String get modeInPersonBody;

  /// No description provided for @modeGroupedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Colis groupé depuis la France'**
  String get modeGroupedTitle;

  /// No description provided for @modeGroupedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous déposez votre colis dans un point partenaire (Paris, Lyon, Marseille, Bruxelles). Il part en avion avec les autres, une fois par mois.'**
  String get modeGroupedBody;

  /// No description provided for @modeSuitcaseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Valise solidaire'**
  String get modeSuitcaseTitle;

  /// No description provided for @modeSuitcaseBody.
  ///
  /// In fr, this message translates to:
  /// **'Un voyageur qui part au Bénin emporte vos articles dans ses kilos libres. Gratuit.'**
  String get modeSuitcaseBody;

  /// No description provided for @modeCoachTitle.
  ///
  /// In fr, this message translates to:
  /// **'Colis par car depuis Lomé'**
  String get modeCoachTitle;

  /// No description provided for @modeCoachBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous déposez à la gare routière d\'Agbalépédogan. Arrivée le lendemain au relais de Cotonou.'**
  String get modeCoachBody;

  /// No description provided for @modeTripTitle.
  ///
  /// In fr, this message translates to:
  /// **'Je viens au Bénin'**
  String get modeTripTitle;

  /// No description provided for @modeTripBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous remettez vous-même vos articles pendant votre séjour, sur rendez-vous.'**
  String get modeTripBody;

  /// No description provided for @giveHowTip.
  ///
  /// In fr, this message translates to:
  /// **'Les frais de transport sont indiqués avant de valider. La valise solidaire est gratuite.'**
  String get giveHowTip;

  /// No description provided for @giveDepartureTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un départ'**
  String get giveDepartureTitle;

  /// No description provided for @giveDepSubGrouped.
  ///
  /// In fr, this message translates to:
  /// **'Un départ par mois en avion, et un conteneur par trimestre pour les gros volumes.'**
  String get giveDepSubGrouped;

  /// No description provided for @giveDepSubSuitcase.
  ///
  /// In fr, this message translates to:
  /// **'Des voyageurs qui partent au Bénin et offrent leurs kilos libres.'**
  String get giveDepSubSuitcase;

  /// No description provided for @giveDepSubCoach.
  ///
  /// In fr, this message translates to:
  /// **'Le car part deux fois par semaine de Lomé.'**
  String get giveDepSubCoach;

  /// No description provided for @giveDeposit.
  ///
  /// In fr, this message translates to:
  /// **'Dépôt'**
  String get giveDeposit;

  /// No description provided for @giveDeparture.
  ///
  /// In fr, this message translates to:
  /// **'Départ'**
  String get giveDeparture;

  /// No description provided for @giveArrival.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée'**
  String get giveArrival;

  /// No description provided for @giveDepositBefore.
  ///
  /// In fr, this message translates to:
  /// **'Dépôt avant le {date}'**
  String giveDepositBefore(String date);

  /// No description provided for @giveFree.
  ///
  /// In fr, this message translates to:
  /// **'Gratuit'**
  String get giveFree;

  /// No description provided for @givePerKg.
  ///
  /// In fr, this message translates to:
  /// **'{price} le kilo'**
  String givePerKg(String price);

  /// No description provided for @givePerParcel.
  ///
  /// In fr, this message translates to:
  /// **'{price} le colis'**
  String givePerParcel(String price);

  /// No description provided for @giveDropTitle.
  ///
  /// In fr, this message translates to:
  /// **'Où déposer votre colis ?'**
  String get giveDropTitle;

  /// No description provided for @giveDropSub.
  ///
  /// In fr, this message translates to:
  /// **'À déposer avant le {date}.'**
  String giveDropSub(String date);

  /// No description provided for @giveMeetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rencontrer {who}'**
  String giveMeetTitle(String who);

  /// No description provided for @giveMeetSub.
  ///
  /// In fr, this message translates to:
  /// **'{route} · {date}. {who} vous écrira pour fixer un rendez-vous avant le {deadline}.'**
  String giveMeetSub(String route, String date, String who, String deadline);

  /// No description provided for @giveMeetNote.
  ///
  /// In fr, this message translates to:
  /// **'Lieu exact convenu par message'**
  String get giveMeetNote;

  /// No description provided for @giveWeight.
  ///
  /// In fr, this message translates to:
  /// **'Poids estimé'**
  String get giveWeight;

  /// No description provided for @giveWeightSub.
  ///
  /// In fr, this message translates to:
  /// **'Calculé d\'après vos articles, modifiable'**
  String get giveWeightSub;

  /// No description provided for @giveLessKg.
  ///
  /// In fr, this message translates to:
  /// **'Moins'**
  String get giveLessKg;

  /// No description provided for @giveMoreKg.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get giveMoreKg;

  /// No description provided for @giveTransport.
  ///
  /// In fr, this message translates to:
  /// **'Participation au transport'**
  String get giveTransport;

  /// No description provided for @giveTransportFree.
  ///
  /// In fr, this message translates to:
  /// **'Le voyageur ne demande rien'**
  String get giveTransportFree;

  /// No description provided for @giveTransportFlat.
  ///
  /// In fr, this message translates to:
  /// **'Un prix par colis, payé au guichet'**
  String get giveTransportFlat;

  /// No description provided for @giveTransportKg.
  ///
  /// In fr, this message translates to:
  /// **'{kg} kg × {price}, payée au dépôt par carte ou en espèces'**
  String giveTransportKg(int kg, String price);

  /// No description provided for @giveToPrepare.
  ///
  /// In fr, this message translates to:
  /// **'À préparer'**
  String get giveToPrepare;

  /// No description provided for @giveTodo1.
  ///
  /// In fr, this message translates to:
  /// **'Un carton ou un sac bien fermé, 20 kg au maximum'**
  String get giveTodo1;

  /// No description provided for @giveTodo2.
  ///
  /// In fr, this message translates to:
  /// **'Le code écrit sur le carton : nous vous le donnons à la fin'**
  String get giveTodo2;

  /// No description provided for @giveTodo3.
  ///
  /// In fr, this message translates to:
  /// **'Pas de liquides, de médicaments, de piles ni de nourriture'**
  String get giveTodo3;

  /// No description provided for @giveTripTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quand venez-vous au Bénin ?'**
  String get giveTripTitle;

  /// No description provided for @giveTripSub.
  ///
  /// In fr, this message translates to:
  /// **'L\'association vous proposera un rendez-vous pendant votre séjour.'**
  String get giveTripSub;

  /// No description provided for @giveArrivalDate.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée'**
  String get giveArrivalDate;

  /// No description provided for @giveDepartureDate.
  ///
  /// In fr, this message translates to:
  /// **'Départ'**
  String get giveDepartureDate;

  /// No description provided for @giveTripTip.
  ///
  /// In fr, this message translates to:
  /// **'Pendant les fêtes, pensez à prévenir tôt : beaucoup de familles viennent en décembre.'**
  String get giveTripTip;

  /// No description provided for @giveWhenDropTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quand pouvez-vous déposer ?'**
  String get giveWhenDropTitle;

  /// No description provided for @giveWhenVisitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quand pouvez-vous passer ?'**
  String get giveWhenVisitTitle;

  /// No description provided for @giveWhenRelaySub.
  ///
  /// In fr, this message translates to:
  /// **'Point relais de Fidjrossè'**
  String get giveWhenRelaySub;

  /// No description provided for @giveWhenVisitSub.
  ///
  /// In fr, this message translates to:
  /// **'À l\'association. La responsable confirme sous 24 h.'**
  String get giveWhenVisitSub;

  /// No description provided for @giveDay.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get giveDay;

  /// No description provided for @giveMoment.
  ///
  /// In fr, this message translates to:
  /// **'Moment'**
  String get giveMoment;

  /// No description provided for @giveMorning.
  ///
  /// In fr, this message translates to:
  /// **'Le matin, de 9 h à 12 h'**
  String get giveMorning;

  /// No description provided for @giveMorningSub.
  ///
  /// In fr, this message translates to:
  /// **'L\'équipe est là tout le temps'**
  String get giveMorningSub;

  /// No description provided for @giveAfternoon.
  ///
  /// In fr, this message translates to:
  /// **'L\'après-midi, de 14 h à 18 h'**
  String get giveAfternoon;

  /// No description provided for @giveAfternoonSub.
  ///
  /// In fr, this message translates to:
  /// **'Un peu plus de monde en fin de journée'**
  String get giveAfternoonSub;

  /// No description provided for @giveReminderTip.
  ///
  /// In fr, this message translates to:
  /// **'Nous vous envoyons un rappel la veille.'**
  String get giveReminderTip;

  /// No description provided for @giveToday.
  ///
  /// In fr, this message translates to:
  /// **'Auj.'**
  String get giveToday;

  /// No description provided for @giveReviewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout est bon ?'**
  String get giveReviewTitle;

  /// No description provided for @giveRowWhat.
  ///
  /// In fr, this message translates to:
  /// **'Quoi'**
  String get giveRowWhat;

  /// No description provided for @giveRowHow.
  ///
  /// In fr, this message translates to:
  /// **'Comment'**
  String get giveRowHow;

  /// No description provided for @giveRowWhen.
  ///
  /// In fr, this message translates to:
  /// **'Quand'**
  String get giveRowWhen;

  /// No description provided for @giveRowDrop.
  ///
  /// In fr, this message translates to:
  /// **'Dépôt'**
  String get giveRowDrop;

  /// No description provided for @giveEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get giveEdit;

  /// No description provided for @giveDuringStay.
  ///
  /// In fr, this message translates to:
  /// **'Pendant votre séjour'**
  String get giveDuringStay;

  /// No description provided for @giveStayDates.
  ///
  /// In fr, this message translates to:
  /// **'Du {from} au {to}'**
  String giveStayDates(String from, String to);

  /// No description provided for @giveDeliveredThursday.
  ///
  /// In fr, this message translates to:
  /// **'Livré à l\'association chaque jeudi'**
  String get giveDeliveredThursday;

  /// No description provided for @giveTransportSummary.
  ///
  /// In fr, this message translates to:
  /// **'transport {cost}'**
  String giveTransportSummary(String cost);

  /// No description provided for @giveCommitDrop.
  ///
  /// In fr, this message translates to:
  /// **'Je m\'engage à déposer ces articles à temps pour le départ choisi. Si j\'ai un empêchement, je préviens l\'association.'**
  String get giveCommitDrop;

  /// No description provided for @giveCommitCome.
  ///
  /// In fr, this message translates to:
  /// **'Je m\'engage à apporter ces articles au lieu et au moment choisis. Si j\'ai un empêchement, je préviens l\'association.'**
  String get giveCommitCome;

  /// No description provided for @giveSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer ma proposition'**
  String get giveSend;

  /// No description provided for @giveSendError.
  ///
  /// In fr, this message translates to:
  /// **'Votre proposition n\'a pas pu partir et rien n\'a été enregistré. Voulez-vous réessayer ?'**
  String get giveSendError;

  /// No description provided for @giveDoneDetail.
  ///
  /// In fr, this message translates to:
  /// **'{org} a bien reçu votre proposition : {what}. La responsable vous répond sous 24 h.'**
  String giveDoneDetail(String org, String what);

  /// No description provided for @giveDoneStepConfirm.
  ///
  /// In fr, this message translates to:
  /// **'L\'association confirme votre proposition'**
  String get giveDoneStepConfirm;

  /// No description provided for @giveDoneStepDropLocal.
  ///
  /// In fr, this message translates to:
  /// **'Vous déposez, on vous remet un code'**
  String get giveDoneStepDropLocal;

  /// No description provided for @giveDoneStepDropAbroad.
  ///
  /// In fr, this message translates to:
  /// **'Vous déposez votre colis avant le {date}'**
  String giveDoneStepDropAbroad(String date);

  /// No description provided for @giveDoneStepPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Vous recevez la photo à l\'arrivée'**
  String get giveDoneStepPhoto;

  /// No description provided for @giveNoItems.
  ///
  /// In fr, this message translates to:
  /// **'Aucun article'**
  String get giveNoItems;

  /// No description provided for @trustTitle.
  ///
  /// In fr, this message translates to:
  /// **'Comment on vérifie les associations'**
  String get trustTitle;

  /// No description provided for @trustSub.
  ///
  /// In fr, this message translates to:
  /// **'Aucune association n\'apparaît sur Lia sans être passée par ces quatre étapes.'**
  String get trustSub;

  /// No description provided for @trustStep1Title.
  ///
  /// In fr, this message translates to:
  /// **'Le dossier'**
  String get trustStep1Title;

  /// No description provided for @trustStep1Body.
  ///
  /// In fr, this message translates to:
  /// **'Agrément du ministère des Affaires sociales ou récépissé de déclaration, pièce d\'identité du responsable.'**
  String get trustStep1Body;

  /// No description provided for @trustStep2Title.
  ///
  /// In fr, this message translates to:
  /// **'L\'appel'**
  String get trustStep2Title;

  /// No description provided for @trustStep2Body.
  ///
  /// In fr, this message translates to:
  /// **'Un membre de notre équipe appelle la responsable et une personne du quartier qui la connaît.'**
  String get trustStep2Body;

  /// No description provided for @trustStep3Title.
  ///
  /// In fr, this message translates to:
  /// **'La visite sur place'**
  String get trustStep3Title;

  /// No description provided for @trustStep3Body.
  ///
  /// In fr, this message translates to:
  /// **'Nous visitons les lieux, rencontrons l\'équipe et vérifions chaque besoin publié.'**
  String get trustStep3Body;

  /// No description provided for @trustStep4Title.
  ///
  /// In fr, this message translates to:
  /// **'Le suivi'**
  String get trustStep4Title;

  /// No description provided for @trustStep4Body.
  ///
  /// In fr, this message translates to:
  /// **'Les besoins sont revus chaque mois. Chaque don d\'argent doit être justifié par une facture sous 7 jours.'**
  String get trustStep4Body;

  /// No description provided for @trustTip.
  ///
  /// In fr, this message translates to:
  /// **'Si une association ne respecte pas ces règles, elle est suspendue et les donateurs concernés sont prévenus.'**
  String get trustTip;

  /// No description provided for @guideStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String guideStep(int current, int total);

  /// No description provided for @guideSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get guideSkip;

  /// No description provided for @guideNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get guideNext;

  /// No description provided for @guidePrevious.
  ///
  /// In fr, this message translates to:
  /// **'Étape précédente'**
  String get guidePrevious;

  /// No description provided for @guideListen.
  ///
  /// In fr, this message translates to:
  /// **'Écouter cette étape'**
  String get guideListen;

  /// No description provided for @guideStopListening.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter la lecture'**
  String get guideStopListening;

  /// No description provided for @guide1Title.
  ///
  /// In fr, this message translates to:
  /// **'Lia, c\'est quoi ?'**
  String get guide1Title;

  /// No description provided for @guide1Body.
  ///
  /// In fr, this message translates to:
  /// **'Lia vous met en relation avec des orphelinats et des associations du Bénin. Notre équipe les a tous visités.'**
  String get guide1Body;

  /// No description provided for @guide2Title.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez un besoin'**
  String get guide2Title;

  /// No description provided for @guide2Body.
  ///
  /// In fr, this message translates to:
  /// **'Chaque association dit exactement ce qui lui manque, et combien. Le fil montre ce qui est déjà arrivé. Touchez « J\'aide » pour proposer.'**
  String get guide2Body;

  /// No description provided for @guide3Title.
  ///
  /// In fr, this message translates to:
  /// **'Donnez un objet ou de l\'argent'**
  String get guide3Title;

  /// No description provided for @guide3Body.
  ///
  /// In fr, this message translates to:
  /// **'Vous choisissez. Pour un objet, l\'app vous dit où et quand le déposer. Pour l\'argent, vous payez comme d\'habitude.'**
  String get guide3Body;

  /// No description provided for @guide4Title.
  ///
  /// In fr, this message translates to:
  /// **'Suivez chaque étape'**
  String get guide4Title;

  /// No description provided for @guide4Body.
  ///
  /// In fr, this message translates to:
  /// **'Nous vous prévenons par e-mail ou WhatsApp à chaque étape. À la fin, l\'association vous envoie la photo de ce qu\'elle a reçu.'**
  String get guide4Body;

  /// No description provided for @guide5Title.
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes protégé'**
  String get guide5Title;

  /// No description provided for @guide5Body.
  ///
  /// In fr, this message translates to:
  /// **'Associations vérifiées, factures pour chaque don d\'argent, et une vraie personne pour vous aider si vous en avez besoin.'**
  String get guide5Body;

  /// No description provided for @guideNeedExample.
  ///
  /// In fr, this message translates to:
  /// **'Cahiers grand format'**
  String get guideNeedExample;

  /// No description provided for @guideOrgExample.
  ///
  /// In fr, this message translates to:
  /// **'Les Colombes, Abomey-Calavi'**
  String get guideOrgExample;

  /// No description provided for @helpButton.
  ///
  /// In fr, this message translates to:
  /// **'J\'aide'**
  String get helpButton;

  /// No description provided for @guideAnItem.
  ///
  /// In fr, this message translates to:
  /// **'Un objet'**
  String get guideAnItem;

  /// No description provided for @guideItemBenin.
  ///
  /// In fr, this message translates to:
  /// **'Au point relais, ou en main propre'**
  String get guideItemBenin;

  /// No description provided for @guideItemTogo.
  ///
  /// In fr, this message translates to:
  /// **'Colis par car depuis Lomé'**
  String get guideItemTogo;

  /// No description provided for @guideItemAbroad.
  ///
  /// In fr, this message translates to:
  /// **'Colis groupé ou valise d\'un voyageur'**
  String get guideItemAbroad;

  /// No description provided for @guideMoney.
  ///
  /// In fr, this message translates to:
  /// **'De l\'argent'**
  String get guideMoney;

  /// No description provided for @guideMoneyAbroad.
  ///
  /// In fr, this message translates to:
  /// **'Carte, Apple Pay, Google Pay'**
  String get guideMoneyAbroad;

  /// No description provided for @trackOffered.
  ///
  /// In fr, this message translates to:
  /// **'Proposé'**
  String get trackOffered;

  /// No description provided for @trackAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Accepté par l\'association'**
  String get trackAccepted;

  /// No description provided for @trackDroppedOff.
  ///
  /// In fr, this message translates to:
  /// **'Déposé'**
  String get trackDroppedOff;

  /// No description provided for @trackPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo de réception'**
  String get trackPhoto;

  /// No description provided for @guideVerified.
  ///
  /// In fr, this message translates to:
  /// **'Visitée et vérifiée'**
  String get guideVerified;

  /// No description provided for @guideVerifiedSub.
  ///
  /// In fr, this message translates to:
  /// **'par notre équipe, sur place'**
  String get guideVerifiedSub;

  /// No description provided for @guideReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Facture sous 7 jours'**
  String get guideReceipt;

  /// No description provided for @guideReceiptSub.
  ///
  /// In fr, this message translates to:
  /// **'pour chaque don d\'argent'**
  String get guideReceiptSub;

  /// No description provided for @guideAdvisor.
  ///
  /// In fr, this message translates to:
  /// **'Un conseiller sur WhatsApp'**
  String get guideAdvisor;

  /// No description provided for @signInTitleSignup.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte'**
  String get signInTitleSignup;

  /// No description provided for @signInSubSignup.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez comme c\'est le plus simple pour vous. Aucun mot de passe.'**
  String get signInSubSignup;

  /// No description provided for @signInTitleLogin.
  ///
  /// In fr, this message translates to:
  /// **'Content de vous revoir'**
  String get signInTitleLogin;

  /// No description provided for @signInSubLogin.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous comme la première fois.'**
  String get signInSubLogin;

  /// No description provided for @signInTitleAsso.
  ///
  /// In fr, this message translates to:
  /// **'Votre espace association'**
  String get signInTitleAsso;

  /// No description provided for @signInSubAsso.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous avec l\'adresse e-mail de la responsable, celle qui a reçu le code d\'invitation.'**
  String get signInSubAsso;

  /// No description provided for @continueWithApple.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithFacebook.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Facebook'**
  String get continueWithFacebook;

  /// No description provided for @signInOrEmail.
  ///
  /// In fr, this message translates to:
  /// **'ou avec votre adresse e-mail'**
  String get signInOrEmail;

  /// No description provided for @emailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get emailLabel;

  /// No description provided for @emailPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'prenom@exemple.com'**
  String get emailPlaceholder;

  /// No description provided for @emailHelp.
  ///
  /// In fr, this message translates to:
  /// **'Vous recevrez un code à 6 chiffres par e-mail.'**
  String get emailHelp;

  /// No description provided for @emailMissing.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre adresse e-mail pour recevoir le code.'**
  String get emailMissing;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez l\'adresse. Par exemple : prenom@exemple.com'**
  String get emailInvalid;

  /// No description provided for @sendCode.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le code'**
  String get sendCode;

  /// No description provided for @legalPrefix.
  ///
  /// In fr, this message translates to:
  /// **'En continuant, vous acceptez nos '**
  String get legalPrefix;

  /// No description provided for @legalTerms.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get legalTerms;

  /// No description provided for @legalAnd.
  ///
  /// In fr, this message translates to:
  /// **' et notre '**
  String get legalAnd;

  /// No description provided for @legalPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get legalPrivacy;

  /// No description provided for @legalSuffix.
  ///
  /// In fr, this message translates to:
  /// **'. Lia est réservé aux personnes de 18 ans et plus.'**
  String get legalSuffix;

  /// No description provided for @alreadyAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get alreadyAccount;

  /// No description provided for @signInLink.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signInLink;

  /// No description provided for @noAccountYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccountYet;

  /// No description provided for @createAccountLink.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccountLink;

  /// No description provided for @tooManyRequests.
  ///
  /// In fr, this message translates to:
  /// **'Trop de demandes d\'un coup. Attendez une minute, puis réessayez.'**
  String get tooManyRequests;

  /// No description provided for @codeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code reçu'**
  String get codeTitle;

  /// No description provided for @codeSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé par e-mail à {email}.'**
  String codeSubtitle(String email);

  /// No description provided for @codeDigit.
  ///
  /// In fr, this message translates to:
  /// **'Chiffre {n}'**
  String codeDigit(int n);

  /// No description provided for @codeWrong.
  ///
  /// In fr, this message translates to:
  /// **'Ce code ne correspond pas. Vérifiez l\'e-mail, ou demandez un nouveau code.'**
  String get codeWrong;

  /// No description provided for @codeResendIn.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez rien reçu ? Nouveau code possible dans {time}'**
  String codeResendIn(String time);

  /// No description provided for @codeResend.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir un nouveau code'**
  String get codeResend;

  /// No description provided for @codeResent.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau code envoyé.'**
  String get codeResent;

  /// No description provided for @codeCheckSpam.
  ///
  /// In fr, this message translates to:
  /// **'Pensez à regarder dans les courriers indésirables.'**
  String get codeCheckSpam;

  /// No description provided for @codeLocalHint.
  ///
  /// In fr, this message translates to:
  /// **'Version de test : les e-mails arrivent dans Mailpit (http://localhost:54324 sur le Mac).'**
  String get codeLocalHint;

  /// No description provided for @profileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Faisons connaissance'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Deux petites questions, et c\'est tout.'**
  String get profileSubtitle;

  /// No description provided for @firstNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre prénom'**
  String get firstNameLabel;

  /// No description provided for @firstNamePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple : Ayaba'**
  String get firstNamePlaceholder;

  /// No description provided for @firstNameHelp.
  ///
  /// In fr, this message translates to:
  /// **'Les associations vous remercieront par votre prénom.'**
  String get firstNameHelp;

  /// No description provided for @firstNameMissing.
  ///
  /// In fr, this message translates to:
  /// **'Dites-nous votre prénom : c\'est ainsi que les associations vous remercieront.'**
  String get firstNameMissing;

  /// No description provided for @cityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre ville'**
  String get cityLabel;

  /// No description provided for @cityPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple : Paris'**
  String get cityPlaceholder;

  /// No description provided for @adultLabel.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai 18 ans ou plus'**
  String get adultLabel;

  /// No description provided for @adultMissing.
  ///
  /// In fr, this message translates to:
  /// **'Lia est réservé aux personnes de 18 ans et plus. Cochez la case si c\'est votre cas.'**
  String get adultMissing;

  /// No description provided for @notifTitle.
  ///
  /// In fr, this message translates to:
  /// **'On vous prévient à chaque étape ?'**
  String get notifTitle;

  /// No description provided for @notifBody.
  ///
  /// In fr, this message translates to:
  /// **'Quand l\'association accepte, quand votre colis part, quand la photo arrive. Jamais plus d\'un message par jour, et jamais la nuit.'**
  String get notifBody;

  /// No description provided for @notifNewsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelles de Lia par e-mail'**
  String get notifNewsTitle;

  /// No description provided for @notifNewsSub.
  ///
  /// In fr, this message translates to:
  /// **'Une fois par mois. Facultatif.'**
  String get notifNewsSub;

  /// No description provided for @notifStatsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mesure d\'audience anonyme'**
  String get notifStatsTitle;

  /// No description provided for @notifStatsSub.
  ///
  /// In fr, this message translates to:
  /// **'Pour améliorer l\'app. Facultatif.'**
  String get notifStatsSub;

  /// No description provided for @notifAllow.
  ///
  /// In fr, this message translates to:
  /// **'Activer les notifications'**
  String get notifAllow;

  /// No description provided for @notifLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get notifLater;

  /// No description provided for @tabHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get tabHome;

  /// No description provided for @tabExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get tabExplore;

  /// No description provided for @tabNews.
  ///
  /// In fr, this message translates to:
  /// **'Actus'**
  String get tabNews;

  /// No description provided for @tabMe.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get tabMe;

  /// No description provided for @fabLabel.
  ///
  /// In fr, this message translates to:
  /// **'Faire un geste'**
  String get fabLabel;

  /// No description provided for @messages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @homeHello.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {name}'**
  String homeHello(String name);

  /// No description provided for @homeHelloGuest.
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get homeHelloGuest;

  /// No description provided for @guestRibbon.
  ///
  /// In fr, this message translates to:
  /// **'Vous découvrez Lia sans compte.'**
  String get guestRibbon;

  /// No description provided for @guestRibbonButton.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get guestRibbonButton;

  /// No description provided for @guestToast.
  ///
  /// In fr, this message translates to:
  /// **'Regardez librement. Le compte ne sera demandé qu\'au moment d\'aider.'**
  String get guestToast;

  /// No description provided for @needOfDay.
  ///
  /// In fr, this message translates to:
  /// **'Besoin du jour · {city}'**
  String needOfDay(String city);

  /// No description provided for @needHeroTitle.
  ///
  /// In fr, this message translates to:
  /// **'{count} {unit} pour {org}'**
  String needHeroTitle(int count, String unit, String org);

  /// No description provided for @needHeroProgress.
  ///
  /// In fr, this message translates to:
  /// **'{have} déjà proposés\nil en manque {missing}'**
  String needHeroProgress(int have, int missing);

  /// No description provided for @whatIsMissing.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui manque'**
  String get whatIsMissing;

  /// No description provided for @seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get seeAll;

  /// No description provided for @homeLoadError.
  ///
  /// In fr, this message translates to:
  /// **'L\'accueil n\'a pas pu se charger.'**
  String get homeLoadError;

  /// No description provided for @tour1.
  ///
  /// In fr, this message translates to:
  /// **'Voici un besoin réel, vérifié par notre équipe. Touchez « J\'aide » pour proposer ce qui manque.'**
  String get tour1;

  /// No description provided for @tour2.
  ///
  /// In fr, this message translates to:
  /// **'Cherchez par catégorie : fournitures, vêtements, hygiène, matériel numérique, savoir-faire.'**
  String get tour2;

  /// No description provided for @tour3.
  ///
  /// In fr, this message translates to:
  /// **'Le bouton jaune + : pour faire un geste à tout moment, depuis n\'importe quel écran.'**
  String get tour3;

  /// No description provided for @tour4.
  ///
  /// In fr, this message translates to:
  /// **'Dans « Moi » : vos dons, leur suivi étape par étape, vos reçus et les réglages.'**
  String get tour4;

  /// No description provided for @tourCounter.
  ///
  /// In fr, this message translates to:
  /// **'{n} / {total}'**
  String tourCounter(int n, int total);

  /// No description provided for @tourDone.
  ///
  /// In fr, this message translates to:
  /// **'C\'est compris'**
  String get tourDone;

  /// No description provided for @tourEndToast.
  ///
  /// In fr, this message translates to:
  /// **'Vous retrouverez cette visite dans Moi, puis Aide.'**
  String get tourEndToast;

  /// No description provided for @askAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pour aider, créez votre compte'**
  String get askAccountTitle;

  /// No description provided for @askAccountMeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre espace se crée avec votre compte'**
  String get askAccountMeTitle;

  /// No description provided for @askAccountBody.
  ///
  /// In fr, this message translates to:
  /// **'Une minute, sans mot de passe. L\'association saura qui remercier, et vous suivrez votre geste jusqu\'au bout.'**
  String get askAccountBody;

  /// No description provided for @assoEntryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Votre association et Lia'**
  String get assoEntryTitle;

  /// No description provided for @assoEntrySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Pour protéger les donateurs, notre équipe ajoute elle-même chaque association, après une visite sur place.'**
  String get assoEntrySubtitle;

  /// No description provided for @assoInvitedTitle.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai reçu une invitation'**
  String get assoInvitedTitle;

  /// No description provided for @assoInvitedBody.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe vous a envoyé un code par WhatsApp après la visite. Activez votre espace en deux minutes.'**
  String get assoInvitedBody;

  /// No description provided for @assoJoinTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nous voulons rejoindre Lia'**
  String get assoJoinTitle;

  /// No description provided for @assoJoinBody.
  ///
  /// In fr, this message translates to:
  /// **'Présentez-vous en quelques lignes. Nous vous rappelons pour organiser une visite.'**
  String get assoJoinBody;

  /// No description provided for @assoAlreadyActive.
  ///
  /// In fr, this message translates to:
  /// **'Espace déjà activé ?'**
  String get assoAlreadyActive;

  /// No description provided for @assoContactContext.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre Lia'**
  String get assoContactContext;

  /// No description provided for @assoContactTitle.
  ///
  /// In fr, this message translates to:
  /// **'Présentez votre association'**
  String get assoContactTitle;

  /// No description provided for @assoContactSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Quelques lignes suffisent. Nous vous rappelons sous 7 jours.'**
  String get assoContactSubtitle;

  /// No description provided for @assoNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'association'**
  String get assoNameLabel;

  /// No description provided for @assoNamePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple : Foyer Saint-Joseph'**
  String get assoNamePlaceholder;

  /// No description provided for @assoKindLabel.
  ///
  /// In fr, this message translates to:
  /// **'C\'est plutôt'**
  String get assoKindLabel;

  /// No description provided for @assoKindOrphanage.
  ///
  /// In fr, this message translates to:
  /// **'Orphelinat'**
  String get assoKindOrphanage;

  /// No description provided for @assoKindDayCentre.
  ///
  /// In fr, this message translates to:
  /// **'Centre d\'accueil'**
  String get assoKindDayCentre;

  /// No description provided for @assoKindAssociation.
  ///
  /// In fr, this message translates to:
  /// **'Association de quartier'**
  String get assoKindAssociation;

  /// No description provided for @assoKindNgo.
  ///
  /// In fr, this message translates to:
  /// **'ONG'**
  String get assoKindNgo;

  /// No description provided for @assoCityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ville et quartier'**
  String get assoCityLabel;

  /// No description provided for @assoCityPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple : Porto-Novo, Ouando'**
  String get assoCityPlaceholder;

  /// No description provided for @assoLeadLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom et votre rôle'**
  String get assoLeadLabel;

  /// No description provided for @assoLeadPlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'Par exemple : Père Anselme, responsable'**
  String get assoLeadPlaceholder;

  /// No description provided for @assoPhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Votre téléphone'**
  String get assoPhoneLabel;

  /// No description provided for @assoPhoneHelp.
  ///
  /// In fr, this message translates to:
  /// **'De préférence un numéro WhatsApp.'**
  String get assoPhoneHelp;

  /// No description provided for @assoPhoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Il manque des chiffres. Au Bénin, par exemple : 01 97 12 34 56'**
  String get assoPhoneInvalid;

  /// No description provided for @assoMessageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Qui accueillez-vous, et de quoi avez-vous besoin ?'**
  String get assoMessageLabel;

  /// No description provided for @assoMessagePlaceholder.
  ///
  /// In fr, this message translates to:
  /// **'En quelques mots'**
  String get assoMessagePlaceholder;

  /// No description provided for @assoFieldMissing.
  ///
  /// In fr, this message translates to:
  /// **'Nous en avons besoin pour vous rappeler.'**
  String get assoFieldMissing;

  /// No description provided for @assoSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer ma demande'**
  String get assoSend;

  /// No description provided for @assoSentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Merci, nous vous rappelons.'**
  String get assoSentTitle;

  /// No description provided for @assoSentStep1.
  ///
  /// In fr, this message translates to:
  /// **'Un appel de notre équipe, sous 7 jours'**
  String get assoSentStep1;

  /// No description provided for @assoSentStep2.
  ///
  /// In fr, this message translates to:
  /// **'Une visite sur place, avec la responsable'**
  String get assoSentStep2;

  /// No description provided for @assoSentStep3.
  ///
  /// In fr, this message translates to:
  /// **'Un message WhatsApp avec votre code pour activer votre espace'**
  String get assoSentStep3;

  /// No description provided for @assoSentBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get assoSentBack;

  /// No description provided for @adminTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lia · Équipe'**
  String get adminTitle;

  /// No description provided for @adminSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Le back-office de l\'équipe Lia arrive en phase 9.'**
  String get adminSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
