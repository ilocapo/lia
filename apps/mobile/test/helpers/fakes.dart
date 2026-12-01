import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:lia/app/lia_app.dart';
import 'package:lia/features/association/data/join_request_repository.dart';
import 'package:lia/features/auth/data/auth_repository.dart';
import 'package:lia/features/home/data/home_repository.dart';
import 'package:lia/features/install/data/install_environment.dart';
import 'package:lia_core/lia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory backend for widget tests: sign-in by code, profiles, home data.
class FakeBackend {
  final _user = StreamController<String?>.broadcast();
  String? userId;
  final profiles = <String, Map<String, Object?>>{};
  final sentCodes = <String>[];
  final joinRequests = <Map<String, Object?>>[];

  /// The code the fake "e-mail" contains.
  static const goodCode = '123456';

  Stream<String?> get userStream async* {
    yield userId;
    yield* _user.stream;
  }

  void signIn(String email) {
    userId = 'user-$email';
    profiles.putIfAbsent(userId!, () => {'id': userId});
    _user.add(userId);
  }

  /// An existing account with a complete profile.
  void addExistingAccount(String email) {
    profiles['user-$email'] = {
      'id': 'user-$email',
      'first_name': 'Ayaba',
      'adult_confirmed_at': '2026-01-01T00:00:00Z',
    };
  }

  void dispose() => _user.close();
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.backend);

  final FakeBackend backend;

  @override
  Future<void> sendEmailCode(String email) async =>
      backend.sentCodes.add(email);

  @override
  Future<void> verifyEmailCode(String email, String code) async {
    if (code != FakeBackend.goodCode) {
      throw const SignInException(AuthFailure.invalidCode);
    }
    backend.signIn(email);
  }

  @override
  Future<void> signInWith(SocialProvider provider) async {}

  @override
  Future<void> signOut() async {
    backend.userId = null;
  }
}

class FakeProfileRepository extends ProfileRepository {
  FakeProfileRepository(this.backend);

  final FakeBackend backend;

  @override
  Future<Profile?> fetch(String userId) async {
    final row = backend.profiles[userId];
    return row == null
        ? null
        : Profile.fromJson(Map<String, dynamic>.from(row));
  }

  @override
  Future<void> update(String userId, Map<String, Object?> fields) async {
    backend.profiles[userId] = {...?backend.profiles[userId], ...fields};
  }
}

class FakeHomeRepository implements HomeRepository {
  @override
  Future<HeroNeed?> heroNeed() async => const HeroNeed(
    needId: 'n1',
    orgSlug: 'les-colombes',
    orgShortName: 'Les Colombes',
    city: 'Abomey-Calavi',
    unitPlural: 'cahiers',
    received: 26,
    wanted: 40,
  );

  @override
  Future<List<Category>> categories() async => const [
    Category(
      id: 'scolaire',
      labelFr: 'Fournitures',
      labelEn: 'School supplies',
      illustration: 'cahier',
    ),
    Category(
      id: 'vetements',
      labelFr: 'Vêtements',
      labelEn: 'Clothes',
      illustration: 'sandales',
    ),
    Category(
      id: 'hygiene',
      labelFr: 'Hygiène',
      labelEn: 'Hygiene',
      illustration: 'hygiene',
    ),
    Category(
      id: 'numerique',
      labelFr: 'Numérique',
      labelEn: 'Digital',
      illustration: 'numerique',
    ),
    Category(
      id: 'savoir',
      labelFr: 'Savoir-faire',
      labelEn: 'Know-how',
      illustration: 'savoir',
    ),
  ];
}

class FakeJoinRequestRepository implements JoinRequestRepository {
  FakeJoinRequestRepository(this.backend);

  final FakeBackend backend;

  @override
  Future<void> send({
    required String orgName,
    required OrgKind kind,
    required String city,
    required String managerName,
    required String whatsappPhone,
    String? message,
  }) async {
    backend.joinRequests.add({'org_name': orgName, 'phone': whatsappPhone});
  }
}

/// The whole app, on the fake backend, with the given stored preferences.
Future<Widget> testApp(
  FakeBackend backend, [
  Map<String, Object> prefs = const {},
  InstallEnvironment? install,
  List<Override> overrides = const [],
]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      currentUserIdProvider.overrideWith((ref) => backend.userStream),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository(backend)),
      profileRepositoryProvider.overrideWithValue(
        FakeProfileRepository(backend),
      ),
      homeRepositoryProvider.overrideWithValue(FakeHomeRepository()),
      joinRequestRepositoryProvider.overrideWithValue(
        FakeJoinRequestRepository(backend),
      ),
      if (install != null)
        installEnvironmentProvider.overrideWithValue(install),
      ...overrides,
    ],
    child: const LiaApp(),
  );
}

/// Preferences of someone who already went through the splash and the language.
const readyPrefs = <String, Object>{
  'settings.splashSeen': true,
  'settings.locale': 'fr',
};

/// A browser, for the install screen tests.
class FakeInstallEnvironment extends InstallEnvironment {
  FakeInstallEnvironment({
    this.platform = InstallPlatform.ios,
    this.isIosSafari = true,
    this.isStandalone = false,
    this.canPrompt = false,
    this.accepts = true,
  });

  @override
  final InstallPlatform platform;
  @override
  final bool isIosSafari;
  @override
  final bool isStandalone;
  @override
  bool canPrompt;
  final bool accepts;
  int prompts = 0;

  @override
  bool get isWeb => true;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<bool> prompt() async {
    prompts++;
    return accepts;
  }
}
