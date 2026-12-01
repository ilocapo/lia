import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../../../app/routes.dart';
import 'ask_account_sheet.dart';
import 'tour.dart';

/// Main navigation: Home, Explore, the yellow + (help now), News, Me.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final keys = ref.watch(tourKeysProvider);
    final signedIn = ref.watch(profileProvider).value != null;
    final tour =
        ref.watch(entryStateProvider).tourPending &&
        signedIn &&
        shell.currentIndex == 0;

    void onTab(int branch) {
      // "Me" needs an account.
      if (branch == 3 && !signedIn) {
        showAskAccountSheet(context, ref, route: Routes.me, forMySpace: true);
        return;
      }
      shell.goBranch(branch, initialLocation: branch == shell.currentIndex);
    }

    return Stack(
      children: [
        Scaffold(
          body: shell,
          bottomNavigationBar: _TabBar(
            index: shell.currentIndex,
            onTab: onTab,
            fabKey: keys.fab,
            meKey: keys.meTab,
            onFab: () => signedIn
                ? context.push(Routes.helpNow)
                : showAskAccountSheet(context, ref, route: Routes.helpNow),
            labels: [l.tabHome, l.tabExplore, l.tabNews, l.tabMe],
            fabLabel: l.fabLabel,
          ),
        ),
        if (tour) const Positioned.fill(child: TourOverlay()),
      ],
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.index,
    required this.onTab,
    required this.onFab,
    required this.labels,
    required this.fabLabel,
    required this.fabKey,
    required this.meKey,
  });

  final int index;
  final ValueChanged<int> onTab;
  final VoidCallback onFab;
  final List<String> labels;
  final String fabLabel;
  final Key fabKey;
  final Key meKey;

  // Brand icons (24 grid) for Home, Explore and Me; News keeps its Phosphor icon.
  static const _icons = [
    LiaBrandIcons.accueil,
    LiaBrandIcons.explorer,
    LiaIconPaths.news,
    LiaBrandIcons.moi,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget tab(int i) => Expanded(
      child: Semantics(
        key: i == 3 ? meKey : null,
        selected: i == index,
        button: true,
        label: labels[i],
        excludeSemantics: true,
        child: InkWell(
          onTap: () => onTab(i),
          child: SizedBox(
            height: 58,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                i == 2
                    ? LiaIcon(
                        _icons[i],
                        size: 24,
                        color: i == index ? c.link : c.muted,
                      )
                    : LiaBrandIcon(
                        _icons[i],
                        size: 26,
                        color: i == index ? c.link : c.muted,
                      ),
                const SizedBox(height: 3),
                Text(
                  labels[i],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LiaText.body(
                    size: 11,
                    weight: i == index ? 700 : 500,
                    color: i == index ? c.link : c.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              tab(0),
              tab(1),
              // Fixed height: the bar must never grow (it would squeeze the screen).
              SizedBox(
                width: 72,
                height: 58,
                child: OverflowBox(
                  maxHeight: 70,
                  child: Transform.translate(
                    offset: const Offset(0, -14),
                    child: Semantics(
                      button: true,
                      label: fabLabel,
                      excludeSemantics: true,
                      child: Tooltip(
                        message: fabLabel,
                        child: PressScale(
                          child: Material(
                            key: fabKey,
                            color: c.sun,
                            shape: CircleBorder(
                              side: BorderSide(color: c.paper, width: 4),
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: onFab,
                              child: SizedBox.square(
                                dimension: 58,
                                child: Center(
                                  child: LiaIcon(
                                    LiaIconPaths.plus,
                                    size: 26,
                                    color: c.onSun,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              tab(2),
              tab(3),
            ],
          ),
        ),
      ),
    );
  }
}
