import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import '../data/give_models.dart';
import 'link_done_screen.dart';

/// "Le lien est fait." after an offer was sent. Without a receipt (the preview
/// with no database) it shows an example, clearly the one of the brand book.
class GiveDonePage extends ConsumerWidget {
  const GiveDonePage({super.key, this.receipt});

  final OfferReceipt? receipt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final r = receipt;
    final profile = ref.watch(profileProvider).value;
    final fmt = DateFormat.MMMMd(Localizations.localeOf(context).languageCode);
    final abroad = r?.abroad ?? true;
    final by = r?.depositBy ?? DateTime.now().add(const Duration(days: 11));
    return LinkDoneScreen(
      name: r == null ? 'Aïssatou' : profile?.firstName,
      detail: l.giveDoneDetail(
        r?.orgName ?? 'Les Colombes',
        r?.what ?? '12 cahiers',
      ),
      steps: [
        LinkStep(title: l.linkStepSent, done: true),
        LinkStep(title: l.giveDoneStepConfirm),
        LinkStep(
          title: abroad
              ? l.giveDoneStepDropAbroad(fmt.format(by))
              : l.giveDoneStepDropLocal,
        ),
        LinkStep(title: l.giveDoneStepPhoto),
      ],
      onFollow: () => context.go(Routes.tracking(r?.trackingCode ?? 'demo')),
    );
  }
}
