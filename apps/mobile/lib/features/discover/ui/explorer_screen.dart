import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import '../../home/data/home_repository.dart';
import '../data/association.dart';
import '../data/discover_repository.dart';
import 'verified_badge.dart';

/// Explore: search, city, category and "verified only" filters, then the
/// associations. The map view comes later in phase 4.
class ExplorerScreen extends ConsumerStatefulWidget {
  const ExplorerScreen({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  ConsumerState<ExplorerScreen> createState() => _ExplorerScreenState();
}

class _ExplorerScreenState extends ConsumerState<ExplorerScreen> {
  final _search = TextEditingController();
  String _query = '';
  String? _city; // null = all of Benin
  String? _category;
  bool _verifiedOnly = true;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void didUpdateWidget(ExplorerScreen old) {
    super.didUpdateWidget(old);
    if (old.initialCategory != widget.initialCategory) {
      _category = widget.initialCategory;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Association> _filter(List<Association> all) => [
    for (final a in all)
      if ((_city == null || a.city == _city) &&
          (!_verifiedOnly || a.verified) &&
          (_category == null ||
              a.needs.any((n) => n.categoryId == _category)) &&
          a.matches(_query))
        a,
  ];

  void _reset() => setState(() {
    _search.clear();
    _query = '';
    _city = null;
    _category = null;
    _verifiedOnly = false;
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final associations = ref.watch(associationsProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final cities = {
      for (final a in associations.value ?? const <Association>[]) a.city,
    }.toList()..sort();
    final categoryName = _category == null
        ? null
        : categories.where((x) => x.id == _category).firstOrNull?.label(locale);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: c.ink,
          onRefresh: () async {
            ref.invalidate(associationsProvider);
            await ref.read(associationsProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              Semantics(
                header: true,
                child: Text(
                  l.exploreTitle,
                  style: theme.textTheme.headlineLarge,
                ),
              ),
              if (!LiaEnv.hasSupabase) ...[
                const SizedBox(height: 8),
                Text(l.demoNote, style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: l.exploreSearchHint,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(14),
                    child: LiaIcon(LiaIconPaths.search, size: 20),
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l.exploreSearchClear,
                          icon: const LiaIcon(LiaIconPaths.x, size: 16),
                          onPressed: () => setState(() {
                            _search.clear();
                            _query = '';
                          }),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    LiaChip(
                      label: l.exploreAllCities,
                      selected: _city == null,
                      onTap: () => setState(() => _city = null),
                    ),
                    for (final city in cities) ...[
                      const SizedBox(width: 8),
                      LiaChip(
                        label: city,
                        selected: _city == city,
                        onTap: () => setState(() => _city = city),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 4),
              SwitchRow(
                title: l.exploreVerifiedOnly,
                value: _verifiedOnly,
                onChanged: (v) => setState(() => _verifiedOnly = v),
              ),
              if (categoryName != null) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, bottom: 4),
                    child: LiaChip(
                      label: '$categoryName  ×',
                      selected: true,
                      onTap: () => setState(() => _category = null),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              associations.when(
                loading: () => const _Skeletons(),
                error: (_, _) => _ErrorCard(
                  onRetry: () => ref.invalidate(associationsProvider),
                ),
                data: (all) {
                  final shown = _filter(all);
                  if (shown.isEmpty) {
                    return _Empty(
                      query: _query.trim().isEmpty ? null : _query.trim(),
                      onWiden: _reset,
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          l.exploreCount(shown.length),
                          style: LiaText.body(
                            size: 13,
                            weight: 600,
                            color: c.ink,
                          ),
                        ),
                      ),
                      for (var i = 0; i < shown.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: i == 0
                              ? _BigCard(shown[i])
                              : _RowCard(shown[i], odd: i.isOdd),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _open(BuildContext context, Association a) =>
    context.push(Routes.association(a.slug));

/// The first result, with its pictures on a yellow or plate background.
class _BigCard extends StatelessWidget {
  const _BigCard(this.a);

  final Association a;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final pictures = a.pictures;
    return Semantics(
      button: true,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context, a),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 128,
                width: double.infinity,
                color: a.verified && a.slug == 'les-colombes' ? c.sun : c.plate,
                padding: const EdgeInsets.only(top: 14),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var j = 0; j < pictures.length; j++)
                        Transform.translate(
                          offset: Offset(0, [6.0, 12.0, 8.0][j]),
                          child: Transform.rotate(
                            angle: [-0.1, 0.07, -0.03][j],
                            child: Image.asset(
                              pictures[j].asset,
                              package: 'lia_core',
                              height: [100.0, 84.0, 92.0][j],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            a.name,
                            style: LiaText.display(
                              size: 19,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        if (a.verified) const VerifiedBadge(),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      [
                        a.place,
                        if (a.beneficiaries != null) a.beneficiaries!,
                      ].join(' · '),
                      style: LiaText.body(size: 13, color: c.muted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (var j = 0; j < a.needs.length; j++)
                          _Tag(a.needs[j].missingLabel, highlight: j == 0),
                      ],
                    ),
                    if (!a.verified) ...[
                      const SizedBox(height: 8),
                      Text(
                        l.visitPlanned,
                        style: LiaText.body(
                          size: 12,
                          weight: 600,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard(this.a, {required this.odd});

  final Association a;
  final bool odd;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: c.line),
        ),
        child: InkWell(
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          onTap: () => _open(context, a),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                IllustrationPlate(
                  a.pictures.first,
                  size: 68,
                  radius: odd ? 22 : 18,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.name,
                        style: LiaText.body(
                          size: 15,
                          weight: 700,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        a.place,
                        style: LiaText.body(size: 13, color: c.muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (!a.verified) l.visitPlanned,
                          a.needs.map((n) => n.label).join(', '),
                        ].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LiaText.body(
                          size: 12,
                          weight: 500,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                LiaIcon(LiaIconPaths.caret, size: 18, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text, {this.highlight = false});

  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: highlight ? c.sun : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: highlight ? c.sun : c.line2),
      ),
      child: Text(
        text,
        style: LiaText.body(
          size: 12,
          weight: 600,
          color: highlight ? c.onSun : c.ink,
        ),
      ),
    );
  }
}

class _Skeletons extends StatelessWidget {
  const _Skeletons();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget box(double h) => Container(
      height: h,
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(24),
      ),
    );
    return Column(
      children: [
        box(210),
        const SizedBox(height: 12),
        box(92),
        const SizedBox(height: 12),
        box(92),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.query, required this.onWiden});

  final String? query;
  final VoidCallback onWiden;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 24, 10, 0),
      child: Column(
        children: [
          const IllustrationPlate(
            LiaIllustration.etiquette,
            size: 96,
            radius: 28,
          ),
          const SizedBox(height: 14),
          Text(
            l.exploreEmptyTitle(query ?? l.exploreEmptyFilters),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            l.exploreEmptyBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onWiden, child: Text(l.exploreWiden)),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.exploreErrorTitle, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(l.exploreErrorBody, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          FilledButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ),
    );
  }
}
