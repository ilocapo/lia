/// Route paths. The full screen ↔ route map is in docs/ECRANS.md.
abstract final class Routes {
  static const splash = '/splash';
  static const language = '/language';
  static const welcome = '/welcome';
  static const guide = '/guide';
  static const install = '/install';
  static const signIn = '/sign-in';
  static const signInCode = '/sign-in/code';
  static const signInProfile = '/sign-in/profile';
  static const signInNotifications = '/sign-in/notifications';

  static const home = '/home';
  static const explore = '/explore';
  static const news = '/news';
  static const me = '/me';
  static const helpNow = '/help-now';
  static const messages = '/messages';
  static const notifications = '/notifications';
  static String association(String slug) => '/a/$slug';
  static String help(String slug) => '/a/$slug/help';
  static String give(String slug) => '/a/$slug/give';
  static String giveDone(String slug) => '/a/$slug/give/done';
  static String tracking(String code) => '/tracking/$code';
  static const monthly = '/monthly';
  static const volunteer = '/volunteer';
  static const newCollection = '/c/new';
  static const trust = '/trust';

  static const associationEntry = '/association';
  static const associationJoin = '/association/join';
  static const associationJoinSent = '/association/join/sent';
  static const associationActivate = '/association/activate';

  static const legalTerms = '/legal/terms';
  static const legalPrivacy = '/legal/privacy';

  /// Reachable without an account and without guest mode.
  static const _entry = [
    splash,
    language,
    welcome,
    guide,
    install,
    signIn,
    associationEntry,
    '/legal',
  ];

  static bool isEntry(String location) =>
      _entry.any((p) => location == p || location.startsWith('$p/'));

  /// Screens of the entry journey a signed-in person no longer needs.
  static bool isSignInJourney(String location) =>
      location == splash ||
      location == language ||
      location == welcome ||
      location == guide ||
      location == signIn ||
      location == signInCode;

  /// Need an account (guests are asked to sign in first).
  static bool needsAccount(String location) => [
    me,
    helpNow,
    messages,
    notifications,
  ].any((p) => location == p || location.startsWith('$p/'));
}
