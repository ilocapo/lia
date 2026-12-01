import 'package:flutter/material.dart';

import 'lia_brand_paths.dart';
import 'svg_path.dart';

/// The Lia logo (brand book, "Logos"): the knot, where the "l" and the "a" are
/// tied by one continuous stroke, or its thick signature for small sizes.
/// Drawn from the kit's path data, never distorted, tilted or shadowed.
class LiaLogo extends StatelessWidget {
  const LiaLogo({
    super.key,
    this.width = 120,
    this.color,
    this.thick = false,
    this.progress = 1,
  });

  final double width;
  final Color? color;

  /// The thick signature ("Lia" épais): small formats and warm moments.
  final bool thick;

  /// 0..1: the thread unrolls from left to right and draws the knot.
  final double progress;

  static final _knot = parseSvgPath(
    LiaBrandPaths.knot,
    fillType: PathFillType.evenOdd,
  );
  static final _thick = parseSvgPath(
    LiaBrandPaths.thick,
    fillType: PathFillType.evenOdd,
  );

  @override
  Widget build(BuildContext context) {
    final box = thick ? LiaBrandPaths.thickBox : LiaBrandPaths.knotBox;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, width * box.$4 / box.$3),
        painter: _LogoPainter(
          path: thick ? _thick : _knot,
          box: box,
          color:
              color ?? DefaultTextStyle.of(context).style.color ?? Colors.black,
          progress: progress,
        ),
      ),
    );
  }
}

/// Small knot ornament (bullets, empty pages): the thick signature when small.
class Knot extends StatelessWidget {
  const Knot({super.key, this.width = 26, this.color, this.progress = 1});

  final double width;
  final Color? color;
  final double progress;

  @override
  Widget build(BuildContext context) => LiaLogo(
    width: width,
    color: color,
    thick: width < 56,
    progress: progress,
  );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({
    required this.path,
    required this.box,
    required this.color,
    required this.progress,
  });

  final Path path;
  final (double, double, double, double) box;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    canvas.save();
    if (progress < 1) {
      canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    }
    canvas.scale(size.width / box.$3, size.height / box.$4);
    canvas.translate(-box.$1, -box.$2);
    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.color != color || old.progress != progress || old.path != path;
}
