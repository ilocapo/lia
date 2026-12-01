import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lia_core/lia_core.dart';

/// WCAG contrast ratio between two colours.
double contrast(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final l1 = lum(a), l2 = lum(b);
  final hi = math.max(l1, l2), lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

/// The pairs of the brand book ("Contrastes"): all above 4.5:1 (AA), which is
/// a rule for older readers, not an option.
void main() {
  const light = LiaColors.light;
  const dark = LiaColors.dark;
  const white = Color(0xFFFFFFFF);

  final pairs = <String, (Color, Color, double)>{
    'main button (night on mango)': (light.onSun, light.sun, 9.1),
    'body text (night on the white page)': (light.ink, light.paper, 15.9),
    'dark mode (cream on dark)': (dark.ink, dark.paper, 15.0),
    'confirmation (white on green)': (white, light.ok, 5.0),
    'warning (white on terracotta)': (white, light.err, 5.3),
    'secondary text (grey on the white page)': (light.muted, light.paper, 5.6),
    'link, active tab (ochre on the white page)': (
      light.link,
      light.paper,
      5.5,
    ),
    'logo in dark mode (mango on dark)': (dark.sun, dark.paper, 9.0),
  };

  for (final e in pairs.entries) {
    test('${e.key} stays readable', () {
      final (fg, bg, brandBook) = e.value;
      final ratio = contrast(fg, bg);
      expect(ratio, greaterThanOrEqualTo(4.5));
      // And not worse than what the brand book printed (rounded down).
      expect(ratio, greaterThanOrEqualTo(brandBook - 0.15));
    });
  }

  test('yellow is never used for text on the page', () {
    // The brand book forbids it: it is too pale. `link` (ochre) replaces it.
    expect(contrast(light.sun, light.paper), lessThan(3));
    expect(light.link, isNot(light.sun));
  });

  test('the logo colour follows the background', () {
    expect(light.logo, light.ink);
    expect(dark.logo, dark.sun);
  });
}
