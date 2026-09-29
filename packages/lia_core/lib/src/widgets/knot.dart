import 'package:flutter/material.dart';

/// The Lia knot (prototype `KNOT()`): two loops and two loose ends.
/// Drawn from the 26×16 SVG path of the prototype.
class Knot extends StatelessWidget {
  const Knot({super.key, this.width = 26, this.color, this.progress = 1});

  final double width;
  final Color? color;

  /// 0 → nothing drawn, 1 → full knot. Lets the knot "tie" itself.
  final double progress;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, width * 0.62),
        painter: KnotPainter(
          color:
              color ?? DefaultTextStyle.of(context).style.color ?? Colors.black,
          progress: progress,
        ),
      ),
    );
  }
}

class KnotPainter extends CustomPainter {
  KnotPainter({required this.color, this.progress = 1});

  final Color color;
  final double progress;

  static Path get _loops => Path()
    ..moveTo(13, 7.5)
    ..cubicTo(10, 2.5, 3, 1, 3, 5.2)
    ..cubicTo(3, 9, 9.5, 8.6, 13, 7.5)
    ..close()
    ..moveTo(13, 7.5)
    ..cubicTo(16, 2.5, 23, 1, 23, 5.2)
    ..cubicTo(23, 9, 16.5, 8.6, 13, 7.5)
    ..close();

  static Path get _ends => Path()
    ..moveTo(13, 7.5)
    ..lineTo(9.5, 14)
    ..moveTo(13, 7.5)
    ..lineTo(16.6, 14);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    canvas.save();
    // viewBox 0 0 26 16, preserveAspectRatio "xMidYMid meet"
    final scale = (size.width / 26).clamp(0, size.height / 16).toDouble();
    canvas.translate(
      (size.width - 26 * scale) / 2,
      (size.height - 16 * scale) / 2,
    );
    canvas.scale(scale);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_partial(_loops, progress), paint);
    canvas.drawPath(_partial(_ends, progress), paint);
    canvas.restore();
  }

  static Path _partial(Path path, double t) {
    if (t >= 1) return path;
    final out = Path();
    for (final m in path.computeMetrics()) {
      out.addPath(m.extractPath(0, m.length * t), Offset.zero);
    }
    return out;
  }

  @override
  bool shouldRepaint(KnotPainter old) =>
      old.color != color || old.progress != progress;
}
