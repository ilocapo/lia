import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../../../app/routes.dart';

/// The value screen with four doors: create an account, sign in, look around
/// without an account (Apple 5.1.1), or the association space.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final entry = ref.read(entryStateProvider.notifier);
    final ink = c.onSun;
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    // Everything fits on one screen: the logo and the gaps follow the height.
    // Scrolling stays only as a last resort (extra large text, tiny phone).
    final compact = size.height < 760;
    // The logo follows the height so everything keeps fitting on one screen.
    final logo = (size.height * 0.22).clamp(110.0, 190.0);
    return Scaffold(
      backgroundColor: c.sun,
      body: LiaMotif(
        tone: MotifTone.jaune,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 4, 24, compact ? 12 : 24),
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
                      SizedBox(height: compact ? 8 : 28),
                      Semantics(
                        label: 'Lia',
                        header: true,
                        child: LiaLogo(width: logo * 1.3, color: ink),
                      ),
                      SizedBox(height: compact ? 4 : 12),
                      const Spacer(),
                      Text(
                        l10n.welcomeEyebrow,
                        style: LiaText.body(size: 15, weight: 600, color: ink),
                      ),
                      SizedBox(height: compact ? 8 : 14),
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.welcomeTitle,
                          style: LiaText.display(
                            size: (width * 0.1).clamp(28, compact ? 34 : 40),
                            letterSpacing: -1.6,
                            height: 1.02,
                          ).copyWith(color: ink),
                        ),
                      ),
                      SizedBox(height: compact ? 8 : 14),
                      Text(
                        l10n.welcomeBody,
                        style: LiaText.body(
                          size: compact ? 15 : 17,
                          height: compact ? 21 / 15 : 25 / 17,
                          color: ink,
                        ),
                      ),
                      SizedBox(height: compact ? 16 : 26),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: ink,
                            foregroundColor: LiaColors.light.paper,
                          ),
                          onPressed: () {
                            entry.startSignIn(SignInMode.signup);
                            context.push(Routes.guide);
                          },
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
                          onPressed: () {
                            entry.startSignIn(SignInMode.login);
                            context.push(Routes.signIn);
                          },
                          child: Text(l10n.welcomeHaveAccount),
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Both links on one line when they fit.
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 16,
                        children: [
                          _Link(l10n.welcomeGuest, () {
                            entry.browseAsGuest();
                            context.go(Routes.home);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.guestToast)),
                            );
                          }),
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
