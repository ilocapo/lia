import 'package:flutter/material.dart';
import 'package:lia_core/lia_core.dart';

/// "Comment on vérifie les associations": the four steps behind the badge.
class TrustScreen extends StatelessWidget {
  const TrustScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final steps = [
      (l.trustStep1Title, l.trustStep1Body),
      (l.trustStep2Title, l.trustStep2Body),
      (l.trustStep3Title, l.trustStep3Body),
      (l.trustStep4Title, l.trustStep4Body),
    ];
    return LiaPage(
      title: l.trustTitle,
      subtitle: l.trustSub,
      body: [
        for (var i = 0; i < steps.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: c.ink,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: LiaIcon(
                        LiaIconPaths.check,
                        size: 14,
                        color: c.paper,
                      ),
                    ),
                  ),
                  if (i < steps.length - 1)
                    Container(width: 2, height: 52, color: c.line2),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        steps[i].$1,
                        style: LiaText.body(
                          size: 16,
                          weight: 700,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        steps[i].$2,
                        style: LiaText.body(
                          size: 14,
                          height: 20 / 14,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        TipBox(text: l.trustTip, icon: LiaIconPaths.shield),
      ],
    );
  }
}
