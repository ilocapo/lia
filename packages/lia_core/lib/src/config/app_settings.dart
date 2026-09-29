import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/lia_text.dart';
import 'country.dart';

/// Device-level preferences chosen on the entry screens and in Settings.
/// Stored on the phone; copied to the profile once the donor has an account.
@immutable
class AppSettings {
  const AppSettings({
    this.locale,
    this.country = Country.benin,
    this.textSize = TextSizeLevel.normal,
    this.themeMode = ThemeMode.system,
    this.splashSeen = false,
    this.audioGuide,
  });

  /// Null until the donor picks a language (the device language is used meanwhile).
  final Locale? locale;
  final Country country;
  final TextSizeLevel textSize;
  final ThemeMode themeMode;

  /// The multilingual splash only plays on the very first launch.
  final bool splashSeen;

  /// Local language wanted for the audio guide ("fon"), not ready yet:
  /// the screens stay in French until the Fon assistant exists.
  final String? audioGuide;

  CountryContext get context => CountryContext.of(country);

  AppSettings copyWith({
    Locale? locale,
    Country? country,
    TextSizeLevel? textSize,
    ThemeMode? themeMode,
    bool? splashSeen,
    String? audioGuide,
  }) => AppSettings(
    locale: locale ?? this.locale,
    country: country ?? this.country,
    textSize: textSize ?? this.textSize,
    themeMode: themeMode ?? this.themeMode,
    splashSeen: splashSeen ?? this.splashSeen,
    audioGuide: audioGuide ?? this.audioGuide,
  );
}

/// Overridden in `main()` with the loaded instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) =>
      throw UnimplementedError('Override sharedPreferencesProvider in main()'),
);

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  static const _kLocale = 'settings.locale';
  static const _kCountry = 'settings.country';
  static const _kTextSize = 'settings.textSize';
  static const _kTheme = 'settings.themeMode';
  static const _kSplash = 'settings.splashSeen';
  static const _kAudio = 'settings.audioGuide';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final p = ref.watch(sharedPreferencesProvider);
    final lang = p.getString(_kLocale);
    return AppSettings(
      locale: lang == null ? null : Locale(lang),
      country: Country.byCode(p.getString(_kCountry) ?? Country.benin.code),
      textSize:
          TextSizeLevel.values.asNameMap()[p.getString(_kTextSize)] ??
          TextSizeLevel.normal,
      themeMode:
          ThemeMode.values.asNameMap()[p.getString(_kTheme)] ??
          ThemeMode.system,
      splashSeen: p.getBool(_kSplash) ?? false,
      audioGuide: p.getString(_kAudio),
    );
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    await _prefs.setString(_kLocale, locale.languageCode);
  }

  Future<void> setCountry(Country country) async {
    state = state.copyWith(country: country);
    await _prefs.setString(_kCountry, country.code);
  }

  Future<void> setTextSize(TextSizeLevel size) async {
    state = state.copyWith(textSize: size);
    await _prefs.setString(_kTextSize, size.name);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_kTheme, mode.name);
  }

  /// Wants the audio guide in [language] (e.g. "fon"); the text stays in French.
  Future<void> setAudioGuide(String? language) async {
    state = AppSettings(
      locale: state.locale,
      country: state.country,
      textSize: state.textSize,
      themeMode: state.themeMode,
      splashSeen: state.splashSeen,
      audioGuide: language,
    );
    if (language == null) {
      await _prefs.remove(_kAudio);
    } else {
      await _prefs.setString(_kAudio, language);
    }
  }

  Future<void> markSplashSeen() async {
    state = state.copyWith(splashSeen: true);
    await _prefs.setBool(_kSplash, true);
  }
}
