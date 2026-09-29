import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import 'logo_with_thread.dart';

/// The value screen with four doors: create an account, sign in, look around
/// without an account (Apple 5.1.1), or the association space.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final ink = c.onSun;
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: c.sun,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      tooltip: l10n.back,
                      style: IconButton.styleFrom(
                        foregroundColor: ink,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => context.go(Routes.language),
                      icon: const LiaIcon(LiaIconPaths.back),
                    ),
                    const SizedBox(height: 40),
                    LogoWithThread(fontSize: 150, color: ink),
                    const SizedBox(height: 60),
                    const Spacer(),
                    Text(
                      l10n.welcomeEyebrow,
                      style: LiaText.body(size: 15, weight: 600, color: ink),
                    ),
                    const SizedBox(height: 14),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.welcomeTitle,
                        style: LiaText.display(
                          size: (width * 0.1).clamp(32, 40),
                          letterSpacing: -1.6,
                          height: 1.02,
                        ).copyWith(color: ink),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      l10n.welcomeBody,
                      style: LiaText.body(
                        size: 17,
                        height: 25 / 17,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: ink,
                          foregroundColor: LiaColors.light.paper,
                        ),
                        onPressed: () => context.push(Routes.guide),
                        child: Text(l10n.welcomeCreateAccount),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: ink,
                          side: BorderSide(color: ink, width: 1.5),
                        ),
                        onPressed: () => context.push(Routes.signIn),
                        child: Text(l10n.welcomeHaveAccount),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      children: [
                        _Link(l10n.welcomeGuest, () => context.go(Routes.home)),
                        _Link(
                          l10n.welcomeAssociation,
                          () => context.push(Routes.associationEntry),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(
      foregroundColor: context.colors.onSun,
      padding: EdgeInsets.zero,
      textStyle: LiaText.body(size: 15, weight: 600),
    ),
    onPressed: onTap,
    child: Text(label),
  );
}
