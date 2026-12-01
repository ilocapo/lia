import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum SocialProvider { apple, google, facebook }

/// Why a sign-in step failed, to show the right message.
enum AuthFailure { invalidCode, tooManyRequests, network, unknown }

class SignInException implements Exception {
  const SignInException(this.failure, [this.detail]);
  final AuthFailure failure;

  /// Technical cause, shown only outside production to help diagnose.
  final String? detail;

  /// The message to show, with the technical cause added outside production.
  String describe(String message) =>
      (LiaEnv.isProd || detail == null) ? message : '$message\n[$detail]';
}

/// Sign-in without a password: code by e-mail, or Apple / Google / Facebook.
/// The same call creates the account when it does not exist yet, so someone
/// who took the wrong door still gets in.
abstract class AuthRepository {
  Future<void> sendEmailCode(String email);

  Future<void> verifyEmailCode(String email, String code);

  Future<void> signInWith(SocialProvider provider);

  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> sendEmailCode(String email) => _guard(
    () => _client.auth.signInWithOtp(
      email: email.trim().toLowerCase(),
      shouldCreateUser: true,
    ),
  );

  @override
  Future<void> verifyEmailCode(String email, String code) => _guard(() async {
    final res = await _client.auth.verifyOTP(
      email: email.trim().toLowerCase(),
      token: code,
      type: OtpType.email,
    );
    if (res.user == null) throw const SignInException(AuthFailure.invalidCode);
  });

  @override
  Future<void> signInWith(SocialProvider provider) => _guard(
    () => _client.auth.signInWithOAuth(switch (provider) {
      SocialProvider.apple => OAuthProvider.apple,
      SocialProvider.google => OAuthProvider.google,
      SocialProvider.facebook => OAuthProvider.facebook,
    }, redirectTo: kIsWeb ? Uri.base.origin : 'org.lia.lia://login-callback'),
  );

  @override
  Future<void> signOut() => _client.auth.signOut();

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on SignInException {
      rethrow;
    } on AuthApiException catch (e) {
      final code = e.code ?? '';
      if (e.statusCode == '429' || code.contains('rate_limit')) {
        throw const SignInException(AuthFailure.tooManyRequests);
      }
      if (code == 'otp_expired' ||
          code.contains('invalid') ||
          e.statusCode == '403') {
        throw const SignInException(AuthFailure.invalidCode);
      }
      throw SignInException(
        AuthFailure.unknown,
        'AuthApiException ${e.statusCode} ${e.code}: ${e.message}',
      );
    } on AuthRetryableFetchException catch (e) {
      throw SignInException(
        AuthFailure.network,
        'AuthRetryableFetchException ${e.statusCode}: ${e.message}',
      );
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('ClientException')) {
        throw SignInException(AuthFailure.network, e.toString());
      }
      throw SignInException(AuthFailure.unknown, e.toString());
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseProvider)),
);

/// Social providers switched on in the configuration, Apple first (Apple 4.8).
List<SocialProvider> get enabledSocialProviders => [
  if (LiaEnv.authApple) SocialProvider.apple,
  if (LiaEnv.authGoogle) SocialProvider.google,
  if (LiaEnv.authFacebook) SocialProvider.facebook,
];

/// Loose e-mail check: the server has the last word.
bool looksLikeEmail(String value) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(value.trim());
