import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'install_environment.dart';

InstallEnvironment createInstallEnvironment() => _WebEnvironment();

/// The browser event `beforeinstallprompt` is captured in web/index.html as
/// `window.__liaInstallPrompt` (it fires before the app has started).
class _WebEnvironment extends InstallEnvironment {
  _WebEnvironment() {
    void notify(web.Event _) => _changes.add(null);
    web.window.addEventListener('lia-install-available', notify.toJS);
    web.window.addEventListener('appinstalled', notify.toJS);
  }

  final _changes = StreamController<void>.broadcast();

  String get _userAgent => web.window.navigator.userAgent;

  @override
  bool get isWeb => true;

  @override
  bool get isStandalone {
    if (web.window.matchMedia('(display-mode: standalone)').matches) {
      return true;
    }
    // Safari on iPhone: `navigator.standalone`.
    final nav = web.window.navigator as JSObject;
    return nav.getProperty<JSAny?>('standalone'.toJS).dartify() == true;
  }

  @override
  InstallPlatform get platform {
    final ua = _userAgent;
    final ipadAsMac =
        ua.contains('Macintosh') && web.window.navigator.maxTouchPoints > 1;
    if (RegExp(r'iPhone|iPad|iPod').hasMatch(ua) || ipadAsMac) {
      return InstallPlatform.ios;
    }
    if (ua.contains('Android')) return InstallPlatform.android;
    return InstallPlatform.other;
  }

  @override
  bool get isIosSafari =>
      platform == InstallPlatform.ios &&
      !RegExp(r'CriOS|FxiOS|EdgiOS|OPiOS').hasMatch(_userAgent);

  JSObject? get _event => (web.window as JSObject).getProperty<JSObject?>(
    '__liaInstallPrompt'.toJS,
  );

  @override
  bool get canPrompt => _event != null;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<bool> prompt() async {
    final event = _event;
    if (event == null) return false;
    // A prompt can be used only once.
    (web.window as JSObject).setProperty('__liaInstallPrompt'.toJS, null);
    event.callMethod<JSAny?>('prompt'.toJS);
    final choice = await event
        .getProperty<JSPromise<JSObject>>('userChoice'.toJS)
        .toDart;
    final outcome = choice.getProperty<JSString?>('outcome'.toJS)?.toDart;
    _changes.add(null);
    return outcome == 'accepted';
  }
}
