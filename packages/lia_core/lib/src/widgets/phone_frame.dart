import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/lia_colors.dart';

/// On a wide screen (a computer, a tablet), shows the app in a centred column
/// the width of a phone. On a phone it changes nothing.
///
/// The children see the column's size, not the window's, so layouts that
/// depend on the width behave exactly as on a phone.
class LiaPhoneFrame extends StatelessWidget {
  const LiaPhoneFrame({super.key, required this.child, this.maxWidth = 480});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= maxWidth) return child;
    final colors = Theme.of(context).extension<LiaColors>() ?? LiaColors.light;
    final width = math.min(media.size.width, maxWidth);
    return ColoredBox(
      color: colors.soft,
      child: Center(
        child: SizedBox(
          width: width,
          child: MediaQuery(
            data: media.copyWith(size: Size(width, media.size.height)),
            // The page draws its own background: keep it inside the column.
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}
