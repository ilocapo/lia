import 'package:flutter/material.dart';

/// Font families embedded in lia_core (Google Fonts, OFL licence): Baloo 2 for
/// titles and buttons, DM Sans for everything else (brand book, "Typographie").
abstract final class LiaFonts {
  static const package = 'lia_core';
  static const display = 'Baloo2';
  static const body = 'DMSans';
}

/// In-app text size, applied on top of the system text size. The brand book
/// sets body text at 17 px (normal), 20 px (large) and 26 px (extra large):
/// relative to 17 px that is x1, x1.18 and x1.53.
enum TextSizeLevel {
  normal(1),
  large(20 / 17),
  extraLarge(26 / 17);

  const TextSizeLevel(this.factor);
  final double factor;
}

/// Text styles of the brand book: Baloo 2 (titles, buttons), DM Sans (text).
abstract final class LiaText {
  /// Sizes below were drawn for 15 px body text. The brand book asks for 17 px
  /// as the normal size (older readers), so every text size is scaled once here.
  static const bodyScale = 17 / 15;

  static TextStyle display({
    required double size,
    double weight = 800,
    double letterSpacing = -0.5,
    double height = 1.1,
  }) => TextStyle(
    fontFamily: LiaFonts.display,
    package: LiaFonts.package,
    fontSize: size,
    // Baloo 2 is embedded in two static weights: 700 and 800.
    fontWeight: weight >= 800 ? FontWeight.w800 : FontWeight.w700,
    letterSpacing: letterSpacing,
    height: height,
  );

  /// Big words (the splash, "Le lien est fait").
  static TextStyle logo(double size) => display(size: size, height: 1);

  static TextStyle body({
    double size = 15,
    double weight = 400,
    double? height,
    Color? color,
  }) {
    final scaled = size * bodyScale;
    return TextStyle(
      fontFamily: LiaFonts.body,
      package: LiaFonts.package,
      fontSize: scaled,
      fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
      fontVariations: [
        FontVariation('wght', weight),
        FontVariation('opsz', scaled.clamp(9, 40).toDouble()),
      ],
      // A line height given in pixels follows the scaled size.
      height: height,
      color: color,
    );
  }

  /// Codes and amounts: DM Sans with tabular figures (no separate mono font).
  static TextStyle mono({double size = 15, double weight = 500}) =>
      body(size: size, weight: weight).copyWith(
        letterSpacing: size * 0.02,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextTheme textTheme(Color ink, Color muted) => TextTheme(
    // .h1
    headlineLarge: display(size: 32).copyWith(color: ink),
    // .h2
    headlineMedium: display(
      size: 22,
      weight: 700,
      letterSpacing: -0.2,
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
