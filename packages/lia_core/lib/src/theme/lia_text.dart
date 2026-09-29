import 'package:flutter/material.dart';

/// Font families embedded in lia_core (Google Fonts, OFL licence).
abstract final class LiaFonts {
  static const package = 'lia_core';
  static const display = 'BricolageGrotesque';
  static const body = 'Geist';
  static const mono = 'GeistMono';
}

/// In-app text size, applied on top of the system text size.
/// Factors come from the prototype (`.t1` zoom 1.1, `.t2` zoom 1.22).
enum TextSizeLevel {
  normal(1),
  large(1.1),
  extraLarge(1.22);

  const TextSizeLevel(this.factor);
  final double factor;
}

/// Text styles from the prototype CSS (`.h1`, `.h2`, `.sub`, `.small`, `.mono`…).
abstract final class LiaText {
  static List<FontVariation> _weight(double w, {double? opsz}) => [
    FontVariation('wght', w),
    if (opsz != null) FontVariation('opsz', opsz),
  ];

  static TextStyle display({
    required double size,
    double weight = 800,
    double opsz = 96,
    double letterSpacing = -1,
    double height = 1.08,
  }) => TextStyle(
    fontFamily: LiaFonts.display,
    package: LiaFonts.package,
    fontSize: size,
    fontWeight: FontWeight.w800,
    fontVariations: _weight(weight, opsz: opsz),
    letterSpacing: letterSpacing,
    height: height,
  );

  /// The "lia" logotype.
  static TextStyle logo(double size) =>
      display(size: size, letterSpacing: -4 * size / 120, height: 0.9);

  static TextStyle body({
    double size = 15,
    double weight = 400,
    double? height,
    Color? color,
  }) => TextStyle(
    fontFamily: LiaFonts.body,
    package: LiaFonts.package,
    fontSize: size,
    fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
    fontVariations: _weight(weight),
    height: height,
    color: color,
  );

  /// Codes and amounts, with tabular figures.
  static TextStyle mono({double size = 15, double weight = 500}) => TextStyle(
    fontFamily: LiaFonts.mono,
    package: LiaFonts.package,
    fontSize: size,
    fontVariations: _weight(weight),
    letterSpacing: size * 0.02,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextTheme textTheme(Color ink, Color muted) => TextTheme(
    // .h1
    headlineLarge: display(size: 30).copyWith(color: ink),
    // .h2
    headlineMedium: display(
      size: 20,
      weight: 700,
      opsz: 48,
      letterSpacing: -0.4,
      height: 1.15,
    ).copyWith(color: ink),
    titleMedium: body(size: 16, weight: 600, color: ink),
    titleSmall: body(size: 15, weight: 600, color: ink),
    bodyLarge: body(size: 17, height: 25 / 17, color: ink),
    bodyMedium: body(size: 15, height: 1.4, color: ink),
    // .sub
    bodySmall: body(size: 14, height: 20 / 14, color: muted),
    labelLarge: body(size: 16, weight: 600, color: ink),
    labelMedium: body(size: 13, weight: 600, color: ink),
    // .small
    labelSmall: body(size: 12, height: 17 / 12, color: muted),
  );
}
