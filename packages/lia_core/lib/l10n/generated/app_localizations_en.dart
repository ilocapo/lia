// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Lia';

  @override
  String get back => 'Back';

  @override
  String get continueLabel => 'Continue';

  @override
  String get retry => 'Try again';

  @override
  String get optional => 'optional';

  @override
  String get offlineMessage =>
      'No connection right now. Check your network, then try again.';

  @override
  String get genericError => 'That didn\'t work. Please try again in a moment.';

  @override
  String get comingSoon => 'This screen is coming soon.';

  @override
  String get brandTagline => 'Every gesture counts, at your own pace.';

  @override
  String get splashGetStarted => 'Commencer · Get started';

  @override
  String get splashSkipHint => 'Tap the screen to skip';

  @override
  String get languageTitle => 'Your language';

  @override
  String get languageSubtitle =>
      'Choisissez votre langue · You can change everything later.';

  @override
  String get languageFrenchHint => 'Continuer en français';

  @override
  String get languageEnglishHint => 'Continue in English';

  @override
  String get languageFonHint => 'Soon: Lia guides you out loud in Fon';

  @override
  String get soonBadge => 'Soon';

  @override
  String get fonSheetTitle => 'Fon is coming soon';

  @override
  String get fonSheetBody =>
      'We are preparing an assistant that will read every screen out loud in Fon, for people who would rather listen than read. Until then, the app is shown in French.';

  @override
  String get fonSheetYes => 'Continue in French, and let me know';

  @override
  String get fonSheetNo => 'Close';

  @override
  String get fonChosen =>
      'Fon audio guide requested. We will let you know as soon as it is ready; until then, the app is in French.';

  @override
  String get countryQuestion => 'Where do you live?';

  @override
  String get countryOther => 'Other country';

  @override
  String get textSizeLabel => 'Text size';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get welcomeEyebrow => 'Welcome to Lia';

  @override
  String get welcomeTitle => 'Real needs, gestures that count.';

  @override
  String get welcomeBody =>
      'Orphanages and local associations in Benin, each one visited by our team. See exactly what they need and help however you can, from near or far.';

  @override
  String get welcomeCreateAccount => 'Create my account';

  @override
  String get welcomeHaveAccount => 'I already have an account';

  @override
  String get welcomeGuest => 'Look around first';

  @override
  String get welcomeAssociation => 'Are you an association?';

  @override
  String get installTitle => 'Keep Lia on your phone';

  @override
  String get installBody =>
      'Add Lia to your home screen: you find it again in one tap, like an app. Nothing to download from a store.';

  @override
  String get installButton => 'Install Lia';

  @override
  String get installLater => 'Later';

  @override
  String get installIosSafari =>
      'On iPhone, this is done from Safari. Open Lia in Safari to continue.';

  @override
  String get installIosStep1 =>
      'Tap the Share button, at the bottom of the screen.';

  @override
  String get installIosStep2 => 'Scroll down, then tap “Add to Home Screen”.';

  @override
  String get installIosStep3 => 'Tap “Add”, at the top right.';

  @override
  String get installAndroidStep1 =>
      'Tap the three dots of the menu, at the top right.';

  @override
  String get installAndroidStep2 =>
      'Tap “Install app” or “Add to Home screen”.';

  @override
  String get installOtherBody =>
      'In your browser\'s menu, choose “Install Lia” or “Add to Home screen”.';

  @override
  String get installDoneTitle => 'All done!';

  @override
  String get installDoneBody =>
      'Lia is on your home screen. Open it from there whenever you like.';

  @override
  String installStepNumber(int number) {
    return 'Step $number';
  }

  @override
  String get demoNote =>
      'Demo version: the associations and needs shown are examples.';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get exploreSearchHint => 'A need, a city…';

  @override
  String get exploreSearchClear => 'Clear the search';

  @override
  String get exploreAllCities => 'All of Benin';

  @override
  String get exploreVerifiedOnly => 'Verified on site only';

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
  String get verifiedBadge => 'Verified';

  @override
  String get visitPlanned => 'Visit planned';

  @override
  String exploreEmptyTitle(String query) {
    return 'Nothing for “$query”';
  }

  @override
  String get exploreEmptyFilters => 'these filters';

  @override
  String get exploreEmptyBody =>
      'No verified association is asking for this right now. Widen the search, or come back soon: needs change every week.';

  @override
  String get exploreWiden => 'All of Benin, no filter';

  @override
  String get exploreErrorTitle => 'The connection is not working';

  @override
  String get exploreErrorBody =>
      'The associations could not be shown. Your filters are kept, try again whenever you like.';

  @override
  String get orgTabNeeds => 'Needs';

  @override
  String get orgTabAbout => 'About';

  @override
  String orgHosts(String who) {
    return 'hosts $who';
  }

  @override
  String orgVerifiedOn(String date) {
    return 'Visited and verified on $date';
  }

  @override
  String get orgVerifiedHow => 'Our team went there in person. How we verify';

  @override
  String get orgPending =>
      'Verification in progress: our team is visiting soon. Until then, donations are not open yet.';

  @override
  String orgHelp(String short) {
    return 'Help $short';
  }

  @override
  String orgNeedsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count needs',
      one: '1 need',
    );
    return '$_temp0';
  }

  @override
  String get orgUrgent => 'Priority';

  @override
  String orgReceived(int have, int want) {
    return '$have of $want received';
  }

  @override
  String get orgHostsLabel => 'Hosts';

  @override
  String get orgSince => 'Since';

  @override
  String get orgTeam => 'Team';

  @override
  String get orgLead => 'Lead';

  @override
  String get orgDoes => 'What they do';

  @override
  String get orgNoNeeds => 'No need published right now. Come back soon.';

  @override
  String get orgNotFound =>
      'This association does not exist or is no longer visible.';

  @override
  String get orgBack => 'Back to Explore';

  @override
  String get linkDoneTitle => 'The link is made.';

  @override
  String linkDoneBody(String name, String detail) {
    return 'Thank you, $name. $detail';
  }

  @override
  String get linkFollow => 'Track my parcel';

  @override
  String get linkStepSent => 'Proposal sent';

  @override
  String get linkStepDrop => 'Drop-off at the relay point';

  @override
  String get linkStepDepart => 'Leaving for Benin';

  @override
  String get linkStepDelivered => 'Handed to the association';

  @override
  String get trustTitle => 'How we verify associations';

  @override
  String get trustSub =>
      'No association appears on Lia without going through these four steps.';

  @override
  String get trustStep1Title => 'The file';

  @override
  String get trustStep1Body =>
      'Approval from the Ministry of Social Affairs or registration receipt, and the manager\'s ID.';

  @override
  String get trustStep2Title => 'The call';

  @override
  String get trustStep2Body =>
      'A member of our team calls the manager and a person from the neighbourhood who knows her.';

  @override
  String get trustStep3Title => 'The visit';

  @override
  String get trustStep3Body =>
      'We visit the premises, meet the team and check every published need.';

  @override
  String get trustStep4Title => 'The follow-up';

  @override
  String get trustStep4Body =>
      'Needs are reviewed every month. Every money donation must be justified by an invoice within 7 days.';

  @override
  String get trustTip =>
      'If an association does not respect these rules, it is suspended and the donors concerned are told.';

  @override
  String guideStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get guideSkip => 'Skip';

  @override
  String get guideNext => 'Next';

  @override
  String get guidePrevious => 'Previous step';

  @override
  String get guideListen => 'Listen to this step';

  @override
  String get guideStopListening => 'Stop reading';

  @override
  String get guide1Title => 'What is Lia?';

  @override
  String get guide1Body =>
      'Lia connects you with orphanages and associations in Benin. Our team has visited every one of them.';

  @override
  String get guide2Title => 'Choose a need';

  @override
  String get guide2Body =>
      'Each association says exactly what it needs, and how many. The thread shows what has already arrived. Tap \"I\'ll help\" to offer.';

  @override
  String get guide3Title => 'Give an item or money';

  @override
  String get guide3Body =>
      'You choose. For an item, the app tells you where and when to drop it off. For money, you pay the way you usually do.';

  @override
  String get guide4Title => 'Follow every step';

  @override
  String get guide4Body =>
      'We let you know by email or WhatsApp at each step. At the end, the association sends you a photo of what it received.';

  @override
  String get guide5Title => 'You are protected';

  @override
  String get guide5Body =>
      'Verified associations, a receipt for every money gift, and a real person to help whenever you need it.';

  @override
  String get guideNeedExample => 'Large notebooks';

  @override
  String get guideOrgExample => 'Les Colombes, Abomey-Calavi';

  @override
  String get helpButton => 'I\'ll help';

  @override
  String get guideAnItem => 'An item';

  @override
  String get guideItemBenin => 'At the drop-off point, or by hand';

  @override
  String get guideItemTogo => 'Parcel by coach from Lomé';

  @override
  String get guideItemAbroad => 'Group parcel or a traveller\'s suitcase';

  @override
  String get guideMoney => 'Money';

  @override
  String get guideMoneyAbroad => 'Card, Apple Pay, Google Pay';

  @override
  String get trackOffered => 'Offered';

  @override
  String get trackAccepted => 'Accepted by the association';

  @override
  String get trackDroppedOff => 'Dropped off';

  @override
  String get trackPhoto => 'Photo on arrival';

  @override
  String get guideVerified => 'Visited and verified';

  @override
  String get guideVerifiedSub => 'by our team, on site';

  @override
  String get guideReceipt => 'Receipt within 7 days';

  @override
  String get guideReceiptSub => 'for every money gift';

  @override
  String get guideAdvisor => 'An advisor on WhatsApp';

  @override
  String get signInTitleSignup => 'Create your account';

  @override
  String get signInSubSignup =>
      'Pick whatever is easiest for you. No password.';

  @override
  String get signInTitleLogin => 'Good to see you again';

  @override
  String get signInSubLogin => 'Sign in the same way as last time.';

  @override
  String get signInTitleAsso => 'Your association space';

  @override
  String get signInSubAsso =>
      'Sign in with the manager\'s email address, the one that received the invitation code.';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithFacebook => 'Continue with Facebook';

  @override
  String get signInOrEmail => 'or with your email address';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailPlaceholder => 'name@example.com';

  @override
  String get emailHelp => 'We will email you a 6-digit code.';

  @override
  String get emailMissing => 'Enter your email address to get the code.';

  @override
  String get emailInvalid => 'Check the address. For example: name@example.com';

  @override
  String get sendCode => 'Send me the code';

  @override
  String get legalPrefix => 'By continuing, you accept our ';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get legalAnd => ' and our ';

  @override
  String get legalPrivacy => 'Privacy policy';

  @override
  String get legalSuffix => '. Lia is for people aged 18 and over.';

  @override
  String get alreadyAccount => 'Already have an account?';

  @override
  String get signInLink => 'Sign in';

  @override
  String get noAccountYet => 'No account yet?';

  @override
  String get createAccountLink => 'Create one';

  @override
  String get tooManyRequests =>
      'Too many requests at once. Wait a minute, then try again.';

  @override
  String get codeTitle => 'Enter the code';

  @override
  String codeSubtitle(String email) {
    return 'Emailed to $email.';
  }

  @override
  String codeDigit(int n) {
    return 'Digit $n';
  }

  @override
  String get codeWrong =>
      'This code doesn\'t match. Check the email, or ask for a new code.';

  @override
  String codeResendIn(String time) {
    return 'Nothing yet? New code in $time';
  }

  @override
  String get codeResend => 'Send a new code';

  @override
  String get codeResent => 'New code sent.';

  @override
  String get codeCheckSpam => 'Check your spam folder too.';

  @override
  String get codeLocalHint =>
      'Test version: emails arrive in Mailpit (http://localhost:54324 on the Mac).';

  @override
  String get profileTitle => 'Nice to meet you';

  @override
  String get profileSubtitle => 'Two quick questions, that\'s all.';

  @override
  String get firstNameLabel => 'Your first name';

  @override
  String get firstNamePlaceholder => 'For example: Ayaba';

  @override
  String get firstNameHelp => 'Associations will thank you by your first name.';

  @override
  String get firstNameMissing =>
      'Tell us your first name: that\'s how associations will thank you.';

  @override
  String get cityLabel => 'Your city';

  @override
  String get cityPlaceholder => 'For example: Paris';

  @override
  String get adultLabel => 'I am 18 or older';

  @override
  String get adultMissing =>
      'Lia is for people aged 18 and over. Tick the box if that\'s you.';

  @override
  String get notifTitle => 'Shall we keep you posted?';

  @override
  String get notifBody =>
      'When the association accepts, when your parcel leaves, when the photo arrives. Never more than one message a day, never at night.';

  @override
  String get notifNewsTitle => 'News from Lia by email';

  @override
  String get notifNewsSub => 'Once a month. Optional.';

  @override
  String get notifStatsTitle => 'Anonymous usage statistics';

  @override
  String get notifStatsSub => 'To improve the app. Optional.';

  @override
  String get notifAllow => 'Turn on notifications';

  @override
  String get notifLater => 'Not now';

  @override
  String get tabHome => 'Home';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabNews => 'News';

  @override
  String get tabMe => 'Me';

  @override
  String get fabLabel => 'Help now';

  @override
  String get messages => 'Messages';

  @override
  String get notifications => 'Notifications';

  @override
  String homeHello(String name) {
    return 'Hello $name';
  }

  @override
  String get homeHelloGuest => 'Hello';

  @override
  String get guestRibbon => 'You are looking around without an account.';

  @override
  String get guestRibbonButton => 'Create account';

  @override
  String get guestToast =>
      'Look around freely. We\'ll only ask for an account when you want to help.';

  @override
  String needOfDay(String city) {
    return 'Need of the day · $city';
  }

  @override
  String needHeroTitle(int count, String unit, String org) {
    return '$count $unit for $org';
  }

  @override
  String needHeroProgress(int have, int missing) {
    return '$have already offered\n$missing still missing';
  }

  @override
  String get whatIsMissing => 'What\'s missing';

  @override
  String get seeAll => 'See all';

  @override
  String get homeLoadError => 'The home screen could not load.';

  @override
  String get tour1 =>
      'This is a real need, checked by our team. Tap \"I\'ll help\" to offer what\'s missing.';

  @override
  String get tour2 =>
      'Browse by category: school supplies, clothes, hygiene, digital, skills.';

  @override
  String get tour3 => 'The yellow + button: help at any time, from any screen.';

  @override
  String get tour4 =>
      'In \"Me\": your gifts, step-by-step tracking, receipts and settings.';

  @override
  String tourCounter(int n, int total) {
    return '$n / $total';
  }

  @override
  String get tourDone => 'Got it';

  @override
  String get tourEndToast => 'You can replay this tour from Me, then Help.';

  @override
  String get askAccountTitle => 'To help, create your account';

  @override
  String get askAccountMeTitle => 'Your space comes with your account';

  @override
  String get askAccountBody =>
      'One minute, no password. The association will know whom to thank, and you can follow your gift all the way.';

  @override
  String get assoEntryTitle => 'Your association and Lia';

  @override
  String get assoEntrySubtitle =>
      'To protect donors, our team adds every association itself, after a visit on site.';

  @override
  String get assoInvitedTitle => 'I received an invitation';

  @override
  String get assoInvitedBody =>
      'Our team sent you a code on WhatsApp after the visit. Activate your space in two minutes.';

  @override
  String get assoJoinTitle => 'We want to join Lia';

  @override
  String get assoJoinBody =>
      'Introduce yourselves in a few lines. We will call you back to arrange a visit.';

  @override
  String get assoAlreadyActive => 'Space already activated?';

  @override
  String get assoContactContext => 'Join Lia';

  @override
  String get assoContactTitle => 'Tell us about your association';

  @override
  String get assoContactSubtitle =>
      'A few lines are enough. We will call you back within 7 days.';

  @override
  String get assoNameLabel => 'Name of the association';

  @override
  String get assoNamePlaceholder => 'For example: Foyer Saint-Joseph';

  @override
  String get assoKindLabel => 'It is rather';

  @override
  String get assoKindOrphanage => 'Orphanage';

  @override
  String get assoKindDayCentre => 'Day centre';

  @override
  String get assoKindAssociation => 'Local association';

  @override
  String get assoKindNgo => 'NGO';

  @override
  String get assoCityLabel => 'Town and neighbourhood';

  @override
  String get assoCityPlaceholder => 'For example: Porto-Novo, Ouando';

  @override
  String get assoLeadLabel => 'Your name and role';

  @override
  String get assoLeadPlaceholder => 'For example: Father Anselme, manager';

  @override
  String get assoPhoneLabel => 'Your phone';

  @override
  String get assoPhoneHelp => 'A WhatsApp number if possible.';

  @override
  String get assoPhoneInvalid =>
      'Some digits are missing. In Benin, for example: 01 97 12 34 56';

  @override
  String get assoMessageLabel => 'Who do you welcome, and what do you need?';

  @override
  String get assoMessagePlaceholder => 'In a few words';

  @override
  String get assoFieldMissing => 'We need this to call you back.';

  @override
  String get assoSend => 'Send my request';

  @override
  String get assoSentTitle => 'Thank you, we will call you back.';

  @override
  String get assoSentStep1 => 'A call from our team, within 7 days';

  @override
  String get assoSentStep2 => 'A visit on site, with the manager';

  @override
  String get assoSentStep3 =>
      'A WhatsApp message with your code to activate your space';

  @override
  String get assoSentBack => 'Back to the start';

  @override
  String get adminTitle => 'Lia · Team';

  @override
  String get adminSubtitle => 'The Lia team back-office arrives in phase 9.';
}
