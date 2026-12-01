import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../../../app/routes.dart';
import '../../shell/ui/ask_account_sheet.dart';
import '../../shell/ui/tour.dart';
import '../data/home_repository.dart';

/// Home: greeting, need of the day, categories. Completed in phase 4
/// (departures or relay point, sponsorship, events, nearby associations).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final entry = ref.watch(entryStateProvider);
    final profile = ref.watch(profileProvider).value;
    final hero = ref.watch(heroNeedProvider);
    final categories = ref.watch(categoriesProvider);
    final keys = ref.watch(tourKeysProvider);
    final today = toBeginningOfSentenceCase(
      DateFormat.MMMMEEEEd(locale).format(DateTime.now()),
    );
    final guest = profile == null;

    void needAccount(String route) =>
        showAskAccountSheet(context, ref, route: route);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: c.ink,
          onRefresh: () async {
            ref.invalidate(heroNeedProvider);
            ref.invalidate(categoriesProvider);
            await ref.read(heroNeedProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(today, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 2),
                        Semantics(
                          header: true,
                          child: Text(
                            guest || (profile.firstName ?? '').isEmpty
                                ? l.homeHelloGuest
                                : l.homeHello(profile.firstName!),
                            style: theme.textTheme.headlineLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                  LiaIconButton(
                    icon: LiaIconPaths.chat,
                    tooltip: l.messages,
                    onPressed: () => guest
                        ? needAccount(Routes.messages)
                        : context.push(Routes.messages),
                  ),
                  const SizedBox(width: 8),
                  LiaIconButton(
                    icon: LiaIconPaths.bell,
                    tooltip: l.notifications,
                    onPressed: () => guest
                        ? needAccount(Routes.notifications)
                        : context.push(Routes.notifications),
                  ),
                ],
              ),
              if (entry.guest && guest) ...[
                const SizedBox(height: 20),
                _GuestRibbon(onCreate: () => needAccount(Routes.home)),
              ],
              const SizedBox(height: 24),
              KeyedSubtree(
                key: keys.hero,
                child: hero.when(
                  data: (need) => need == null
                      ? const SizedBox.shrink()
                      : _HeroCard(
                          need: need,
                          onOpen: () =>
                              context.push(Routes.association(need.orgSlug)),
                          onHelp: () => guest
                              ? needAccount(Routes.association(need.orgSlug))
                              : context.push(Routes.association(need.orgSlug)),
                        ),
                  loading: () => Container(
                    height: 220,
                    decoration: BoxDecoration(
                      color: c.soft,
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  error: (_, _) => _LoadError(
                    onRetry: () => ref.invalidate(heroNeedProvider),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.whatIsMissing,
                      style: theme.textTheme.headlineMedium,
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: c.muted),
                    onPressed: () => context.go(Routes.explore),
                    child: Text(l.seeAll),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              KeyedSubtree(
                key: keys.categories,
                child: categories.when(
                  data: (cats) => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final cat in cats)
                          SizedBox(
                            width: 92,
                            child: Semantics(
                              button: true,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () => context.go(
                                  '${Routes.explore}?category=${cat.id}',
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                    vertical: 4,
                                  ),
                                  child: Column(
                                    children: [
                                      AspectRatio(
                                        aspectRatio: 1,
                                        child: LayoutBuilder(
                                          builder: (context, box) =>
                                              IllustrationPlate(
                                                cat.picture,
                                                size: box.maxWidth,
                                                radius: 18,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        cat.label(locale),
                                        textAlign: TextAlign.center,
                                        // Whole words only: a long word shrinks a little instead of breaking.
                                        maxLines: 2,
                                        softWrap: true,
                                        overflow: TextOverflow.visible,
                                        style: LiaText.body(
                                          size: 12,
                                          weight: 600,
                                          height: 15 / 12,
                                          color: c.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  loading: () => const SizedBox(height: 90),
                  error: (_, _) => _LoadError(
                    onRetry: () => ref.invalidate(categoriesProvider),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuestRibbon extends StatelessWidget {
  const _GuestRibbon({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: c.sun,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l.guestRibbon,
              style: LiaText.body(
                size: 14,
                weight: 600,
                height: 19 / 14,
                color: c.onSun,
              ),
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: c.onSun,
              foregroundColor: LiaColors.light.paper,
              minimumSize: const Size(0, 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              textStyle: LiaText.body(size: 14, weight: 600),
            ),
            onPressed: onCreate,
            child: Text(l.guestRibbonButton),
          ),
        ],
      ),
    );
  }
}

/// Big yellow card: the thread with ten knots filled as items arrive.
class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.need,
    required this.onOpen,
    required this.onHelp,
  });

  final HeroNeed need;
  final VoidCallback onOpen;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final ink = c.onSun;
    const knots = 10;
    final filled = (need.ratio * knots).floor();
    return Material(
      color: c.sun,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Stack(
          children: [
            Positioned(
              right: 6,
              top: -6,
              child: Transform.rotate(
                angle: 0.21,
                child: ExcludeSemantics(
                  child: Image.asset(
                    LiaIllustration.etiquette.asset,
                    package: 'lia_core',
                    width: 84,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.needOfDay(need.city),
                    style: LiaText.body(size: 13, weight: 600, color: ink),
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: Text(
                      l.needHeroTitle(
                        need.missing,
                        need.unitPlural,
                        need.orgShortName,
                      ),
                      style: LiaText.display(size: 27).copyWith(color: ink),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    label: '${need.received} / ${need.wanted}',
                    child: SizedBox(
                      height: 22,
                      child: CustomPaint(
                        painter: _KnotThreadPainter(
                          knots: knots,
                          filled: filled,
                          color: ink,
                          background: c.sun,
                        ),
                        size: const Size(double.infinity, 22),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.needHeroProgress(need.received, need.missing),
                          style: LiaText.body(
                            size: 13,
                            height: 18 / 13,
                            color: ink,
                          ),
                        ),
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: ink,
                          foregroundColor: LiaColors.light.paper,
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          textStyle: LiaText.body(size: 14, weight: 600),
                        ),
                        onPressed: onHelp,
                        child: Text(l.helpButton),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KnotThreadPainter extends CustomPainter {
  _KnotThreadPainter({
    required this.knots,
    required this.filled,
    required this.color,
    required this.background,
  });

  final int knots;
  final int filled;
  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // "M4 11 C60 3 100 19 155 11 S250 3 306 11" in a 310×22 box.
    final sx = w / 310, sy = h / 22;
    final path = Path()
      ..moveTo(4 * sx, 11 * sy)
      ..cubicTo(60 * sx, 3 * sy, 100 * sx, 19 * sy, 155 * sx, 11 * sy)
      ..cubicTo(210 * sx, 3 * sy, 250 * sx, 3 * sy, 306 * sx, 11 * sy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final metric = path.computeMetrics().first;
    for (var i = 0; i < knots; i++) {
      final x = 5.5 + (w - 11) * i / (knots - 1);
      // Knot centred on the thread at that x.
      final t = (x / w).clamp(0.0, 1.0);
      final pos =
          metric.getTangentForOffset(metric.length * t)?.position ??
          Offset(x, h / 2);
      final center = Offset(x, pos.dy);
      canvas.drawCircle(
        center,
        5.5,
        Paint()..color = i < filled ? color : background,
      );
      canvas.drawCircle(
        center,
        5.5,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(_KnotThreadPainter old) =>
      old.filled != filled ||
      old.color != color ||
      old.background != background;
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.soft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(child: Text('${l.homeLoadError} ${l.offlineMessage}')),
          const SizedBox(width: 10),
          OutlinedButton(onPressed: onRetry, child: Text(l.retry)),
        ],
      ),
    );
  }
}
