import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import '../../discover/ui/association_screen.dart';
import '../data/give_repository.dart';

/// "Comment voulez-vous aider ?": an object, money, every month, time, or a
/// collection with others. Only the object path is built so far.
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final association = ref.watch(associationProvider(slug)).value;
    void soon(String route) => context.push(route);
    return LiaPage(
      contextLabel: association == null
          ? null
          : l.helpContext(association.shortName),
      onBack: () => context.canPop()
          ? context.pop()
          : context.go(Routes.association(slug)),
      title: l.helpTitle,
      subtitle: l.helpSub,
      gap: 14,
      body: [
        _BigCard(
          illustration: LiaIllustration.cartable,
          title: l.helpObjectTitle,
          body: l.helpObjectBody,
          outlined: true,
          onTap: () {
            ref.read(offerDraftProvider.notifier).start(slug);
            context.push(Routes.give(slug));
          },
        ),
        _BigCard(
          illustration: LiaIllustration.etiquette,
          title: l.helpMoneyTitle,
          body: l.helpMoneyBody,
          filled: true,
          onTap: () => soon('${Routes.association(slug)}/give/money'),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _SmallCard(
                illustration: LiaIllustration.cahier,
                title: l.helpMonthlyTitle,
                body: l.helpMonthlyBody,
                onTap: () => soon(Routes.monthly),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SmallCard(
                illustration: LiaIllustration.livre,
                title: l.helpTimeTitle,
                body: l.helpTimeBody,
                onTap: () => soon(Routes.volunteer),
              ),
            ),
          ],
        ),
        Semantics(
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => soon(Routes.newCollection),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.line2, width: 1.5),
              ),
              child: Row(
                children: [
                  const LiaIconTile(LiaBrandIcons.collecte, size: 44),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.helpGroupTitle,
                          style: LiaText.body(
                            size: 14,
                            weight: 700,
                            color: c.ink,
                          ),
                        ),
                        Text(
                          l.helpGroupBody,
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
        ),
      ],
    );
  }
}

class _BigCard extends StatelessWidget {
  const _BigCard({
    required this.illustration,
    required this.title,
    required this.body,
    required this.onTap,
    this.outlined = false,
    this.filled = false,
  });

  final LiaIllustration illustration;
  final String title;
  final String body;
  final VoidCallback onTap;
  final bool outlined;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = filled ? c.onSun : c.ink;
    return Semantics(
      button: true,
      child: Material(
        color: filled ? c.sun : c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: outlined ? c.ink : c.line,
            width: outlined ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IllustrationPlate(illustration, size: 54, radius: 16),
                    const Spacer(),
                    LiaIcon(LiaIconPaths.caret, size: 18, color: fg),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(color: fg),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: LiaText.body(
                    size: 14,
                    height: 20 / 14,
                    weight: filled ? 500 : 400,
                    color: filled ? fg : c.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.illustration,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final LiaIllustration illustration;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: c.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IllustrationPlate(illustration, size: 44, radius: 14),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: LiaText.body(size: 15, weight: 700, color: c.ink),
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
        ),
      ),
    );
  }
}
