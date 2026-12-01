import 'package:flutter/widgets.dart';

import 'svg_path.dart';

export 'lia_icon_paths.dart';

/// An icon drawn from Phosphor path data (see [LiaIconPaths]).
/// Takes its colour and size from the surrounding [IconTheme], like [Icon].
class LiaIcon extends StatelessWidget {
  const LiaIcon(
    this.pathData, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final String pathData;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  static final Map<String, Path> _cache = {};

  static Path _path(String data) =>
      _cache.putIfAbsent(data, () => parseSvgPath(data));

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final icon = SizedBox.square(
      dimension: s,
      child: CustomPaint(
        painter: _IconPainter(
          _path(pathData),
          color ?? theme.color ?? const Color(0xFF1F1B16),
        ),
      ),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: icon)
        : Semantics(
            label: semanticLabel,
            child: ExcludeSemantics(child: icon),
          );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.path, this.color);

  final Path path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 256, size.height / 256);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.path != path || old.color != color;
}
