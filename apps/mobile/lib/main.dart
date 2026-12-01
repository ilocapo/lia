import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:lia_core/lia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/lia_app.dart';

Future<void> main() async {
  // Real paths (/a/colombes) instead of #/a/colombes on the web; no effect on
  // iOS and Android. Needs the SPA rewrite in web/_redirects.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  await initSupabase();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const LiaApp(),
    ),
  );
}
