import 'package:flutter/material.dart';

/// "Vérifiée": a shield with a tick, in the brand's line style (2 px stroke on
/// a 24 grid, rounded ends). Drawn here because it is not in the Phosphor set.
class ShieldCheckIcon extends StatelessWidget {
  const ShieldCheckIcon({super.key, this.size = 18, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _ShieldPainter(
          color ?? IconTheme.of(context).color ?? Colors.black,
        ),
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  _ShieldPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final shield = Path()
      ..moveTo(12, 3)
      ..lineTo(19.5, 6)
      ..lineTo(19.5, 11.5)
      ..cubicTo(19.5, 16, 16.4, 19.6, 12, 21)
      ..cubicTo(7.6, 19.6, 4.5, 16, 4.5, 11.5)
      ..lineTo(4.5, 6)
      ..close();
    canvas.drawPath(shield, paint);
    canvas.drawPath(
      Path()
        ..moveTo(8.6, 12.2)
        ..lineTo(11, 14.6)
        ..lineTo(15.4, 10),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ShieldPainter old) => old.color != color;
}
