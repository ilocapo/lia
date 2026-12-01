import 'package:flutter/material.dart';
import 'package:lia_core/lia_core.dart';

/// "Vérifiée": small badge with a tick, used in lists and on the page.
class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
      decoration: BoxDecoration(
        color: c.soft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle),
            child: Center(
              child: LiaIcon(LiaIconPaths.check, size: 11, color: c.paper),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            AppLocalizations.of(context).verifiedBadge,
            style: LiaText.body(size: 12, weight: 600, color: c.ink),
          ),
        ],
      ),
    );
  }
}
