import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';
import '../../../app/routes.dart';

/// Five steps before creating the account: understand first, sign up next.
/// Each step shows the real piece of interface it talks about. Large text,
/// "Étape 2 sur 5" spelled out, read aloud, swipe to move on.
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({super.key});

  static const steps = 5;

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
  final _pages = PageController();
  final _tts = FlutterTts();
  int _index = 0;
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
  }

  @override
  void dispose() {
    _silence();
    _pages.dispose();
    super.dispose();
  }

  /// Stops reading aloud; a phone without a voice must never break the guide.
  void _silence() => _tts.stop().then((_) {}, onError: (_) {});

  List<(String, String)> _texts(AppLocalizations l) => [
    (l.guide1Title, l.guide1Body),
    (l.guide2Title, l.guide2Body),
    (l.guide3Title, l.guide3Body),
    (l.guide4Title, l.guide4Body),
    (l.guide5Title, l.guide5Body),
  ];

  void _finish() {
    _silence();
    ref.read(entryStateProvider.notifier).startSignIn(SignInMode.signup);
    context.push('${Routes.signIn}?mode=signup');
  }

  void _go(int index) {
    _silence();
    setState(() => _speaking = false);
    final motion = LiaMotion.of(context);
    if (motion.reduce) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(
        index,
        duration: LiaDurations.navigation,
        curve: LiaCurves.drawer,
      );
    }
  }

  Future<void> _listen(String title, String body) async {
    if (_speaking) {
      _silence();
      setState(() => _speaking = false);
      return;
    }
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _speaking = true);
    try {
      await _tts.setLanguage(lang == 'en' ? 'en-GB' : 'fr-FR');
      await _tts.setSpeechRate(0.45);
      await _tts.speak('$title. $body');
    } catch (_) {
      if (mounted) setState(() => _speaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final texts = _texts(l);
    final last = _index == GuideScreen.steps - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
              child: Row(
                children: [
                  LiaIconButton(
                    icon: LiaIconPaths.back,
                    tooltip: l.back,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l.guideStep(_index + 1, GuideScreen.steps),
                      style: LiaText.body(size: 14, weight: 600, color: c.ink),
                    ),
                  ),
                  TextButton(onPressed: _finish, child: Text(l.guideSkip)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: _StepThread(index: _index, count: GuideScreen.steps),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: GuideScreen.steps,
                onPageChanged: (i) {
                  _silence();
                  setState(() {
                    _index = i;
                    _speaking = false;
                  });
                },
                itemBuilder: (context, i) => ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    _Stage(step: i),
                    const SizedBox(height: 20),
                    Semantics(
                      header: true,
                      child: Text(
                        texts[i].$1,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      texts[i].$2,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _ListenButton(
                        speaking: _speaking && i == _index,
                        label: _speaking && i == _index
                            ? l.guideStopListening
                            : l.guideListen,
                        onTap: () => _listen(texts[i].$1, texts[i].$2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: LiaBottomBar(
        child: Row(
          children: [
            if (_index > 0) ...[
              SizedBox(
                width: 64,
                child: Tooltip(
                  message: l.guidePrevious,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () => _go(_index - 1),
                    child: LiaIcon(
                      LiaIconPaths.back,
                      size: 20,
                      color: c.ink,
                      semanticLabel: l.guidePrevious,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: FilledButton(
                onPressed: last ? _finish : () => _go(_index + 1),
                child: Text(last ? l.welcomeCreateAccount : l.guideNext),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Five short segments; the ones reached are drawn in ink.
class _StepThread extends StatelessWidget {
  const _StepThread({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var j = 0; j < count; j++) ...[
            if (j > 0) const SizedBox(width: 6),
            Expanded(
              child: AnimatedContainer(
                duration: LiaMotion.of(context)
                    .d(const Duration(milliseconds: 280)),
                curve: LiaCurves.out,
                height: j <= index ? 3 : 1.5,
                decoration: BoxDecoration(
                  color: j <= index ? c.ink : c.ink.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ListenButton extends StatelessWidget {
  const _ListenButton({
    required this.speaking,
    required this.label,
    required this.onTap,
  });

  final bool speaking;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      shape: StadiumBorder(side: BorderSide(color: c.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: speaking ? c.sun : c.soft,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: LiaIcon(
                    LiaIconPaths.speaker,
                    size: 18,
                    color: speaking ? c.onSun : c.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  label,
                  style: LiaText.body(size: 15, weight: 600, color: c.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The picture of each step: a real piece of the interface (prototype `gvis`).
class _Stage extends ConsumerWidget {
  const _Stage({required this.step});

  final int step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l = AppLocalizations.of(context);
    final country = ref.watch(appSettingsProvider).context;
    final background = step.isOdd ? c.sun : c.plate;
    // Pieces drawn on the stage keep light colours (the stage stays light).
    const ink = Color(0xFF141816);
    final card = LiaColors.light.card;
    final muted = LiaColors.light.muted;

    Widget body;
    switch (step) {
      case 0:
        body = Image.asset(
          LiaIllustration.mains.asset,
          package: 'lia_core',
          height: 200,
        );
      case 1:
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  const IllustrationPlate(
                    LiaIllustration.cahier,
                    size: 52,
                    radius: 16,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.guideNeedExample,
                                style: LiaText.body(
                                  size: 16,
                                  weight: 600,
                                  color: ink,
                                ),
                              ),
                            ),
                            Text(
                              '26 / 40',
                              style: LiaText.mono(
                                size: 14,
                                weight: 600,
                              ).copyWith(color: ink),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Theme(
                          data: LiaTheme.light(),
                          child: const ThreadProgress(have: 26, want: 40),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.guideOrgExample,
                    style: LiaText.body(size: 14, color: ink),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: const ShapeDecoration(
                    color: ink,
                    shape: StadiumBorder(),
                  ),
                  child: Text(
                    l.helpButton,
                    style: LiaText.body(
                      size: 14,
                      weight: 600,
                      color: LiaColors.light.paper,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      case 2:
        final item = country.isLocal
            ? l.guideItemBenin
            : country.country.code == 'TG'
            ? l.guideItemTogo
            : l.guideItemAbroad;
        final money = country.isLocal
            ? 'MTN MoMo, Moov Money, Celtiis'
            : country.country.code == 'TG'
            ? 'Flooz, T-Money'
            : l.guideMoneyAbroad;
        body = Column(
          children: [
            _StageRow(
              leading: const IllustrationPlate(
                LiaIllustration.cartable,
                size: 44,
                radius: 14,
              ),
              title: l.guideAnItem,
              subtitle: item,
              background: card,
              foreground: ink,
              muted: muted,
            ),
            const SizedBox(height: 10),
            _StageRow(
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: c.sun,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(
                  LiaIllustration.mains.asset,
                  package: 'lia_core',
                ),
              ),
              title: l.guideMoney,
              subtitle: money,
              background: ink,
              foreground: LiaColors.light.paper,
              muted: LiaColors.light.paper.withValues(alpha: 0.75),
            ),
          ],
        );
      case 3:
        body = _MiniTimeline(
          steps: [
            (l.trackOffered, _Dot.done),
            (l.trackAccepted, _Dot.done),
            (l.trackDroppedOff, _Dot.current),
            (l.trackPhoto, _Dot.todo),
          ],
        );
      default:
        body = Column(
          children: [
            _StageRow(
              leading: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: ink,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: LiaIcon(
                    LiaIconPaths.check,
                    size: 14,
                    color: LiaColors.light.paper,
                  ),
                ),
              ),
              title: l.guideVerified,
              subtitle: l.guideVerifiedSub,
              background: card,
              foreground: ink,
              muted: muted,
              border: ink,
            ),
            const SizedBox(height: 12),
            _StageRow(
              leading: const LiaIcon(
                LiaIconPaths.receipt,
                size: 24,
                color: ink,
              ),
              title: l.guideReceipt,
              subtitle: l.guideReceiptSub,
              background: card,
              foreground: ink,
              muted: muted,
            ),
            const SizedBox(height: 12),
            _StageRow(
              leading: const LiaIcon(
                LiaIconPaths.chat,
                size: 22,
                color: Color(0xFF0B3D1E),
              ),
              title: l.guideAdvisor,
              background: const Color(0xFF25D366),
              foreground: const Color(0xFF0B3D1E),
              muted: const Color(0xFF0B3D1E),
            ),
          ],
        );
    }

    return Container(
      constraints: const BoxConstraints(minHeight: 230),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(32),
      ),
      alignment: Alignment.center,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 330),
          child: body,
        ),
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.leading,
    required this.title,
    this.subtitle,
    required this.background,
    required this.foreground,
    required this.muted,
    this.border,
  });

  final Widget leading;
  final String title;
  final String? subtitle;
  final Color background;
  final Color foreground;
  final Color muted;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22),
        border: border == null ? null : Border.all(color: border!, width: 1.5),
      ),
      child: Row(
        children: [
          leading,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: LiaText.body(size: 15, weight: 600, color: foreground),
                ),
                if (subtitle != null)
                  Text(subtitle!, style: LiaText.body(size: 12, color: muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _Dot { done, current, todo }

/// Vertical tracking thread (prototype `.tl`).
class _MiniTimeline extends StatelessWidget {
  const _MiniTimeline({required this.steps});

  final List<(String, _Dot)> steps;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF141816);
    final line2 = LiaColors.light.line2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 22,
                  child: Column(
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        margin: const EdgeInsets.only(top: 1),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: switch (steps[i].$2) {
                            _Dot.done => ink,
                            _Dot.current => context.colors.sun,
                            _Dot.todo => LiaColors.light.card,
                          },
                          border: Border.all(
                            color: steps[i].$2 == _Dot.todo ? line2 : ink,
                            width: 2,
                          ),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: steps[i].$2 == _Dot.done ? ink : line2,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Text(
                    steps[i].$1,
                    style: LiaText.body(
                      size: 14,
                      weight: steps[i].$2 == _Dot.todo ? 500 : 600,
                      color: steps[i].$2 == _Dot.todo
                          ? LiaColors.light.muted
                          : ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
