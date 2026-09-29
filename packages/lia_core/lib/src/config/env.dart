/// Public configuration compiled into the app (`--dart-define-from-file=.env`).
/// Never put a secret here: everything is readable in the installed app.
abstract final class LiaEnv {
  static const environment = String.fromEnvironment(
    'LIA_ENV',
    defaultValue: 'dev',
  );
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// SMS codes cost money (Twilio…): off, sign-in is by e-mail code.
  static const phoneOtpEnabled = bool.fromEnvironment('PHONE_OTP_ENABLED');

  /// Social sign-in, switched on once each provider is configured in Supabase.
  static const authGoogle = bool.fromEnvironment('AUTH_GOOGLE_ENABLED');
  static const authApple = bool.fromEnvironment('AUTH_APPLE_ENABLED');
  static const authFacebook = bool.fromEnvironment('AUTH_FACEBOOK_ENABLED');

  static const mapTileUrl = String.fromEnvironment(
    'MAP_TILE_URL',
    defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );
  static const sentryDsn = String.fromEnvironment('SENTRY_DSN');
  static const publicWebUrl = String.fromEnvironment(
    'PUBLIC_WEB_URL',
    defaultValue: 'http://localhost:8082',
  );

  /// WhatsApp number of the Lia team (international format, digits only).
  static const liaWhatsapp = String.fromEnvironment('LIA_WHATSAPP');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
  static bool get isProd => environment == 'prod';
}

/// Supabase URL to use from this device. On the web, when the app is opened
/// from another device (an iPhone on the Mac's network), `localhost` in the
/// configured URL is replaced by the host that served the page.
String resolveSupabaseUrl(String configured, Uri pageUri) {
  final url = Uri.parse(configured);
  const local = {'localhost', '127.0.0.1'};
  final pageHost = pageUri.host;
  if (!local.contains(url.host) ||
      pageHost.isEmpty ||
      local.contains(pageHost)) {
    return configured;
  }
  if (pageUri.scheme != 'http' && pageUri.scheme != 'https') return configured;
  return url.replace(host: pageHost).toString();
}
