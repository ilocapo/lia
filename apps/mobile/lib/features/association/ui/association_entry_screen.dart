import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../../../app/routes.dart';

/// No free sign-up: the Lia team adds each association after a visit.
class AssociationEntryScreen extends ConsumerWidget {
  const AssociationEntryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return LiaPage(
      title: l.assoEntryTitle,
      subtitle: l.assoEntrySubtitle,
      gap: 12,
      body: [
        _DoorCard(
          illustration: LiaIllustration.etiquette,
          sunPlate: true,
          title: l.assoInvitedTitle,
          body: l.assoInvitedBody,
          strong: true,
          onTap: () => context.push(Routes.associationActivate),
        ),
        _DoorCard(
          illustration: LiaIllustration.lienColis,
          title: l.assoJoinTitle,
          body: l.assoJoinBody,
          onTap: () => context.push(Routes.associationJoin),
        ),
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.assoAlreadyActive,
                style: Theme.of(context).textTheme.labelSmall,
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: c.ink),
                onPressed: () {
                  ref
                      .read(entryStateProvider.notifier)
                      .startSignIn(SignInMode.association);
                  context.push('${Routes.signIn}?mode=association');
                },
                child: Text(l.signInLink),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DoorCard extends StatelessWidget {
  const _DoorCard({
    required this.illustration,
    required this.title,
    required this.body,
    required this.onTap,
    this.sunPlate = false,
    this.strong = false,
  });

  final LiaIllustration illustration;
  final String title;
  final String body;
  final VoidCallback onTap;
  final bool sunPlate;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: strong ? c.ink : c.line,
          width: strong ? 1.5 : 1,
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
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: sunPlate ? c.sun : c.plate,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ExcludeSemantics(
                      child: Image.asset(
                        illustration.asset,
                        package: 'lia_core',
                      ),
                    ),
                  ),
                  const Spacer(),
                  LiaIcon(LiaIconPaths.caret, size: 18, color: c.ink),
                ],
              ),
              const SizedBox(height: 10),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                body,
                style: LiaText.body(size: 14, height: 20 / 14, color: c.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
