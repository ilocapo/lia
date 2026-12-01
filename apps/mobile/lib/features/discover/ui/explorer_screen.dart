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
/// associations. The first one is shown big, the others as a plain list.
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
              if (categoryName != null)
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
              const SizedBox(height: 12),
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
                      _Feature(shown.first),
                      for (var i = 1; i < shown.length; i++)
                        _Row(shown[i], tilt: i.isOdd ? -0.06 : 0.05),
                    ],
                  );
                },
              ),
              if (!LiaEnv.hasSupabase)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(
                    l.demoNote,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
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

/// "14 cahiers · 8 paires": what is missing, as plain text.
String _missing(Association a) =>
    a.needs.map((n) => n.missingLabel).join(' · ');

/// The first result: one mango block, objects put down on it.
class _Feature extends StatelessWidget {
  const _Feature(this.a);

  final Association a;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final pictures = a.pictures;
    const tilts = [-0.12, 0.08, -0.04];
    return Semantics(
      button: true,
      child: Material(
        color: c.sun,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context, a),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (a.photo != null)
                SizedBox(
                  height: 168,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: KeyedSubtree(
                          key: ValueKey('photo-${a.slug}'),
                          child: LiaPhotoView(a.photo!),
                        ),
                      ),
                      Positioned(
                        right: 18,
                        bottom: -34,
                        child: LiaObject(pictures.first, size: 96, angle: 0.1),
                      ),
                    ],
                  ),
                )
              else
                SizedBox(
                  height: 132,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (var j = 0; j < pictures.length; j++)
                        Positioned(
                          left: 20 + j * 92.0,
                          bottom: -14.0 + (j.isOdd ? 8 : 0),
                          child: LiaObject(
                            pictures[j],
                            size: [118.0, 98.0, 108.0][j],
                            angle: tilts[j],
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(right: a.photo != null ? 84 : 0),
                      child: Text(
                        a.name,
                        style: LiaText.display(
                          size: 24,
                          letterSpacing: -0.4,
                        ).copyWith(color: c.onSun),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        a.place,
                        if (a.beneficiaries != null) a.beneficiaries!,
                      ].join(' · '),
                      style: LiaText.body(size: 14, color: c.onSun),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _missing(a),
                            style: LiaText.body(
                              size: 14,
                              weight: 700,
                              color: c.onSun,
                            ),
                          ),
                        ),
                        if (a.verified)
                          const VerifiedBadge()
                        else
                          Text(
                            l.visitPlanned,
                            style: LiaText.body(
                              size: 12,
                              weight: 700,
                              color: c.onSun,
                            ),
                          ),
                      ],
                    ),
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

/// The other results: no box, no tile, just a line between them.
class _Row extends StatelessWidget {
  const _Row(this.a, {required this.tilt});

  final Association a;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => _open(context, a),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              LiaObject(a.pictures.first, size: 64, angle: tilt),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.name,
                      style: LiaText.display(
                        size: 18,
                        weight: 700,
                        letterSpacing: -0.2,
                      ).copyWith(color: c.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      a.verified ? a.place : '${a.place} · ${l.visitPlanned}',
                      style: LiaText.body(size: 13, color: c.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _missing(a),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: LiaText.body(size: 13, weight: 600, color: c.ink),
                    ),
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

class _Skeletons extends StatelessWidget {
  const _Skeletons();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget box(double h, double r) => Container(
      height: h,
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(r),
      ),
    );
    return Column(
      children: [
        box(230, 28),
        const SizedBox(height: 16),
        box(64, 12),
        const SizedBox(height: 16),
        box(64, 12),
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
          const SizedBox(
            height: 150,
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(24)),
              child: LiaPhotoView(LiaPhoto.poteries),
            ),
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.exploreErrorTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(l.exploreErrorBody, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 14),
        FilledButton(onPressed: onRetry, child: Text(l.retry)),
      ],
    );
  }
}
