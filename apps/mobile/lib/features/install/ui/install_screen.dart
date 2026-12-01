import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../../../app/routes.dart';
import '../data/install_environment.dart';

/// "Gardez Lia sur votre téléphone": how to add the web app to the home screen.
/// iPhone/Safari: the steps. Android/Chrome: the browser's own install button.
/// One screen, no scrolling on a small phone, always a "Plus tard" that does
/// not make anyone feel they did something wrong.
class InstallScreen extends ConsumerStatefulWidget {
  const InstallScreen({super.key});

  @override
  ConsumerState<InstallScreen> createState() => _InstallScreenState();
}

class _InstallScreenState extends ConsumerState<InstallScreen> {
  StreamSubscription<void>? _changes;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    // Chrome announces that it can install the app a moment after the page opens.
    _changes = ref
        .read(installEnvironmentProvider)
        .changes
        .listen((_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  void _continue() {
    ref.read(entryStateProvider.notifier).installDone();
    context.go(Routes.welcome);
  }

  Future<void> _install() async {
    final accepted = await ref.read(installEnvironmentProvider).prompt();
    if (!mounted) return;
    if (accepted) {
      ref.read(entryStateProvider.notifier).installDone();
      setState(() => _done = true);
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(installEnvironmentProvider);
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 760;
    // Very small screens (iPhone SE): the logo goes, the steps stay.
    final tiny = size.height < 700;

    final steps = <_Step>[];
    Widget? note;
    var button = false;
    if (!_done) {
      switch (env.platform) {
        case InstallPlatform.ios:
          if (env.isIosSafari) {
            steps.addAll([
              _Step(const LiaIcon(LiaIconPaths.upload), l10n.installIosStep1),
              _Step(const LiaIcon(LiaIconPaths.plus), l10n.installIosStep2),
              _Step(const LiaIcon(LiaIconPaths.check), l10n.installIosStep3),
            ]);
          } else {
            note = Text(
              l10n.installIosSafari,
              style: LiaText.body(size: 17, height: 25 / 17, color: c.ink),
            );
          }
        case InstallPlatform.android:
        case InstallPlatform.other:
          if (env.canPrompt) {
            button = true;
          } else if (env.platform == InstallPlatform.android) {
            steps.addAll([
              _Step(const _DotsIcon(), l10n.installAndroidStep1),
              _Step(
                const LiaIcon(LiaIconPaths.download),
                l10n.installAndroidStep2,
              ),
            ]);
          } else {
            note = Text(
              l10n.installOtherBody,
              style: LiaText.body(size: 17, height: 25 / 17, color: c.ink),
            );
          }
      }
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, compact ? 16 : 32, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!tiny) ...[
                      LiaLogo(width: compact ? 72 : 92, color: c.logo),
                      SizedBox(height: compact ? 14 : 24),
                    ],
                    Semantics(
                      header: true,
                      child: Text(
                        _done ? l10n.installDoneTitle : l10n.installTitle,
                        style: LiaText.display(
                          size: compact ? 28 : 34,
                          letterSpacing: -1.4,
                          height: 1.05,
                        ).copyWith(color: c.ink),
                      ),
                    ),
                    SizedBox(height: compact ? 8 : 12),
                    Text(
                      _done ? l10n.installDoneBody : l10n.installBody,
                      style: LiaText.body(
                        size: compact ? 15 : 17,
                        height: compact ? 21 / 15 : 25 / 17,
                        color: c.muted,
                      ),
                    ),
                    SizedBox(height: compact ? 14 : 22),
                    ?note,
                    for (var i = 0; i < steps.length; i++)
                      Padding(
                        padding: EdgeInsets.only(bottom: tiny ? 8 : 10),
                        child: _StepCard(
                          number: i + 1,
                          step: steps[i],
                          dense: tiny,
                        ),
                      ),
                    const Spacer(),
                    if (button && !_done)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _install,
                          child: Text(l10n.installButton),
                        ),
                      ),
                    if (button && !_done) const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: _done
                          ? FilledButton(
                              onPressed: _continue,
                              child: Text(l10n.continueLabel),
                            )
                          : OutlinedButton(
                              onPressed: _continue,
                              child: Text(l10n.installLater),
                            ),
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

class _Step {
  const _Step(this.icon, this.text);

  final Widget icon;
  final String text;
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.step,
    this.dense = false,
  });

  final int number;
  final _Step step;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.all(dense ? 8 : 12),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          Semantics(
            label: l10n.installStepNumber(number),
            excludeSemantics: true,
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.sun, shape: BoxShape.circle),
              child: Text(
                '$number',
                style: LiaText.body(size: 16, weight: 700, color: c.onSun),
              ),
            ),
          ),
          const SizedBox(width: 12),
          IconTheme(
            data: IconThemeData(color: c.ink, size: 28),
            child: ExcludeSemantics(child: step.icon),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              step.text,
              style: LiaText.body(
                size: dense ? 15 : 16,
                height: 21 / 16,
                color: c.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The browser menu button (three dots), as Chrome draws it.
class _DotsIcon extends StatelessWidget {
  const _DotsIcon();

  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color;
    return SizedBox.square(
      dimension: 28,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: 5),
              ),
            ),
        ],
      ),
    );
  }
}
