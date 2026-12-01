import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../data/auth_repository.dart';

/// Six large boxes; the cursor moves on by itself and the code can be pasted.
/// Once the code is right, the router takes the person to the next step.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({super.key});

  static const length = 6;
  static const resendDelay = Duration(seconds: 60);

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  late Duration _left = CodeScreen.resendDelay;
  String? _error;
  String? _info;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _left = CodeScreen.resendDelay;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left -= const Duration(seconds: 1));
      if (_left <= Duration.zero) t.cancel();
    });
  }

  Future<void> _verify(String code) async {
    final email = ref.read(entryStateProvider).email;
    if (email == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).verifyEmailCode(email, code);
      ref.read(entryStateProvider.notifier).signedIn();
      // The router moves on when the session and the profile arrive.
    } on SignInException catch (e) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      setState(() {
        _error = e.describe(switch (e.failure) {
          AuthFailure.invalidCode => l.codeWrong,
          AuthFailure.network => l.offlineMessage,
          AuthFailure.tooManyRequests => l.tooManyRequests,
          AuthFailure.unknown => l.genericError,
        });
        _controller.clear();
      });
      unawaited(HapticFeedback.mediumImpact());
      _focus.requestFocus();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    final email = ref.read(entryStateProvider).email;
    if (email == null) return;
    final l = AppLocalizations.of(context);
    try {
      await ref.read(authRepositoryProvider).sendEmailCode(email);
      setState(() {
        _info = l.codeResent;
        _error = null;
      });
      _startTimer();
    } on SignInException catch (e) {
      setState(
        () => _error = e.describe(
          e.failure == AuthFailure.tooManyRequests
              ? l.tooManyRequests
              : l.genericError,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final email = ref.watch(entryStateProvider).email ?? '';
    final seconds = _left.inSeconds.clamp(0, 999);
    final time =
        '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

    return LiaPage(
      title: l.codeTitle,
      subtitle: l.codeSubtitle(email),
      body: [
        _CodeBoxes(
          controller: _controller,
          focus: _focus,
          hasError: _error != null,
          busy: _busy,
          onCompleted: _verify,
        ),
        if (_error != null)
          Semantics(
            liveRegion: true,
            child: Text(_error!, style: LiaText.body(size: 13, color: c.err)),
          )
        else if (_info != null)
          Semantics(
            liveRegion: true,
            child: Text(_info!, style: LiaText.body(size: 13, color: c.ok)),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (seconds > 0)
              Text(
                l.codeResendIn(time),
                style: Theme.of(context).textTheme.labelSmall,
              )
            else
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: c.ink,
                  padding: EdgeInsets.zero,
                ),
                onPressed: _resend,
                child: Text(l.codeResend),
              ),
            const SizedBox(height: 4),
            Text(
              l.codeCheckSpam,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
        if (!LiaEnv.isProd) TipBox(text: l.codeLocalHint),
      ],
    );
  }
}

/// One hidden text field drawn as six boxes: typing, pasting and the
/// "code from e-mail" suggestion of the keyboard all work.
class _CodeBoxes extends StatelessWidget {
  const _CodeBoxes({
    required this.controller,
    required this.focus,
    required this.hasError,
    required this.busy,
    required this.onCompleted,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final bool hasError;
  final bool busy;
  final ValueChanged<String> onCompleted;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    return Stack(
      children: [
        // The real input, invisible but focusable and readable by screen readers.
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: controller,
              focusNode: focus,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(CodeScreen.length),
              ],
              enabled: !busy,
              showCursor: false,
              enableInteractiveSelection: true,
              decoration: InputDecoration(labelText: l.codeTitle),
              onChanged: (v) {
                if (v.length == CodeScreen.length) onCompleted(v);
              },
            ),
          ),
        ),
        GestureDetector(
          onTap: focus.requestFocus,
          child: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) {
              final text = value.text;
              return ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < CodeScreen.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: AnimatedContainer(
                          duration: LiaMotion.of(context)
                              .d(LiaDurations.pressFast),
                          height: 62,
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: hasError
                                  ? c.err
                                  : (i == text.length && focus.hasFocus) ||
                                        i < text.length
                                  ? c.ink
                                  : c.line,
                              width: i == text.length && focus.hasFocus ? 2 : 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            i < text.length ? text[i] : '',
                            style: LiaText.display(
                              size: 26,
                              letterSpacing: 0,
                              height: 1,
                            ).copyWith(color: c.ink),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
