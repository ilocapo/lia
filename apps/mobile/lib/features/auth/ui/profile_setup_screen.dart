import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';

/// "Faisons connaissance": first name, city (optional), 18 or older.
/// Saving completes the profile; the router then moves on.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _first = TextEditingController();
  final _city = TextEditingController();
  bool _adult = false;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).value;
    _first.text = profile?.firstName ?? '';
    _city.text = profile?.city ?? '';
  }

  @override
  void dispose() {
    _first.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final first = _first.text.trim();
    if (first.isEmpty) return setState(() => _error = l.firstNameMissing);
    if (!_adult) return setState(() => _error = l.adultMissing);
    setState(() {
      _busy = true;
      _error = null;
    });
    final settings = ref.read(appSettingsProvider);
    // Before saving: the router moves on as soon as the profile is complete.
    ref.read(entryStateProvider.notifier).profileCompleted();
    try {
      await ref.read(profileProvider.notifier).save({
        'first_name': first,
        'city': _city.text.trim().isEmpty ? null : _city.text.trim(),
        'adult_confirmed_at': DateTime.now().toUtc().toIso8601String(),
        'language': settings.locale?.languageCode ?? 'fr',
        'country_code': settings.country.code,
        'text_size': switch (settings.textSize) {
          TextSizeLevel.normal => 'normal',
          TextSizeLevel.large => 'large',
          TextSizeLevel.extraLarge => 'extra_large',
        },
      });
    } catch (_) {
      if (mounted) setState(() => _error = l.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final theme = Theme.of(context);
    return LiaPage(
      showBack: false,
      title: l.profileTitle,
      subtitle: l.profileSubtitle,
      body: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.firstNameLabel, style: theme.textTheme.labelMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _first,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.givenName],
              textInputAction: TextInputAction.next,
              style: LiaText.body(size: 17, color: c.ink),
              decoration: InputDecoration(hintText: l.firstNamePlaceholder),
            ),
            const SizedBox(height: 6),
            Text(l.firstNameHelp, style: theme.textTheme.labelSmall),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l.cityLabel} (${l.optional})',
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _city,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.addressCity],
              style: LiaText.body(size: 17, color: c.ink),
              decoration: InputDecoration(hintText: l.cityPlaceholder),
            ),
          ],
        ),
        CheckRow(
          label: l.adultLabel,
          value: _adult,
          onChanged: (v) => setState(() {
            _adult = v;
            _error = null;
          }),
        ),
        if (_error != null)
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: LiaText.body(size: 13, color: c.err)),
          ),
      ],
      bottomBar: LiaBottomBar(
        child: LiaButton(label: l.continueLabel, busy: _busy, onPressed: _save),
      ),
    );
  }
}
