import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';
import 'logo_with_thread.dart';

/// "Bienvenue" in five languages, slowly cross-faded, then the logo lands and
/// the thread ties itself. Only on the very first launch. Tap to skip.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// French, English, Fon, Yoruba, Ewe. Fon and Ewe spelling to be checked by speakers.
  static const hellos = [
    ('Bienvenue', 'français'),
    ('Welcome', 'english'),
    ('Kwabɔ', 'fɔngbè'),
    ('Ẹ káàbọ̀', 'yorùbá'),
    ('Woezɔ', 'éwé · mina'),
  ];

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Timings from the prototype (milliseconds).
  static const _step = 820.0;
  static const _stagger = _step * 0.82;
  static final _t0 = SplashScreen.hellos.length * _stagger;
  static final _total = _t0 + 1410;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _total.round()),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (LiaMotion.of(context).reduce) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Progress (0..1) of a segment starting at [start] ms for [length] ms.
  double _seg(double start, double length, [Curve curve = Curves.linear]) {
    final ms = _c.value * _total;
    return curve.transform(((ms - start) / length).clamp(0, 1).toDouble());
  }

  void _skip() {
    if (!_c.isCompleted) _c.value = 1;
  }

  Future<void> _start() async {
    await ref.read(appSettingsProvider.notifier).markSplashSeen();
    if (mounted) context.go(Routes.language);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final ink = c.onSun;
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: c.sun,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _skip,
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final done = _c.isCompleted;
              return Padding(
                padding: const EdgeInsets.fromLTRB(28, 60, 28, 40),
                child: Column(
                  children: [
                    const Spacer(),
                    SizedBox(
                      height: 170,
                      width: double.infinity,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (!done)
                            for (var i = 0; i < SplashScreen.hellos.length; i++)
                              _hello(i, ink, width),
                          Opacity(
                            opacity: _seg(_t0, 420, LiaCurves.out),
                            child: Transform.scale(
                              scale:
                                  0.96 + 0.04 * _seg(_t0, 420, LiaCurves.out),
                              child: LogoWithThread(
                                fontSize: 120,
                                color: ink,
                                threadProgress: _seg(
                                  _t0 + 200,
                                  700,
                                  LiaCurves.inOut,
                                ),
                                knotOpacity: _seg(_t0 + 850, 240),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    _rise(
                      _seg(_t0 + 950, 380, LiaCurves.out),
                      Text(
                        SplashScreen.hellos.map((h) => h.$1).join(' · '),
                        textAlign: TextAlign.center,
                        style: LiaText.body(size: 16, height: 1.5, color: ink),
                      ),
                    ),
                    const Spacer(),
                    _rise(
                      _seg(_t0 + 1030, 380, LiaCurves.out),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: ink,
                            foregroundColor: LiaColors.light.paper,
                          ),
                          onPressed: done ? _start : _skip,
                          child: Text(l10n.splashGetStarted),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _hello(int i, Color ink, double width) {
    final t = _seg(i * _stagger, _step);
    // keyframes: 0 → in (25 %) → hold → out (100 %)
    final double opacity;
    final double dy;
    if (t <= 0 || t >= 1) {
      opacity = 0;
      dy = t >= 1 ? -10 : 10;
    } else if (t < 0.25) {
      opacity = Curves.ease.transform(t / 0.25);
      dy = 10 * (1 - opacity);
    } else if (t <= 0.75) {
      opacity = 1;
      dy = 0;
    } else {
      final o = Curves.ease.transform((t - 0.75) / 0.25);
      opacity = 1 - o;
      dy = -10 * o;
    }
    final (word, language) = SplashScreen.hellos[i];
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              word,
              style: LiaText.logo((width * 0.15).clamp(46, 64))
                  .copyWith(color: ink, letterSpacing: -2),
            ),
            const SizedBox(height: 10),
            Text(
              language.toUpperCase(),
              style: LiaText.body(
                size: 13,
                weight: 600,
                color: ink.withValues(alpha: 0.7),
              ).copyWith(letterSpacing: 13 * 0.08),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rise(double t, Widget child) => Opacity(
    opacity: t,
    child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child),
  );
}
