import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import '../../discover/ui/association_screen.dart';
import '../data/give_repository.dart';

/// "Comment voulez-vous aider ?": an object first (the one built so far), then
/// money, every month, time, or a collection with others, as a plain list.
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final association = ref.watch(associationProvider(slug)).value;
    void go(String route) => context.push(route);
    return LiaPage(
      contextLabel: association == null
          ? null
          : l.helpContext(association.shortName),
      onBack: () => context.canPop()
          ? context.pop()
          : context.go(Routes.association(slug)),
      title: l.helpTitle,
      gap: 8,
      body: [
        Semantics(
          button: true,
          child: Material(
            color: c.sun,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () {
                ref.read(offerDraftProvider.notifier).start(slug);
                go(Routes.give(slug));
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 96,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Positioned(
                            left: 0,
                            top: 0,
                            child: LiaObject(
                              LiaIllustration.cartable,
                              size: 100,
                              angle: -0.08,
                            ),
                          ),
                          const Positioned(
                            left: 86,
                            top: 14,
                            child: LiaObject(
                              LiaIllustration.cahier,
                              size: 84,
                              angle: 0.1,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: LiaIcon(
                              LiaIconPaths.caret,
                              size: 20,
                              color: c.onSun,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.helpObjectTitle,
                      style: LiaText.display(
                        size: 26,
                        letterSpacing: -0.4,
                      ).copyWith(color: c.onSun),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.helpObjectBody,
                      style: LiaText.body(
                        size: 15,
                        height: 21 / 15,
                        color: c.onSun,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _Way(
          object: LiaIllustration.etiquette,
          tilt: 0.09,
          title: l.helpMoneyTitle,
          body: l.helpMoneyBody,
          onTap: () => go('${Routes.association(slug)}/give/money'),
        ),
        _Way(
          object: LiaIllustration.lienCahier,
          tilt: -0.05,
          title: l.helpMonthlyTitle,
          body: l.helpMonthlyBody,
          onTap: () => go(Routes.monthly),
        ),
        _Way(
          object: LiaIllustration.livre,
          tilt: 0.04,
          title: l.helpTimeTitle,
          body: l.helpTimeBody,
          onTap: () => go(Routes.volunteer),
        ),
        _Way(
          icon: LiaBrandIcons.collecte,
          title: l.helpGroupTitle,
          body: l.helpGroupBody,
          onTap: () => go(Routes.newCollection),
          last: true,
        ),
      ],
    );
  }
}

/// One way to help, as a line of a list: a drawing, two sentences, a caret.
class _Way extends StatelessWidget {
  const _Way({
    this.object,
    this.icon,
    this.tilt = 0,
    required this.title,
    required this.body,
    required this.onTap,
    this.last = false,
  });

  final LiaIllustration? object;
  final String? icon;
  final double tilt;
  final String title;
  final String body;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                child: object != null
                    ? LiaObject(object!, size: 60, angle: tilt)
                    : Center(
                        child: LiaBrandIcon(icon!, size: 30, color: c.ink),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: LiaText.display(
                        size: 19,
                        weight: 700,
                        letterSpacing: -0.2,
                      ).copyWith(color: c.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
                      style: LiaText.body(
                        size: 13,
                        height: 18 / 13,
                        color: c.muted,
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
    );
  }
}
