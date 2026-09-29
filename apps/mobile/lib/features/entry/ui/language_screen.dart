import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';

/// Language, country and text size, before anything else. Many donors are
/// over 50: reading comfortably must not be hidden in the settings.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  static const _mainCountries = [Country.benin, Country.france, Country.togo];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final isOther = !_mainCountries.contains(settings.country);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.languageTitle,
                style: theme.textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.languageSubtitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: 24),
            OptionCard(
              title: 'Français',
              subtitle: l10n.languageFrenchHint,
              selected: lang == 'fr',
              onTap: () => notifier.setLocale(const Locale('fr')),
            ),
            const SizedBox(height: 10),
            OptionCard(
              title: 'English',
              subtitle: l10n.languageEnglishHint,
              selected: lang == 'en',
              onTap: () => notifier.setLocale(const Locale('en')),
            ),
            const SizedBox(height: 28),
            Text(l10n.countryQuestion, style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final country in _mainCountries)
                  LiaChip(
                    label: country.name(lang),
                    selected: settings.country == country,
                    onTap: () => notifier.setCountry(country),
                  ),
                LiaChip(
                  label: isOther
                      ? settings.country.name(lang)
                      : l10n.countryOther,
                  selected: isOther,
                  onTap: () => _pickCountry(context, ref, lang),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(l10n.textSizeLabel, style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            LiaSegmented<TextSizeLevel>(
              values: TextSizeLevel.values,
              labels: [
                l10n.textSizeNormal,
                l10n.textSizeLarge,
                l10n.textSizeExtraLarge,
              ],
              selected: settings.textSize,
              onChanged: notifier.setTextSize,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: FilledButton(
          onPressed: () async {
            // Keep the language shown on screen, even if the device one was used.
            if (settings.locale == null) await notifier.setLocale(Locale(lang));
            if (context.mounted) context.go(Routes.welcome);
          },
          child: Text(l10n.continueLabel),
        ),
      ),
    );
  }

  Future<void> _pickCountry(
    BuildContext context,
    WidgetRef ref,
    String lang,
  ) async {
    final picked = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (context, scroll) => ListView(
          controller: scroll,
          children: [
            for (final country in Country.all)
              ListTile(
                minTileHeight: 52,
                title: Text(country.name(lang)),
                trailing: Text(country.dialCode),
                onTap: () => Navigator.pop(context, country),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      await ref.read(appSettingsProvider.notifier).setCountry(picked);
    }
  }
}
