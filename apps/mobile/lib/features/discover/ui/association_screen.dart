import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import '../../shell/ui/ask_account_sheet.dart';
import '../data/association.dart';
import '../data/discover_repository.dart';

final associationProvider = FutureProvider.family<Association?, String>((
  ref,
  slug,
) async {
  final all = await ref.watch(associationsProvider.future);
  return all.where((a) => a.slug == slug).firstOrNull;
});

/// The page of one association: what is missing, who they are, how it was
/// verified. Helping (choose a gesture) arrives in the next step of phase 4.
class AssociationScreen extends ConsumerStatefulWidget {
  const AssociationScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<AssociationScreen> createState() => _AssociationScreenState();
}

class _AssociationScreenState extends ConsumerState<AssociationScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final association = ref.watch(associationProvider(widget.slug));
    return association.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) =>
          _Missing(onRetry: () => ref.invalidate(associationsProvider)),
      data: (a) => a == null ? const _Missing() : _page(context, l, a),
    );
  }

  Widget _page(BuildContext context, AppLocalizations l, Association a) {
    final c = context.colors;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final guest = ref.watch(profileProvider).value == null;
    final pictures = a.pictures;
    final help = Routes.help(a.slug);
    return Scaffold(
      bottomNavigationBar: LiaBottomBar(
        meta: Text(
          l.orgNeedsCount(a.needs.length),
          textAlign: TextAlign.center,
          style: LiaText.body(size: 13, color: c.muted),
        ),
        child: LiaButton(
          label: l.orgHelp(a.shortName),
          onPressed: a.verified
              ? () => guest
                    ? showAskAccountSheet(context, ref, route: help)
                    : context.push(help)
              : null,
        ),
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 250,
            decoration: BoxDecoration(
              color: a.slug == 'les-colombes' ? c.sun : c.plate,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(36),
              ),
            ),
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var j = 0; j < pictures.length; j++)
                          Flexible(
                            child: Transform.translate(
                              offset: Offset(0, [10.0, 18.0, 14.0][j]),
                              child: Transform.rotate(
                                angle: [-0.12, 0.09, -0.05][j],
                                child: Image.asset(
                                  pictures[j].asset,
                                  package: 'lia_core',
                                  height: [150.0, 120.0, 130.0][j],
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: LiaIconButton(
                      icon: LiaIconPaths.back,
                      tooltip: l.back,
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(Routes.explore),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(a.name, style: theme.textTheme.headlineLarge),
                ),
                const SizedBox(height: 6),
                Text(
                  [
                    a.place,
                    if (a.beneficiaries != null) l.orgHosts(a.beneficiaries!),
                  ].join(' · '),
                  style: theme.textTheme.bodyMedium,
                ),
                if (!LiaEnv.hasSupabase) ...[
                  const SizedBox(height: 6),
                  Text(l.demoNote, style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: 18),
                if (a.verified)
                  _VerifiedCard(
                    date: DateFormat.yMMMMd(locale).format(a.verifiedAt!),
                    onTap: () => context.push(Routes.trust),
                  )
                else
                  TipBox(text: l.orgPending),
                const SizedBox(height: 18),
                LiaSegmented<int>(
                  values: const [0, 1],
                  labels: [l.orgTabNeeds, l.orgTabAbout],
                  selected: _tab,
                  onChanged: (v) => setState(() => _tab = v),
                ),
                const SizedBox(height: 18),
                if (_tab == 0) _Needs(a) else _About(a),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerifiedCard extends StatelessWidget {
  const _VerifiedCard({required this.date, required this.onTap});

  final String date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.ink, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle),
                child: Center(
                  child: LiaIcon(LiaIconPaths.check, size: 14, color: c.paper),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.orgVerifiedOn(date),
                      style: LiaText.body(size: 13, weight: 700, color: c.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.orgVerifiedHow,
                      style: LiaText.body(size: 13, color: c.muted),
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

class _Needs extends StatelessWidget {
  const _Needs(this.a);

  final Association a;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    if (a.needs.isEmpty) {
      return Text(l.orgNoNeeds, style: Theme.of(context).textTheme.bodyMedium);
    }
    return Column(
      children: [
        for (final n in a.needs)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.line)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IllustrationPlate(n.picture, size: 48, radius: 14),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              n.label,
                              style: LiaText.body(
                                size: 15,
                                weight: 700,
                                color: c.ink,
                              ),
                            ),
                          ),
                          if (n.urgent)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: c.sun,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l.orgUrgent,
                                style: LiaText.body(
                                  size: 12,
                                  weight: 600,
                                  color: c.onSun,
                                ),
                              ),
                            )
                          else
                            Text(
                              '${n.received} / ${n.wanted}',
                              style: LiaText.mono(size: 13, weight: 600),
                            ),
                        ],
                      ),
                      if (n.note != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          n.note!,
                          style: LiaText.body(
                            size: 13,
                            height: 18 / 13,
                            color: c.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      ThreadProgress(
                        have: n.received,
                        want: n.wanted,
                        semanticsLabel: l.orgReceived(n.received, n.wanted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _About extends StatelessWidget {
  const _About(this.a);

  final Association a;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final theme = Theme.of(context);
    final facts = <(String, String)>[
      if (a.foundedYear != null) (l.orgSince, '${a.foundedYear}'),
      if (a.beneficiaries != null) (l.orgHostsLabel, a.beneficiaries!),
      if (a.staffLabel != null) (l.orgTeam, a.staffLabel!),
      if (a.leadName != null) (l.orgLead, a.leadName!),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (a.story != null)
          Text(
            a.story!,
            style: LiaText.body(size: 15, height: 23 / 15, color: c.ink),
          ),
        if (facts.isNotEmpty) ...[
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, box) {
              // Two cards per row, as tall as their text needs (large text sizes).
              final width = (box.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final f in facts)
                    Container(
                      width: width,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: c.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(f.$1, style: theme.textTheme.bodySmall),
                          const SizedBox(height: 2),
                          Text(
                            f.$2,
                            style: LiaText.body(
                              size: 14,
                              weight: 600,
                              height: 19 / 14,
                              color: c.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        if (a.mission.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text(l.orgDoes, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 10),
          for (final m in a.mission)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Knot(width: 18, color: c.ink),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      m,
                      style: LiaText.body(
                        size: 14,
                        height: 20 / 14,
                        color: c.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Knot(width: 48, color: context.colors.ink),
                const SizedBox(height: 16),
                Text(
                  l.orgNotFound,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onRetry ?? () => context.go(Routes.explore),
                  child: Text(onRetry != null ? l.retry : l.orgBack),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
