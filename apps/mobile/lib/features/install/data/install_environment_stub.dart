import 'install_environment.dart';

/// iOS, Android and tests: the app is already installed, nothing to offer.
InstallEnvironment createInstallEnvironment() => const _NativeEnvironment();

class _NativeEnvironment extends InstallEnvironment {
  const _NativeEnvironment();

  @override
  bool get isWeb => false;
  @override
  bool get isStandalone => true;
  @override
  InstallPlatform get platform => InstallPlatform.other;
  @override
  bool get isIosSafari => false;
  @override
  bool get canPrompt => false;
  @override
  Stream<void> get changes => const Stream.empty();
  @override
  Future<bool> prompt() async => false;
}
