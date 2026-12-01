import 'package:flutter/material.dart';

import '../theme/lia_colors.dart';
import 'svg_path.dart';

/// A brand icon (see [LiaBrandIcons]): 2 px line on a 24 grid, round ends.
/// Takes its colour and size from the surrounding [IconTheme], like [Icon].
class LiaBrandIcon extends StatelessWidget {
  const LiaBrandIcon(this.pathData, {super.key, this.size, this.color});

  final String pathData;
  final double? size;
  final Color? color;

  static final Map<String, Path> _cache = {};

  static Path _path(String data) =>
      _cache.putIfAbsent(data, () => parseSvgPath(data));

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: s,
        child: CustomPaint(
          painter: _BrandIconPainter(
            _path(pathData),
            color ?? theme.color ?? const Color(0xFF1F1B16),
          ),
        ),
      ),
    );
  }
}

class _BrandIconPainter extends CustomPainter {
  _BrandIconPainter(this.path, this.color);

  final Path path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_BrandIconPainter old) =>
      old.path != path || old.color != color;
}

/// The icon on its mango square with soft corners (brand book, "Les icônes").
/// The tile is 96 units with 28 of radius and the icon at 56 % of its width.
class LiaIconTile extends StatelessWidget {
  const LiaIconTile(this.pathData, {super.key, this.size = 48});

  final String pathData;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.sun,
        borderRadius: BorderRadius.circular(size * 28 / 96),
      ),
      child: Center(
        child: LiaBrandIcon(pathData, size: size * 0.5625, color: c.onSun),
      ),
    );
  }
}
