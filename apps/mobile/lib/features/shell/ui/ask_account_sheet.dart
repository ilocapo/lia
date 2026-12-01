import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../../../app/routes.dart';

/// Guest mode: the account is asked only when the person wants to help.
/// After signing in, they come back exactly to [route].
Future<void> showAskAccountSheet(
  BuildContext context,
  WidgetRef ref, {
  required String route,
  bool forMySpace = false,
}) {
  final l = AppLocalizations.of(context);
  final c = context.colors;
  final entry = ref.read(entryStateProvider.notifier);
  void go(SignInMode mode) {
    entry.askAccountFor(route);
    entry.startSignIn(mode, fromGuest: true);
    Navigator.of(context).pop();
    context.push('${Routes.signIn}?mode=${mode.name}');
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: c.sun,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: ExcludeSemantics(
                  child: Image.asset(
                    LiaIllustration.lienColis.asset,
                    package: 'lia_core',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              forMySpace ? l.askAccountMeTitle : l.askAccountTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l.askAccountBody,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => go(SignInMode.signup),
              child: Text(l.welcomeCreateAccount),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.transparent,
              ),
              onPressed: () => go(SignInMode.login),
              child: Text(l.welcomeHaveAccount),
            ),
          ],
        ),
      ),
    ),
  );
}
