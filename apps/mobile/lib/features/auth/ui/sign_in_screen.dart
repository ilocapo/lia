import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../../../app/routes.dart';
import '../data/auth_repository.dart';

/// Sign in or create an account: the same screen, the title changes.
/// Social providers appear once configured; the e-mail code always works.
/// The button is never greyed out: if something is missing, a message says what.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _email.text = ref.read(entryStateProvider).email ?? '';
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final l = AppLocalizations.of(context);
    final email = _email.text.trim();
    if (email.isEmpty) return setState(() => _error = l.emailMissing);
    if (!looksLikeEmail(email)) return setState(() => _error = l.emailInvalid);
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await ref.read(authRepositoryProvider).sendEmailCode(email);
      ref.read(entryStateProvider.notifier).codeSentTo(email);
      if (mounted) unawaited(context.push(Routes.signInCode));
    } on SignInException catch (e) {
      setState(() => _error = e.describe(_message(l, e.failure)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _social(SocialProvider provider) async {
    try {
      await ref.read(authRepositoryProvider).signInWith(provider);
    } on SignInException catch (e) {
      if (mounted) {
        setState(
          () => _error = e.describe(
            _message(AppLocalizations.of(context), e.failure),
          ),
        );
      }
    }
  }

  static String _message(AppLocalizations l, AuthFailure f) => switch (f) {
    AuthFailure.tooManyRequests => l.tooManyRequests,
    AuthFailure.network => l.offlineMessage,
    _ => l.genericError,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final entry = ref.watch(entryStateProvider);
    final mode = entry.mode;
    final providers = mode == SignInMode.association
        ? const <SocialProvider>[]
        : enabledSocialProviders;

    final (title, subtitle) = switch (mode) {
      SignInMode.signup => (l.signInTitleSignup, l.signInSubSignup),
      SignInMode.login => (l.signInTitleLogin, l.signInSubLogin),
      SignInMode.association => (l.signInTitleAsso, l.signInSubAsso),
    };

    return LiaPage(
      title: title,
      subtitle: subtitle,
      body: [
        if (providers.isNotEmpty) ...[
          Column(
            children: [
              for (final p in providers) ...[
                _SocialButton(provider: p, onTap: () => _social(p)),
                const SizedBox(height: 10),
              ],
            ],
          ),
          Row(
            children: [
              Expanded(child: Divider(color: c.line)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  l.signInOrEmail,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              Expanded(child: Divider(color: c.line)),
            ],
          ),
        ],
        _Field(
          label: l.emailLabel,
          help: l.emailHelp,
          error: _error,
          child: TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _sendCode(),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            style: LiaText.body(size: 17, color: c.ink),
            decoration: InputDecoration(hintText: l.emailPlaceholder),
          ),
        ),
        _LegalLine(),
        if (mode != SignInMode.association)
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  mode == SignInMode.signup ? l.alreadyAccount : l.noAccountYet,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: c.ink),
                  onPressed: () {
                    final notifier = ref.read(entryStateProvider.notifier);
                    if (mode == SignInMode.signup) {
                      notifier.startSignIn(
                        SignInMode.login,
                        fromGuest: entry.fromGuest,
                      );
                    } else {
                      notifier.startSignIn(
                        SignInMode.signup,
                        fromGuest: entry.fromGuest,
                      );
                    }
                  },
                  child: Text(
                    mode == SignInMode.signup
                        ? l.signInLink
                        : l.createAccountLink,
                  ),
                ),
              ],
            ),
          ),
      ],
      bottomBar: LiaBottomBar(
        child: LiaButton(label: l.sendCode, busy: _busy, onPressed: _sendCode),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.provider, required this.onTap});

  final SocialProvider provider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final (label, bg, fg, border) = switch (provider) {
      SocialProvider.apple => (l.continueWithApple, c.ink, c.paper, c.ink),
      SocialProvider.google => (l.continueWithGoogle, c.card, c.ink, c.line),
      SocialProvider.facebook => (
        l.continueWithFacebook,
        const Color(0xFF0866FF),
        Colors.white,
        const Color(0xFF0866FF),
      ),
    };
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          side: BorderSide(color: border),
          minimumSize: const Size.fromHeight(52),
          textStyle: LiaText.body(size: 15, weight: 600),
        ),
        onPressed: onTap,
        child: Text(label),
      ),
    );
  }
}

/// Label, input, help text or error message (prototype `field()`).
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    this.help,
    this.error,
    required this.child,
  });

  final String label;
  final String? help;
  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        child,
        const SizedBox(height: 6),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(error!, style: LiaText.body(size: 13, color: c.err)),
          )
        else if (help != null)
          Text(help!, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

/// "By continuing, you accept our Terms and our Privacy policy. 18+."
class _LegalLine extends StatefulWidget {
  @override
  State<_LegalLine> createState() => _LegalLineState();
}

class _LegalLineState extends State<_LegalLine> {
  late final _terms = TapGestureRecognizer()
    ..onTap = () => context.push(Routes.legalTerms);
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => context.push(Routes.legalPrivacy);

  @override
  void dispose() {
    _terms.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final base = LiaText.body(size: 12, height: 18 / 12, color: c.muted);
    final link = base.copyWith(
      color: c.ink,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: l.legalPrefix),
          TextSpan(text: l.legalTerms, style: link, recognizer: _terms),
          TextSpan(text: l.legalAnd),
          TextSpan(text: l.legalPrivacy, style: link, recognizer: _privacy),
          TextSpan(text: l.legalSuffix),
        ],
      ),
    );
  }
}
