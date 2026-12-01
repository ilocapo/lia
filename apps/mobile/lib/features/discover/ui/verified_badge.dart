import 'package:flutter/material.dart';
import 'package:lia_core/lia_core.dart';

/// "Vérifiée": a green pill with a shield and a tick (brand book, "Écrans
/// clés"). The word is always there: colour alone never says it.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? c.paper : Colors.white;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      decoration: BoxDecoration(
        color: c.ok,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LiaBrandIcon(LiaBrandIcons.verifiee, size: 16, color: fg),
          const SizedBox(width: 5),
          Text(
            AppLocalizations.of(context).verifiedBadge,
            style: LiaText.body(size: 12, weight: 700, color: fg),
          ),
        ],
      ),
    );
  }
}
