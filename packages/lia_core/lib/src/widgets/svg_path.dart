import 'package:flutter/painting.dart';
import 'package:path_parsing/path_parsing.dart';

/// Builds a [Path] from SVG path data (cached by the caller).
Path parseSvgPath(String data, {PathFillType fillType = PathFillType.nonZero}) {
  final proxy = _PathProxy();
  writeSvgPathDataToPath(data, proxy);
  return proxy.path..fillType = fillType;
}

class _PathProxy extends PathProxy {
  final Path path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}
