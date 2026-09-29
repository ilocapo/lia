import 'package:flutter/material.dart';

import '../theme/lia_colors.dart';

/// Progress of a need as a thread (prototype `progThread`): a solid ink line
/// for what was received, a dotted line for what is still missing.
class ThreadProgress extends StatelessWidget {
  const ThreadProgress({
    super.key,
    required this.have,
    required this.want,
    this.height = 12,
    this.semanticsLabel,
  });

  final num have;
  final num want;
  final double height;

  /// e.g. "12 sur 30 reçus". Read by screen readers.
  final String? semanticsLabel;

  double get ratio => want <= 0 ? 0 : (have / want).clamp(0, 1).toDouble();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticsLabel,
      value: '${(ratio * 100).round()} %',
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _ThreadPainter(ratio: ratio, done: c.ink, rest: c.line2),
        ),
      ),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter({required this.ratio, required this.done, required this.rest});

  final double ratio;
  final Color done;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final x = size.width * (ratio < 0.02 ? 0.02 : ratio);
    final dotted = Paint()
      ..color = rest
      ..strokeWidth = 1.5;
    // dash 3, gap 4
    for (var s = x; s < size.width; s += 7) {
      canvas.drawLine(
        Offset(s, y),
        Offset((s + 3).clamp(0, size.width), y),
        dotted,
      );
    }
    canvas.drawLine(
      Offset(0, y),
      Offset(x, y),
      Paint()
        ..color = done
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ThreadPainter old) =>
      old.ratio != ratio || old.done != done || old.rest != rest;
}
