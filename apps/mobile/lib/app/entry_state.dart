import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';

/// Which door the person took on the sign-in screen.
enum SignInMode { signup, login, association }

/// Where the person is in the entry journey (stored on the phone).
@immutable
class EntryState {
  const EntryState({
    this.guest = false,
    this.notificationsAsked = false,
    this.tourPending = false,
    this.pendingRoute,
    this.mode = SignInMode.signup,
    this.email,
    this.fromGuest = false,
    this.onboarding = false,
  });

  /// "Découvrir sans compte": browsing without an account (Apple 5.1.1).
  final bool guest;

  /// The notification explanation screen was shown on this phone.
  final bool notificationsAsked;

  /// The guided tour of the home screen is still to show (new accounts only).
  final bool tourPending;

  /// Where to go back after signing in (the place where the person wanted to help).
  final String? pendingRoute;

  final SignInMode mode;

  /// E-mail the code was sent to.
  final String? email;

  /// Came from guest mode: no guide, no tour, straight back to [pendingRoute].
  final bool fromGuest;

  /// A new account is being welcomed (notifications screen still to show).
  final bool onboarding;

  EntryState copyWith({
    bool? guest,
    bool? notificationsAsked,
    bool? tourPending,
    String? Function()? pendingRoute,
    SignInMode? mode,
    String? email,
    bool? fromGuest,
    bool? onboarding,
  }) => EntryState(
    guest: guest ?? this.guest,
    notificationsAsked: notificationsAsked ?? this.notificationsAsked,
    tourPending: tourPending ?? this.tourPending,
    pendingRoute: pendingRoute != null ? pendingRoute() : this.pendingRoute,
    mode: mode ?? this.mode,
    email: email ?? this.email,
    fromGuest: fromGuest ?? this.fromGuest,
    onboarding: onboarding ?? this.onboarding,
  );
}

final entryStateProvider = NotifierProvider<EntryNotifier, EntryState>(
  EntryNotifier.new,
);

class EntryNotifier extends Notifier<EntryState> {
  static const _kGuest = 'entry.guest';
  static const _kNotif = 'entry.notificationsAsked';
  static const _kTour = 'entry.tourPending';

  @override
  EntryState build() {
    final p = ref.watch(sharedPreferencesProvider);
    return EntryState(
      guest: p.getBool(_kGuest) ?? false,
      notificationsAsked: p.getBool(_kNotif) ?? false,
      tourPending: p.getBool(_kTour) ?? false,
    );
  }

  void _save() {
    final p = ref.read(sharedPreferencesProvider);
    p.setBool(_kGuest, state.guest);
    p.setBool(_kNotif, state.notificationsAsked);
    p.setBool(_kTour, state.tourPending);
  }

  /// "Créer mon compte" / "J'ai déjà un compte" / association door.
  void startSignIn(SignInMode mode, {bool fromGuest = false}) {
    state = state.copyWith(mode: mode, fromGuest: fromGuest);
  }

  void codeSentTo(String email) => state = state.copyWith(email: email);

  void browseAsGuest() {
    state = state.copyWith(
      guest: true,
      tourPending: false,
      pendingRoute: () => null,
    );
    _save();
  }

  /// A guest wants to help: remember where, then sign in.
  void askAccountFor(String route) {
    state = state.copyWith(
      pendingRoute: () => route,
      mode: SignInMode.signup,
      fromGuest: true,
    );
  }

  /// The e-mail code was accepted.
  void signedIn() {
    state = state.copyWith(guest: false);
    _save();
  }

  /// "Faisons connaissance" saved: a new account. It gets the notifications
  /// screen, and the tour unless the person already looked around as a guest.
  void profileCompleted() {
    state = state.copyWith(
      onboarding: !state.notificationsAsked,
      tourPending: !state.fromGuest,
    );
    _save();
  }

  void notificationsDone() {
    state = state.copyWith(notificationsAsked: true, onboarding: false);
    _save();
  }

  void tourDone() {
    state = state.copyWith(tourPending: false);
    _save();
  }

  void replayTour() {
    state = state.copyWith(tourPending: true);
    _save();
  }

  /// Sign-out keeps language, country and text size (AppSettings), resets the rest.
  void signedOut() {
    state = EntryState(notificationsAsked: state.notificationsAsked);
    _save();
  }
}
