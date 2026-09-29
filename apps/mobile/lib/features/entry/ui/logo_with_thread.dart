import 'package:flutter/material.dart';
import 'package:lia_core/lia_core.dart';

/// The "lia" logotype with the thread drawn under it, ending in a knot.
/// Used by the splash and the welcome screen.
class LogoWithThread extends StatelessWidget {
  const LogoWithThread({
    super.key,
    required this.fontSize,
    this.threadProgress = 1,
    this.knotOpacity = 1,
    this.color = const Color(0xFF141816),
  });

  final double fontSize;

  /// 0 → thread hidden, 1 → fully drawn.
  final double threadProgress;
  final double knotOpacity;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final knotWidth = fontSize * 28 / 120;
    return Semantics(
      label: 'Lia',
      header: true,
      child: ExcludeSemantics(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Text('lia', style: LiaText.logo(fontSize).copyWith(color: color)),
            Positioned(
              left: -fontSize / 3,
              right: -fontSize / 3,
              bottom: -fontSize * 0.22,
              height: fontSize / 2,
              child: CustomPaint(
                painter: _ThreadPainter(progress: threadProgress, color: color),
                child: LayoutBuilder(
                  builder: (context, box) => Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        // knot at translate(230 14) in a 260×60 viewBox
                        left: box.maxWidth * 230 / 260 - knotWidth / 2,
                        top: box.maxHeight * 14 / 60 - knotWidth * 0.31,
                        child: Opacity(
                          opacity: knotOpacity,
                          child: Knot(width: knotWidth, color: color),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    // "M0 30 C50 20 90 44 130 30 S200 16 236 26" in a 260×60 viewBox.
    final sx = size.width / 260, sy = size.height / 60;
    final path = Path()
      ..moveTo(0, 30 * sy)
      ..cubicTo(50 * sx, 20 * sy, 90 * sx, 44 * sy, 130 * sx, 30 * sy)
      ..cubicTo(170 * sx, 16 * sy, 200 * sx, 16 * sy, 236 * sx, 26 * sy);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress.clamp(0, 1)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.progress != progress || old.color != color;
}
