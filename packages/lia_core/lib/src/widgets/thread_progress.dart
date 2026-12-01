import 'package:flutter/material.dart';

import '../theme/lia_colors.dart';

/// Progress of a need ("12 reçus sur 30 souhaités"): a rounded bar, mango on
/// sand (brand book, "Écrans clés"). Keeps its old name from the thread days.
class ThreadProgress extends StatelessWidget {
  const ThreadProgress({
    super.key,
    required this.have,
    required this.want,
    this.height = 10,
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
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              children: [
                ColoredBox(color: c.line, child: const SizedBox.expand()),
                FractionallySizedBox(
                  widthFactor: ratio,
                  child: ColoredBox(
                    color: c.sun,
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
