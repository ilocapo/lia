import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'install_environment_stub.dart'
    if (dart.library.js_interop) 'install_environment_web.dart';

/// Where the app runs, for the "install Lia on your phone" screen.
enum InstallPlatform { ios, android, other }

/// What the browser tells us about installing the web app. Faked in tests.
abstract class InstallEnvironment {
  const InstallEnvironment();

  /// Running in the browser (not as an iOS or Android app).
  bool get isWeb;

  /// Already opened from the home screen: nothing to offer.
  bool get isStandalone;

  InstallPlatform get platform;

  /// iPhone or iPad with Safari: the only browser that has Share > Add to Home
  /// Screen in the way the screen explains.
  bool get isIosSafari;

  /// Chrome (Android) offers its own install button.
  bool get canPrompt;

  /// Fires when [canPrompt] or the installed state changes.
  Stream<void> get changes;

  /// Opens the browser's install dialog. True if the person accepted.
  Future<bool> prompt();

  /// The install screen makes sense here.
  bool get canOffer => isWeb && !isStandalone;
}

final installEnvironmentProvider = Provider<InstallEnvironment>(
  (ref) => createInstallEnvironment(),
);
