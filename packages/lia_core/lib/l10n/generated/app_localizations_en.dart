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
  String linkDoneBodyAnon(String detail) {
    return 'Thank you. $detail';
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
  String helpContext(String org) {
    return 'For $org';
  }

  @override
  String get helpTitle => 'How would you like to help?';

  @override
  String get helpSub => 'Every gesture counts just as much.';

  @override
  String get helpObjectTitle => 'Give an object';

  @override
  String get helpObjectBody =>
      'Notebooks, clothes, equipment: what is really missing, new or in very good condition.';

  @override
  String get helpMoneyTitle => 'Give money';

  @override
  String get helpMoneyBody =>
      'The association buys exactly what is needed, and sends you the invoice and a photo.';

  @override
  String get helpMonthlyTitle => 'Help every month';

  @override
  String get helpMonthlyBody => 'Schooling, monthly parcel, support';

  @override
  String get helpTimeTitle => 'Give your time';

  @override
  String get helpTimeBody => 'Remotely or on site';

  @override
  String get helpGroupTitle => 'Help together';

  @override
  String get helpGroupBody =>
      'Start a collection with your family, friends or colleagues';

  @override
  String get giveStepWhat => 'What';

  @override
  String get giveStepHow => 'How';

  @override
  String get giveStepWhen => 'When';

  @override
  String get giveStepDeparture => 'Departure';

  @override
  String get giveStepReview => 'Review';

  @override
  String giveStepOf(int n, int total) {
    return 'Step $n of $total';
  }

  @override
  String get giveWhatTitle => 'What can you give?';

  @override
  String giveMissing(int count) {
    return '$count still missing';
  }

  @override
  String get giveLess => 'One less';

  @override
  String get giveMore => 'One more';

  @override
  String get giveOther => '+ Offer something else';

  @override
  String get giveOtherTitle => 'What else would you like to give?';

  @override
  String get giveOtherHint => 'E.g. a pencil case';

  @override
  String get giveAdd => 'Add';

  @override
  String get giveRemove => 'Remove';

  @override
  String get giveCondition => 'Condition of the items';

  @override
  String get giveNew => 'New';

  @override
  String get giveGood => 'Very good condition';

  @override
  String giveItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String giveKgApprox(int kg) {
    return '≈ $kg kg';
  }

  @override
  String get giveHowTitle => 'How will your items travel?';

  @override
  String get modeRelayTitle => 'At the Lia relay point in Fidjrossè';

  @override
  String get modeRelayBody =>
      'Open Monday to Saturday, 9 am to 6 pm. Our team delivers to the association every Thursday.';

  @override
  String get modeInPersonTitle => 'I hand it over myself';

  @override
  String get modeInPersonBody =>
      'At the association, at a time agreed with the manager.';

  @override
  String get modeGroupedTitle => 'Grouped parcel from France';

  @override
  String get modeGroupedBody =>
      'You drop your parcel at a partner point (Paris, Lyon, Marseille, Brussels). It flies with the others, once a month.';

  @override
  String get modeSuitcaseTitle => 'Solidarity suitcase';

  @override
  String get modeSuitcaseBody =>
      'A traveller going to Benin carries your items in their spare kilos. Free.';

  @override
  String get modeCoachTitle => 'Parcel by coach from Lomé';

  @override
  String get modeCoachBody =>
      'You drop it at the Agbalépédogan coach station. It arrives the next day at the Cotonou relay.';

  @override
  String get modeTripTitle => 'I am coming to Benin';

  @override
  String get modeTripBody =>
      'You hand over your items yourself during your stay, by appointment.';

  @override
  String get giveHowTip =>
      'Transport costs are shown before you confirm. The solidarity suitcase is free.';

  @override
  String get giveDepartureTitle => 'Choose a departure';

  @override
  String get giveDepSubGrouped =>
      'One flight a month, and a container every quarter for large volumes.';

  @override
  String get giveDepSubSuitcase =>
      'Travellers going to Benin who offer their spare kilos.';

  @override
  String get giveDepSubCoach => 'The coach leaves Lomé twice a week.';

  @override
  String get giveDeposit => 'Drop-off';

  @override
  String get giveDeparture => 'Departure';

  @override
  String get giveArrival => 'Arrival';

  @override
  String giveDepositBefore(String date) {
    return 'Drop off before $date';
  }

  @override
  String get giveFree => 'Free';

  @override
  String givePerKg(String price) {
    return '$price per kilo';
  }

  @override
  String givePerParcel(String price) {
    return '$price per parcel';
  }

  @override
  String get giveDropTitle => 'Where to drop your parcel?';

  @override
  String giveDropSub(String date) {
    return 'Drop it off before $date.';
  }

  @override
  String giveMeetTitle(String who) {
    return 'Meet $who';
  }

  @override
  String giveMeetSub(String route, String date, String who, String deadline) {
    return '$route · $date. $who will write to you to set a meeting before $deadline.';
  }

  @override
  String get giveMeetNote => 'Exact place agreed by message';

  @override
  String get giveWeight => 'Estimated weight';

  @override
  String get giveWeightSub => 'Calculated from your items, you can change it';

  @override
  String get giveLessKg => 'Less';

  @override
  String get giveMoreKg => 'More';

  @override
  String get giveTransport => 'Transport contribution';

  @override
  String get giveTransportFree => 'The traveller asks for nothing';

  @override
  String get giveTransportFlat => 'One price per parcel, paid at the counter';

  @override
  String giveTransportKg(int kg, String price) {
    return '$kg kg × $price, paid at drop-off by card or cash';
  }

  @override
  String get giveToPrepare => 'To prepare';

  @override
  String get giveTodo1 => 'A closed box or bag, 20 kg at most';

  @override
  String get giveTodo2 =>
      'The code written on the box: we give it to you at the end';

  @override
  String get giveTodo3 => 'No liquids, medicines, batteries or food';

  @override
  String get giveTripTitle => 'When are you coming to Benin?';

  @override
  String get giveTripSub =>
      'The association will suggest a meeting during your stay.';

  @override
  String get giveArrivalDate => 'Arrival';

  @override
  String get giveDepartureDate => 'Departure';

  @override
  String get giveTripTip =>
      'During the holidays, tell us early: many families come in December.';

  @override
  String get giveWhenDropTitle => 'When can you drop it off?';

  @override
  String get giveWhenVisitTitle => 'When can you come by?';

  @override
  String get giveWhenRelaySub => 'Fidjrossè relay point';

  @override
  String get giveWhenVisitSub =>
      'At the association. The manager confirms within 24 hours.';

  @override
  String get giveDay => 'Day';

  @override
  String get giveMoment => 'Time';

  @override
  String get giveMorning => 'In the morning, 9 am to 12 pm';

  @override
  String get giveMorningSub => 'The team is there all the time';

  @override
  String get giveAfternoon => 'In the afternoon, 2 pm to 6 pm';

  @override
  String get giveAfternoonSub => 'A bit busier at the end of the day';

  @override
  String get giveReminderTip => 'We send you a reminder the day before.';

  @override
  String get giveToday => 'Today';

  @override
  String get giveReviewTitle => 'All good?';

  @override
  String get giveRowWhat => 'What';

  @override
  String get giveRowHow => 'How';

  @override
  String get giveRowWhen => 'When';

  @override
  String get giveRowDrop => 'Drop-off';

  @override
  String get giveEdit => 'Edit';

  @override
  String get giveDuringStay => 'During your stay';

  @override
  String giveStayDates(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get giveDeliveredThursday =>
      'Delivered to the association every Thursday';

  @override
  String giveTransportSummary(String cost) {
    return 'transport $cost';
  }

  @override
  String get giveCommitDrop =>
      'I commit to dropping these items off in time for the chosen departure. If something comes up, I will tell the association.';

  @override
  String get giveCommitCome =>
      'I commit to bringing these items to the chosen place and time. If something comes up, I will tell the association.';

  @override
  String get giveSend => 'Send my offer';

  @override
  String get giveSendError =>
      'Your offer could not be sent and nothing was saved. Would you like to try again?';

  @override
  String giveDoneDetail(String org, String what) {
    return '$org has received your offer: $what. The manager replies within 24 hours.';
  }

  @override
  String get giveDoneStepConfirm => 'The association confirms your offer';

  @override
  String get giveDoneStepDropLocal => 'You drop it off, we give you a code';

  @override
  String giveDoneStepDropAbroad(String date) {
    return 'You drop your parcel before $date';
  }

  @override
  String get giveDoneStepPhoto => 'You get the photo on arrival';

  @override
  String get giveNoItems => 'No items';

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
