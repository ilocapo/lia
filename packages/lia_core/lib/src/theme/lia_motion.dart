import 'package:flutter/widgets.dart';

/// Curves and durations from the prototype.
///
/// No animation on actions repeated a hundred times a day. When the system asks
/// to reduce motion, every duration becomes zero (see [LiaMotion.of]).
abstract final class LiaCurves {
  /// Exit / appearance: `cubic-bezier(.23,1,.32,1)`.
  static const out = Cubic(0.23, 1, 0.32, 1);

  /// Movement on screen: `cubic-bezier(.77,0,.175,1)`.
  static const inOut = Cubic(0.77, 0, 0.175, 1);

  /// Sheets and navigation: `cubic-bezier(.32,.72,0,1)`.
  static const drawer = Cubic(0.32, 0.72, 0, 1);

  /// Small spring used for knots popping in: `cubic-bezier(.34,1.45,.64,1)`.
  static const spring = Cubic(0.34, 1.45, 0.64, 1);
}

abstract final class LiaDurations {
  static const press = Duration(milliseconds: 160);
  static const pressFast = Duration(milliseconds: 100);
  static const sheet = Duration(milliseconds: 360);
  static const navigation = Duration(milliseconds: 400);
}

/// Motion settings resolved for the current context.
class LiaMotion {
  const LiaMotion({required this.reduce});

  final bool reduce;

  static LiaMotion of(BuildContext context) =>
      LiaMotion(reduce: MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  /// Returns [d], or zero when motion is reduced.
  Duration d(Duration d) => reduce ? Duration.zero : d;
}
