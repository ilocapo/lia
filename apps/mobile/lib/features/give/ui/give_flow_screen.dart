import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import '../../discover/data/association.dart';
import '../../discover/ui/association_screen.dart';
import '../data/give_models.dart';
import '../data/give_repository.dart';
import 'give_widgets.dart';

enum GiveStep { what, how, departure, dropOff, trip, when, review }

/// The "offer an object" journey: Quoi, Comment, Quand (in Benin) or Départ
/// (from abroad), Vérifier. Steps are kept inside one screen so "Modifier" and
/// the back button never lose what was typed.
class GiveFlowScreen extends ConsumerStatefulWidget {
  const GiveFlowScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<GiveFlowScreen> createState() => _GiveFlowScreenState();
}

class _GiveFlowScreenState extends ConsumerState<GiveFlowScreen> {
  final _stack = <GiveStep>[GiveStep.what];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(offerDraftProvider.notifier).start(widget.slug),
    );
  }

  GiveStep get _step => _stack.last;

  void _go(GiveStep step) => setState(() => _stack.add(step));

  void _back() {
    if (_stack.length > 1) {
      setState(_stack.removeLast);
    } else {
      context.pop();
    }
  }

  /// "Modifier": back to a step, keeping the ones before it.
  void _jump(GiveStep step) => setState(() {
    final i = _stack.indexOf(step);
    if (i >= 0) {
      _stack.removeRange(i + 1, _stack.length);
    } else {
      _stack.add(step);
    }
  });

  /// Where "Continuer" leads from the "Comment" step.
  GiveStep _afterHow(DeliveryMode mode) => switch (mode) {
    DeliveryMode.relay || DeliveryMode.inPerson => GiveStep.when,
    DeliveryMode.trip => GiveStep.trip,
    _ => GiveStep.departure,
  };

  Future<void> _send(Association a, OfferDraft d) async {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    setState(() => _sending = true);
    try {
      final receipt = await ref.read(giveRepositoryProvider).submit(a, d);
      if (!mounted) return;
      final done = OfferReceipt(
        trackingCode: receipt.trackingCode,
        orgName: a.shortName,
        what: offerSummary(a, d, l),
        abroad: receipt.abroad,
        depositBy: receipt.depositBy,
      );
      ref.read(offerDraftProvider.notifier).reset();
      context.go(Routes.giveDone(a.slug), extra: done);
    } catch (_) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.giveSendError)));
    }
    // `locale` is read so the summary follows the language chosen at send time.
    assert(locale.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final association = ref.watch(associationProvider(widget.slug));
    final draft = ref.watch(offerDraftProvider);
    final country = ref.watch(appSettingsProvider).context;
    return association.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => const _NoAssociation(),
      data: (a) {
        if (a == null || !a.verified) return const _NoAssociation();
        final labels = [
          l.giveStepWhat,
          l.giveStepHow,
          country.isLocal ? l.giveStepWhen : l.giveStepDeparture,
          l.giveStepReview,
        ];
        final index = switch (_step) {
          GiveStep.what => 0,
          GiveStep.how => 1,
          GiveStep.review => 3,
          _ => 2,
        };
        final ctx = _Ctx(
          association: a,
          draft: draft,
          country: country,
          locale: Localizations.localeOf(context).languageCode,
          set: (f) => ref.read(offerDraftProvider.notifier).set(f),
        );
        final Widget page = switch (_step) {
          GiveStep.what => _WhatStep(ctx, onNext: () => _go(GiveStep.how)),
          GiveStep.how => _HowStep(ctx, onNext: (m) => _go(_afterHow(m))),
          GiveStep.departure => _DepartureStep(
            ctx,
            onNext: () => _go(GiveStep.dropOff),
          ),
          GiveStep.dropOff => _DropOffStep(
            ctx,
            onNext: () => _go(GiveStep.review),
          ),
          GiveStep.trip => _TripStep(ctx, onNext: () => _go(GiveStep.review)),
          GiveStep.when => _WhenStep(ctx, onNext: () => _go(GiveStep.review)),
          GiveStep.review => _ReviewStep(
            ctx,
            sending: _sending,
            onEdit: _jump,
            onSend: () => _send(a, draft),
          ),
        };
        return PopScope(
          canPop: _stack.length == 1,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back();
          },
          child: _Frame(
            ctx: ctx,
            labels: labels,
            index: index,
            onBack: _back,
            child: KeyedSubtree(key: ValueKey(_step), child: page),
          ),
        );
      },
    );
  }
}

/// Everything a step needs, read once per build.
class _Ctx {
  const _Ctx({
    required this.association,
    required this.draft,
    required this.country,
    required this.locale,
    required this.set,
  });

  final Association association;
  final OfferDraft draft;
  final CountryContext country;
  final String locale;
  final void Function(OfferDraft Function(OfferDraft d) change) set;

  bool get abroad => !country.isLocal;
  DateFormat get day => DateFormat.MMMMd(locale);
}

/// "12 cahiers, 3 paires, une trousse": what the person offers.
String offerSummary(Association a, OfferDraft d, AppLocalizations l) {
  final parts = <String>[
    for (final n in a.needs)
      if ((d.quantities[n.id] ?? 0) > 0)
        '${d.quantities[n.id]} ${d.quantities[n.id] == 1 ? n.unitSingular : n.unitPlural}',
    ...d.custom,
  ];
  return parts.isEmpty ? l.giveNoItems : parts.join(', ');
}

class _NoAssociation extends StatelessWidget {
  const _NoAssociation();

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
                Text(l.orgNotFound, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go(Routes.explore),
                  child: Text(l.orgBack),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The page around every step: back button, "Pour {association}", the four
/// segments, then the step itself.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.ctx,
    required this.labels,
    required this.index,
    required this.onBack,
    required this.child,
  });

  final _Ctx ctx;
  final List<String> labels;
  final int index;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Row(
                children: [
                  LiaIconButton(
                    icon: LiaIconPaths.back,
                    tooltip: l.back,
                    onPressed: onBack,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.helpContext(ctx.association.name),
                      overflow: TextOverflow.ellipsis,
                      style: LiaText.body(size: 14, color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: GiveStepper(labels: labels, index: index),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

/// A step: a title and content that scroll, a bar at the bottom.
class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.title,
    this.subtitle,
    required this.body,
    required this.button,
    this.meta,
  });

  final String title;
  final String? subtitle;
  final List<Widget> body;
  final Widget button;
  final String? meta;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              Semantics(
                header: true,
                child: Text(title, style: theme.textTheme.headlineLarge),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 8),
                Text(subtitle!, style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: 20),
              for (var i = 0; i < body.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                body[i],
              ],
            ],
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: c.paper,
            border: Border(top: BorderSide(color: c.line)),
          ),
          child: LiaBottomBar(
            meta: meta == null
                ? null
                : Text(
                    meta!,
                    textAlign: TextAlign.center,
                    style: LiaText.body(size: 13, color: c.muted),
                  ),
            child: button,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Quoi ----

class _WhatStep extends StatelessWidget {
  const _WhatStep(this.ctx, {required this.onNext});

  final _Ctx ctx;
  final VoidCallback onNext;

  Future<void> _addOther(BuildContext context) async {
    final text = await showDialog<String>(
      context: context,
      builder: (context) => const _OtherItemDialog(),
    );
    final value = text?.trim() ?? '';
    if (value.isNotEmpty) {
      ctx.set((d) => d.copyWith(custom: [...d.custom, value]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final d = ctx.draft;
    final a = ctx.association;
    final needs = [
      for (final n in a.needs)
        if (n.weightKg > 0 && n.missing > 0) n,
    ];
    return _StepPage(
      title: l.giveWhatTitle,
      meta: [
        l.giveItemsCount(d.itemCount),
        if (ctx.abroad && d.itemCount > 0) l.giveKgApprox(d.estimatedKg(a)),
      ].join(' · '),
      button: LiaButton(
        label: l.continueLabel,
        onPressed: d.itemCount == 0 ? null : onNext,
      ),
      body: [
        for (final n in needs)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                LiaObject(
                  n.picture,
                  size: 64,
                  angle: n.id.hashCode.isEven ? -0.06 : 0.05,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.label,
                        style: LiaText.body(
                          size: 16,
                          weight: 700,
                          color: c.ink,
                        ),
                      ),
                      Text(
                        l.giveMissing(n.missing),
                        style: LiaText.body(size: 13, color: c.muted),
                      ),
                    ],
                  ),
                ),
                QuantityStepper(
                  value: d.quantities[n.id] ?? 0,
                  max: n.missing,
                  lessLabel: l.giveLess,
                  moreLabel: l.giveMore,
                  onChanged: (q) => ctx.set(
                    (d) => d.copyWith(quantities: {...d.quantities, n.id: q}),
                  ),
                ),
              ],
            ),
          ),
        for (var i = 0; i < d.custom.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    d.custom[i],
                    style: LiaText.body(size: 16, weight: 700, color: c.ink),
                  ),
                ),
                TextButton(
                  onPressed: () => ctx.set(
                    (d) => d.copyWith(custom: [...d.custom]..removeAt(i)),
                  ),
                  child: Text(l.giveRemove),
                ),
              ],
            ),
          ),
        DashedButton(label: l.giveOther, onTap: () => _addOther(context)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.giveCondition,
              style: LiaText.body(size: 14, weight: 700, color: c.ink),
            ),
            const SizedBox(height: 8),
            LiaSegmented<bool>(
              values: const [false, true],
              labels: [l.giveNew, l.giveGood],
              selected: d.goodCondition,
              onChanged: (v) => ctx.set((d) => d.copyWith(goodCondition: v)),
            ),
          ],
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- Comment ----

String modeTitle(AppLocalizations l, DeliveryMode m) => switch (m) {
  DeliveryMode.relay => l.modeRelayTitle,
  DeliveryMode.inPerson => l.modeInPersonTitle,
  DeliveryMode.groupedParcel => l.modeGroupedTitle,
  DeliveryMode.suitcase => l.modeSuitcaseTitle,
  DeliveryMode.coach => l.modeCoachTitle,
  DeliveryMode.trip => l.modeTripTitle,
};

String modeBody(AppLocalizations l, DeliveryMode m) => switch (m) {
  DeliveryMode.relay => l.modeRelayBody,
  DeliveryMode.inPerson => l.modeInPersonBody,
  DeliveryMode.groupedParcel => l.modeGroupedBody,
  DeliveryMode.suitcase => l.modeSuitcaseBody,
  DeliveryMode.coach => l.modeCoachBody,
  DeliveryMode.trip => l.modeTripBody,
};

Widget modeIcon(DeliveryMode m) => switch (m) {
  DeliveryMode.relay => const LiaIcon(LiaIconPaths.store),
  DeliveryMode.inPerson => const LiaIcon(LiaIconPaths.hand),
  DeliveryMode.groupedParcel => const LiaIcon(LiaIconPaths.box),
  DeliveryMode.suitcase => const LiaIcon(LiaIconPaths.box),
  DeliveryMode.coach => const LiaIcon(LiaIconPaths.truck),
  DeliveryMode.trip => const LiaIcon(LiaIconPaths.plane),
};

class _HowStep extends StatelessWidget {
  const _HowStep(this.ctx, {required this.onNext});

  final _Ctx ctx;
  final ValueChanged<DeliveryMode> onNext;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final modes = ctx.country.deliveries;
    final selected = modes.contains(ctx.draft.mode)
        ? ctx.draft.mode!
        : modes.first;
    return _StepPage(
      title: l.giveHowTitle,
      button: LiaButton(
        label: l.continueLabel,
        onPressed: () {
          ctx.set(
            (d) => d.copyWith(
              mode: selected,
              departure: () => null,
              dropOff: () => null,
              slot: () => null,
            ),
          );
          onNext(selected);
        },
      ),
      body: [
        for (final m in modes)
          _Choice(
            leading: modeIcon(m),
            title: modeTitle(l, m),
            subtitle: modeBody(l, m),
            selected: selected == m,
            onTap: () => ctx.set((d) => d.copyWith(mode: m)),
          ),
      ],
    );
  }
}

/// A choice in a list: icon, words, a radio at the end, a line below. No box.
class _Choice extends StatelessWidget {
  const _Choice({
    this.leading,
    required this.title,
    this.subtitle,
    this.extra,
    required this.selected,
    required this.onTap,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;

  /// More under the words (the dates of a departure).
  final Widget? extra;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (leading != null) ...[
                IconTheme(
                  data: IconThemeData(color: c.ink, size: 26),
                  child: ExcludeSemantics(child: leading!),
                ),
                const SizedBox(width: 16),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: LiaText.body(
                        size: 17,
                        weight: selected ? 800 : 600,
                        color: c.ink,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: LiaText.body(
                          size: 13,
                          height: 18 / 13,
                          color: c.muted,
                        ),
                      ),
                    ],
                    ?extra,
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 24,
                height: 24,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? c.ink : c.line2,
                    width: 2,
                  ),
                ),
                child: selected
                    ? Center(
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: c.ink,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Départ ----

String _priceLabel(AppLocalizations l, _Ctx ctx, Departure dep) {
  if (dep.isFree) return l.giveFree;
  String show(int xof) =>
      ctx.country.displayXof(xof, locale: ctx.locale, withEquivalent: false);
  if (dep.flatPrice != null && dep.flatPrice! > 0) {
    return l.givePerParcel(show(dep.costXof(1)));
  }
  return l.givePerKg(show(dep.costXof(1)));
}

class _DepartureStep extends ConsumerWidget {
  const _DepartureStep(this.ctx, {required this.onNext});

  final _Ctx ctx;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final mode = ctx.draft.mode ?? DeliveryMode.groupedParcel;
    final departures = ref.watch(departuresProvider(mode));
    final sub = switch (mode) {
      DeliveryMode.suitcase => l.giveDepSubSuitcase,
      DeliveryMode.coach => l.giveDepSubCoach,
      _ => l.giveDepSubGrouped,
    };
    return departures.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _StepPage(
        title: l.giveDepartureTitle,
        body: [
          Text(l.exploreErrorBody),
          FilledButton(
            onPressed: () => ref.invalidate(departuresProvider(mode)),
            child: Text(l.retry),
          ),
        ],
        button: const SizedBox.shrink(),
      ),
      data: (list) {
        final selected =
            list.where((x) => x.id == ctx.draft.departure?.id).firstOrNull ??
            list.firstOrNull;
        return _StepPage(
          title: l.giveDepartureTitle,
          subtitle: sub,
          button: LiaButton(
            label: l.continueLabel,
            onPressed: selected == null
                ? null
                : () {
                    ctx.set(
                      (d) => d.copyWith(
                        departure: () => selected,
                        dropOff: () => null,
                      ),
                    );
                    onNext();
                  },
          ),
          body: [
            for (final dep in list)
              _DepartureCard(
                dep: dep,
                selected: selected?.id == dep.id,
                price: _priceLabel(l, ctx, dep),
                dateFormat: ctx.day,
                onTap: () => ctx.set(
                  (d) => d.copyWith(departure: () => dep, dropOff: () => null),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DepartureCard extends StatelessWidget {
  const _DepartureCard({
    required this.dep,
    required this.selected,
    required this.price,
    required this.dateFormat,
    required this.onTap,
  });

  final Departure dep;
  final bool selected;
  final String price;
  final DateFormat dateFormat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    Widget cell(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: LiaText.body(size: 12, color: c.muted)),
          Text(value, style: LiaText.body(size: 14, weight: 700, color: c.ink)),
        ],
      ),
    );
    return _Choice(
      title: dep.title,
      selected: selected,
      onTap: onTap,
      subtitle: dep.traveller != null
          ? dep.route
          : l.giveDepositBefore(dateFormat.format(dep.depositBy)),
      extra: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Row(
            children: [
              cell(l.giveDeposit, dateFormat.format(dep.depositBy)),
              cell(l.giveDeparture, dateFormat.format(dep.departsOn)),
              cell(l.giveArrival, dep.arrival),
            ],
          ),
          if (dep.fill > 0) ...[
            const SizedBox(height: 12),
            ThreadProgress(have: dep.fill * 100, want: 100, height: 8),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  dep.availability ?? '',
                  style: LiaText.body(size: 13, color: c.muted),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  price,
                  textAlign: TextAlign.end,
                  style: LiaText.body(size: 14, weight: 800, color: c.ink),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Dépôt ----

class _DropOffStep extends ConsumerWidget {
  const _DropOffStep(this.ctx, {required this.onNext});

  final _Ctx ctx;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final d = ctx.draft;
    final dep = d.departure;
    final mode = d.mode ?? DeliveryMode.groupedParcel;
    if (dep == null) return const SizedBox.shrink();
    final suitcase = mode == DeliveryMode.suitcase;
    final points = suitcase
        ? const AsyncData<List<DropOffPoint>>([])
        : ref.watch(dropOffPointsProvider(mode));
    final list = points.value ?? const <DropOffPoint>[];
    final selected =
        list.where((p) => p.id == d.dropOff?.id).firstOrNull ??
        list.firstOrNull;
    final kg = d.kg(ctx.association);
    final cost = dep.costXof(kg);
    String show(int xof) =>
        ctx.country.displayXof(xof, locale: ctx.locale, withEquivalent: false);
    final perKg = (dep.pricePerKg ?? 0) > 0 && (dep.flatPrice ?? 0) == 0;
    final who = dep.traveller ?? '';
    return _StepPage(
      title: suitcase ? l.giveMeetTitle(who) : l.giveDropTitle,
      subtitle: suitcase
          ? l.giveMeetSub(
              dep.route ?? '',
              ctx.day.format(dep.departsOn),
              who,
              ctx.day.format(dep.depositBy),
            )
          : l.giveDropSub(ctx.day.format(dep.depositBy)),
      button: LiaButton(
        label: l.continueLabel,
        onPressed: () {
          ctx.set((d) => d.copyWith(dropOff: () => selected));
          onNext();
        },
      ),
      body: [
        if (suitcase)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.line)),
            ),
            child: Row(
              children: [
                const LiaBrandIcon(LiaBrandIcons.explorer, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dep.meeting ?? '',
                        style: LiaText.body(
                          size: 14,
                          weight: 700,
                          color: c.ink,
                        ),
                      ),
                      Text(
                        l.giveMeetNote,
                        style: LiaText.body(size: 13, color: c.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          for (final p in list)
            _Choice(
              leading: const LiaBrandIcon(LiaBrandIcons.explorer),
              title: p.name,
              subtitle: [p.city, if (p.hours != null) p.hours!].join(' · '),
              selected: selected?.id == p.id,
              onTap: () => ctx.set((d) => d.copyWith(dropOff: () => p)),
            ),
        if (perKg)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.giveWeight,
                      style: LiaText.body(size: 15, weight: 700, color: c.ink),
                    ),
                    Text(
                      l.giveWeightSub,
                      style: LiaText.body(size: 13, color: c.muted),
                    ),
                  ],
                ),
              ),
              QuantityStepper(
                value: kg,
                min: 1,
                lessLabel: l.giveLessKg,
                moreLabel: l.giveMoreKg,
                onChanged: (v) => ctx.set((d) => d.copyWith(weightKg: () => v)),
              ),
            ],
          ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.giveTransport,
                      style: LiaText.body(size: 14, weight: 700, color: c.ink),
                    ),
                    Text(
                      cost == 0
                          ? l.giveTransportFree
                          : perKg
                          ? l.giveTransportKg(kg, show(dep.costXof(1)))
                          : l.giveTransportFlat,
                      style: LiaText.body(
                        size: 13,
                        height: 18 / 13,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                cost == 0 ? l.giveFree : show(cost),
                style: LiaText.mono(
                  size: 17,
                  weight: 700,
                ).copyWith(color: c.ink),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.giveToPrepare,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            for (final t in [l.giveTodo1, l.giveTodo2, l.giveTodo3])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Knot(width: 18, color: c.ink),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        t,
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
        ),
      ],
    );
  }
}

// --------------------------------------------------------------- Séjour ----

class _TripStep extends StatelessWidget {
  const _TripStep(this.ctx, {required this.onNext});

  final _Ctx ctx;
  final VoidCallback onNext;

  DateTime get _from =>
      ctx.draft.tripFrom ?? DateTime.now().add(const Duration(days: 14));
  DateTime get _to => ctx.draft.tripTo ?? _from.add(const Duration(days: 18));

  Future<void> _pick(BuildContext context, bool from) async {
    final initial = from ? _from : _to;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked == null) return;
    ctx.set((d) {
      final f = from ? picked : _from;
      var t = from ? _to : picked;
      if (t.isBefore(f)) t = f;
      return d.copyWith(tripFrom: f, tripTo: t);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = DateFormat.yMMMMd(ctx.locale);
    Widget field(String label, DateTime value, bool from) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: LiaText.body(size: 14, weight: 700, color: c.ink)),
          const SizedBox(height: 6),
          Material(
            color: c.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: c.line),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _pick(context, from),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        fmt.format(value),
                        style: LiaText.body(size: 15, color: c.ink),
                      ),
                    ),
                    LiaBrandIcon(
                      LiaBrandIcons.departs,
                      size: 20,
                      color: c.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return _StepPage(
      title: l.giveTripTitle,
      subtitle: l.giveTripSub,
      button: LiaButton(
        label: l.continueLabel,
        onPressed: () {
          ctx.set((d) => d.copyWith(tripFrom: _from, tripTo: _to));
          onNext();
        },
      ),
      body: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            field(l.giveArrivalDate, _from, true),
            const SizedBox(width: 12),
            field(l.giveDepartureDate, _to, false),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Quand ----

class _WhenStep extends ConsumerStatefulWidget {
  const _WhenStep(this.ctx, {required this.onNext});

  final _Ctx ctx;
  final VoidCallback onNext;

  @override
  ConsumerState<_WhenStep> createState() => _WhenStepState();
}

class _WhenStepState extends ConsumerState<_WhenStep> {
  DateTime? _day;
  bool _morning = true;

  @override
  void initState() {
    super.initState();
    final s = widget.ctx.draft.slot;
    if (s != null) {
      _day = s.day;
      _morning = s.isMorning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final ctx = widget.ctx;
    final mode = ctx.draft.mode ?? DeliveryMode.relay;
    final slots = ref.watch(slotsProvider(mode));
    final relay = mode == DeliveryMode.relay;
    return slots.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => _StepPage(
        title: relay ? l.giveWhenDropTitle : l.giveWhenVisitTitle,
        body: [
          Text(l.exploreErrorBody),
          FilledButton(
            onPressed: () => ref.invalidate(slotsProvider(mode)),
            child: Text(l.retry),
          ),
        ],
        button: const SizedBox.shrink(),
      ),
      data: (all) {
        final days = {for (final s in all) s.day}.toList()..sort();
        final shownDays = days.take(5).toList();
        final day = shownDays.contains(_day)
            ? _day!
            : (shownDays.isEmpty ? null : shownDays.first);
        final today = DateTime.now();
        bool isToday(DateTime d) =>
            d.year == today.year &&
            d.month == today.month &&
            d.day == today.day;
        DropSlot? find(bool morning) => all
            .where((s) => day != null && s.day == day && s.isMorning == morning)
            .firstOrNull;
        final hasMorning = find(true) != null;
        final hasAfternoon = find(false) != null;
        final morning = hasMorning && (_morning || !hasAfternoon);
        final chosen = find(morning);
        return _StepPage(
          title: relay ? l.giveWhenDropTitle : l.giveWhenVisitTitle,
          subtitle: relay ? l.giveWhenRelaySub : l.giveWhenVisitSub,
          button: LiaButton(
            label: l.continueLabel,
            onPressed: chosen == null
                ? null
                : () {
                    ctx.set((d) => d.copyWith(slot: () => chosen));
                    widget.onNext();
                  },
          ),
          body: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.giveDay,
                  style: LiaText.body(size: 14, weight: 700, color: c.ink),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (var i = 0; i < shownDays.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _DayChip(
                          weekday: isToday(shownDays[i])
                              ? l.giveToday
                              : DateFormat.E(ctx.locale).format(shownDays[i]),
                          number: shownDays[i].day,
                          selected: day == shownDays[i],
                          onTap: () => setState(() => _day = shownDays[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.giveMoment,
                  style: LiaText.body(size: 14, weight: 700, color: c.ink),
                ),
                const SizedBox(height: 8),
                if (hasMorning)
                  _Choice(
                    title: l.giveMorning,
                    subtitle: l.giveMorningSub,
                    selected: morning,
                    onTap: () => setState(() => _morning = true),
                  ),
                if (hasMorning && hasAfternoon) const SizedBox(height: 10),
                if (hasAfternoon)
                  _Choice(
                    title: l.giveAfternoon,
                    subtitle: l.giveAfternoonSub,
                    selected: !morning,
                    onTap: () => setState(() => _morning = false),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.weekday,
    required this.number,
    required this.selected,
    required this.onTap,
  });

  final String weekday;
  final int number;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.ink : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? c.ink : c.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  weekday,
                  maxLines: 1,
                  style: LiaText.body(
                    size: 12,
                    color: selected ? c.paper : c.muted,
                  ),
                ),
                Text(
                  '$number',
                  style: LiaText.mono(
                    size: 18,
                    weight: 700,
                  ).copyWith(color: selected ? c.paper : c.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- Vérifier ----

class _ReviewStep extends StatelessWidget {
  const _ReviewStep(
    this.ctx, {
    required this.sending,
    required this.onEdit,
    required this.onSend,
  });

  final _Ctx ctx;
  final bool sending;
  final ValueChanged<GiveStep> onEdit;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final d = ctx.draft;
    final a = ctx.association;
    final mode = d.mode ?? ctx.country.deliveries.first;
    final dep = d.departure;
    final first = a.needs
        .where((n) => (d.quantities[n.id] ?? 0) > 0)
        .firstOrNull;
    final kg = d.kg(a);
    String show(int xof) =>
        ctx.country.displayXof(xof, locale: ctx.locale, withEquivalent: false);

    final rows = <Widget>[
      ReviewRow(
        first: true,
        leading: first != null
            ? LiaObject(first.picture, size: 48, angle: -0.06)
            : const LiaIcon(LiaIconPaths.gift, size: 28),
        label: l.giveRowWhat,
        value: offerSummary(a, d, l),
        detail: d.goodCondition ? l.giveGood : l.giveNew,
        onEdit: () => onEdit(GiveStep.what),
      ),
      ReviewRow(
        leading: modeIcon(mode),
        label: l.giveRowHow,
        value: modeTitle(l, mode),
        detail: dep != null
            ? dep.title
            : mode == DeliveryMode.relay
            ? l.giveDeliveredThursday
            : modeBody(l, mode),
        onEdit: () => onEdit(GiveStep.how),
      ),
    ];
    if (mode == DeliveryMode.trip) {
      final fmt = DateFormat.yMMMMd(ctx.locale);
      rows.add(
        ReviewRow(
          leading: const LiaBrandIcon(LiaBrandIcons.departs, size: 28),
          label: l.giveRowWhen,
          value: l.giveDuringStay,
          detail: l.giveStayDates(
            fmt.format(d.tripFrom ?? DateTime.now()),
            fmt.format(d.tripTo ?? DateTime.now()),
          ),
          onEdit: () => onEdit(GiveStep.trip),
        ),
      );
    } else if (dep != null) {
      final cost = dep.costXof(kg);
      rows.add(
        ReviewRow(
          leading: const LiaBrandIcon(LiaBrandIcons.explorer, size: 28),
          label: l.giveRowDrop,
          value: dep.traveller != null
              ? l.giveMeetTitle(dep.traveller!)
              : (d.dropOff?.name ?? dep.title),
          detail:
              '${l.giveDepositBefore(ctx.day.format(dep.depositBy))} · ${cost == 0 ? l.giveFree : l.giveTransportSummary(show(cost))}',
          onEdit: () => onEdit(GiveStep.departure),
        ),
      );
    } else if (d.slot != null) {
      final s = d.slot!;
      rows.add(
        ReviewRow(
          leading: SizedBox(
            width: 28,
            child: Text(
              '${s.start.day}',
              textAlign: TextAlign.center,
              style: LiaText.display(
                size: 24,
                letterSpacing: -0.5,
              ).copyWith(color: c.ink),
            ),
          ),
          label: l.giveRowWhen,
          value: DateFormat.MMMMEEEEd(ctx.locale).format(s.start),
          detail: s.isMorning ? l.giveMorning : l.giveAfternoon,
          onEdit: () => onEdit(GiveStep.when),
        ),
      );
    }
    return _StepPage(
      title: l.giveReviewTitle,
      button: LiaButton(
        label: l.giveSend,
        busy: sending,
        onPressed: d.engaged ? onSend : null,
      ),
      body: [
        Column(children: rows),
        CheckRow(
          label: ctx.abroad && mode != DeliveryMode.trip
              ? l.giveCommitDrop
              : l.giveCommitCome,
          value: d.engaged,
          onChanged: (v) => ctx.set((d) => d.copyWith(engaged: v)),
        ),
      ],
    );
  }
}

/// "Que souhaitez-vous offrir d'autre ?": the dialog owns its text field, so it
/// is only released once the dialog has finished closing.
class _OtherItemDialog extends StatefulWidget {
  const _OtherItemDialog();

  @override
  State<_OtherItemDialog> createState() => _OtherItemDialogState();
}

class _OtherItemDialogState extends State<_OtherItemDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.giveOtherTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l.giveOtherHint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.back),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l.giveAdd),
        ),
      ],
    );
  }
}
