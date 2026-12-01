import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lia_core/lia_core.dart';

import '../../../app/entry_state.dart';

/// Anchors of the first-use tour: the real elements of the home screen.
class TourKeys {
  final hero = GlobalKey(debugLabel: 'tour.hero');
  final categories = GlobalKey(debugLabel: 'tour.categories');
  final fab = GlobalKey(debugLabel: 'tour.fab');
  final meTab = GlobalKey(debugLabel: 'tour.me');

  List<GlobalKey> get all => [hero, categories, fab, meTab];
}

final tourKeysProvider = Provider<TourKeys>((ref) => TourKeys());

/// Dims the screen around one element at a time, with a short explanation.
class TourOverlay extends ConsumerStatefulWidget {
  const TourOverlay({super.key});

  @override
  ConsumerState<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends ConsumerState<TourOverlay> {
  int _step = 0;
  Rect? _target;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final key = ref.read(tourKeysProvider).all[_step];
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    final overlay = context.findRenderObject() as RenderBox?;
    if (box == null || overlay == null || !box.hasSize) {
      // Content not there yet (still loading): try again shortly.
      Future.delayed(const Duration(milliseconds: 200), _measure);
      return;
    }
    final topLeft = box.localToGlobal(Offset.zero, ancestor: overlay);
    setState(() => _target = topLeft & box.size);
  }

  void _next() {
    if (_step == 3) return _end();
    setState(() {
      _step++;
      _target = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _end() {
    ref.read(entryStateProvider.notifier).tourDone();
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(l.tourEndToast)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.colors;
    final texts = [l.tour1, l.tour2, l.tour3, l.tour4];
    final motion = LiaMotion.of(context);
    final size = MediaQuery.sizeOf(context);
    final target = _target;
    const pad = 8.0;
    final spot = target?.inflate(pad);
    final below = spot == null || spot.bottom + 200 < size.height;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: AnimatedOpacity(
              opacity: spot == null ? 0 : 1,
              duration: motion.d(const Duration(milliseconds: 260)),
              child: CustomPaint(
                painter: _SpotlightPainter(
                  spot: spot,
                  round: _step == 2,
                  dim: const Color(0x9E0A0C0B),
                ),
              ),
            ),
          ),
        ),
        if (spot != null)
          Positioned(
            left: 16,
            right: 16,
            top: below ? spot.bottom + 14 : null,
            bottom: below ? null : size.height - spot.top + 14,
            child: Material(
              color: c.paper,
              elevation: 12,
              shadowColor: Colors.black54,
              borderRadius: BorderRadius.circular(22),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.tourCounter(_step + 1, 4),
                        style: LiaText.body(
                          size: 12,
                          weight: 600,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        texts[_step],
                        style: LiaText.body(
                          size: 15,
                          height: 1.4,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Stacks the buttons when a large text size leaves no room.
                      OverflowBar(
                        alignment: MainAxisAlignment.spaceBetween,
                        overflowAlignment: OverflowBarAlignment.end,
                        spacing: 8,
                        overflowSpacing: 4,
                        children: [
                          TextButton(onPressed: _end, child: Text(l.guideSkip)),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              textStyle: LiaText.display(
                                size: 16,
                                weight: 700,
                                letterSpacing: 0,
                              ),
                            ),
                            onPressed: _next,
                            child: Text(_step == 3 ? l.tourDone : l.guideNext),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({
    required this.spot,
    required this.round,
    required this.dim,
  });

  final Rect? spot;
  final bool round;
  final Color dim;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    if (spot != null) {
      path.addRRect(
        round
            ? RRect.fromRectAndRadius(spot!, Radius.circular(spot!.width / 2))
            : RRect.fromRectAndRadius(spot!, const Radius.circular(26)),
      );
      path.fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = dim);
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.spot != spot || old.round != round;
}
