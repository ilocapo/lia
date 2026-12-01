import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'lia_colors.dart';
import 'lia_motion.dart';
import 'lia_text.dart';

/// Builds the Material theme from the Lia tokens.
abstract final class LiaTheme {
  static ThemeData light() => _build(LiaColors.light, Brightness.light);
  static ThemeData dark() => _build(LiaColors.dark, Brightness.dark);

  static ThemeData _build(LiaColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.sun,
      onPrimary: c.onSun,
      secondary: c.sun,
      onSecondary: c.onSun,
      error: c.err,
      onError: c.paper,
      surface: c.paper,
      onSurface: c.ink,
      surfaceContainerLowest: c.card,
      surfaceContainerLow: c.card,
      surfaceContainer: c.card,
      surfaceContainerHigh: c.soft,
      onSurfaceVariant: c.muted,
      outline: c.line,
      outlineVariant: c.line2,
      inverseSurface: c.night,
      onInverseSurface: c.onNight,
    );
    const pill = StadiumBorder();
    final soft16 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    // Buttons use Baloo 2 (brand book): mango for the main action, an outline otherwise.
    final buttonText = LiaText.display(
      size: 17,
      weight: 700,
      letterSpacing: 0,
      height: 1.1,
    );
    final textTheme = LiaText.textTheme(c.ink, c.muted);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.paper,
      canvasColor: c.paper,
      fontFamily: LiaFonts.body,
      package: LiaFonts.package,
      textTheme: textTheme,
      extensions: [c],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      // Screens slide in; on iOS the edge swipe goes back.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.paper,
        foregroundColor: c.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: LiaText.body(size: 14, color: c.muted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.sun,
          foregroundColor: c.onSun,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 26),
          shape: soft16,
          textStyle: buttonText,
          animationDuration: LiaDurations.press,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: c.ink,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 26),
          side: BorderSide(color: c.ink, width: 2),
          shape: soft16,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.link,
          minimumSize: const Size(48, 48),
          textStyle: LiaText.body(size: 14, weight: 700),
        ),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.line),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.card,
        selectedColor: c.ink,
        side: BorderSide(color: c.line),
        shape: pill,
        labelStyle: LiaText.body(size: 13, weight: 500, color: c.ink),
        secondaryLabelStyle: LiaText.body(
          size: 13,
          weight: 500,
          color: c.paper,
        ),
        showCheckmark: false,
      ),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c.ink, width: 1.5),
        ),
        errorStyle: LiaText.body(size: 12, color: c.err),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        showDragHandle: true,
        dragHandleColor: c.line2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.night,
        contentTextStyle: LiaText.body(size: 14, color: c.onNight),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        indicatorColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => LiaText.body(
            size: 11,
            weight: 700,
            color: s.contains(WidgetState.selected) ? c.link : c.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? c.link : c.muted,
          ),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: c.link,
        scaffoldBackgroundColor: c.paper,
      ),
    );
  }
}
