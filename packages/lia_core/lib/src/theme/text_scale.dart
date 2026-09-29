import 'package:flutter/widgets.dart';

import 'lia_text.dart';

/// Applies the in-app text size on top of the system text size.
class LiaTextScale extends StatelessWidget {
  const LiaTextScale({super.key, required this.level, required this.child});

  final TextSizeLevel level;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final system = mq.textScaler;
    return MediaQuery(
      data: mq.copyWith(textScaler: _Combined(system, level.factor)),
      child: child,
    );
  }
}

class _Combined extends TextScaler {
  const _Combined(this.system, this.factor);

  final TextScaler system;
  final double factor;

  @override
  double scale(double fontSize) => system.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => system.scale(14) / 14 * factor;

  @override
  bool operator ==(Object other) =>
      other is _Combined && other.system == system && other.factor == factor;

  @override
  int get hashCode => Object.hash(system, factor);
}
