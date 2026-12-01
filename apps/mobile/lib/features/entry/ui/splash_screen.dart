import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/routes.dart';

/// First launch only (brand book, "L'écran de bienvenue"): a thread unrolls
/// from left to right and draws the knot, then "Bienvenue / Welcome" appears.
/// Under two seconds; a tap skips. With "reduce motion", everything at once.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Timings from the brand book: the knot draws in 1.8 s after 0.2 s.
  static const _drawStart = 200.0;
  static const _drawLength = 1800.0;
  static const _total = _drawStart + _drawLength + 700;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2700),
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
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: LiaMotif(
        strength: MotifStrength.discret,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _skip,
          child: SafeArea(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final done = _c.isCompleted;
                // cubic-bezier(.4, 0, .2, 1), as in the brand kit's animation.
                final draw = _seg(
                  _drawStart,
                  _drawLength,
                  const Cubic(0.4, 0, 0.2, 1),
                );
                final words = _seg(
                  _drawStart + _drawLength - 300,
                  500,
                  LiaCurves.out,
                );
                return Padding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),
                      Semantics(
                        label: 'Lia',
                        header: true,
                        child: LiaLogo(
                          width: (width * 0.62).clamp(180, 280).toDouble(),
                          color: c.logo,
                          progress: draw,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Opacity(
                        opacity: words,
                        child: Column(
                          children: [
                            Text(
                              'Bienvenue',
                              textAlign: TextAlign.center,
                              style: LiaText.display(
                                size: 38,
                                letterSpacing: -0.5,
                              ).copyWith(color: c.ink),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Welcome',
                              textAlign: TextAlign.center,
                              style: LiaText.body(size: 16, color: c.muted),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 3),
                      Opacity(
                        opacity: words,
                        child: SizedBox(
                          width: double.infinity,
                          child: FilledButton(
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
      ),
    );
  }
}
