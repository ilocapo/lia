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
      primary: c.ink,
      onPrimary: c.paper,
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
          backgroundColor: c.ink,
          foregroundColor: c.paper,
          minimumSize: const Size(64, 54),
          padding: const EdgeInsets.symmetric(horizontal: 26),
          shape: pill,
          textStyle: LiaText.body(size: 16, weight: 600),
          animationDuration: LiaDurations.press,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.card,
          foregroundColor: c.ink,
          minimumSize: const Size(64, 54),
          padding: const EdgeInsets.symmetric(horizontal: 26),
          side: BorderSide(color: c.line),
          shape: pill,
          textStyle: LiaText.body(size: 16, weight: 600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.muted,
          minimumSize: const Size(48, 48),
          textStyle: LiaText.body(size: 13, weight: 600),
        ),
      ),
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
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
            weight: 500,
            color: s.contains(WidgetState.selected) ? c.ink : c.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? c.ink : c.muted,
          ),
        ),
      ),
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: brightness,
        primaryColor: c.ink,
        scaffoldBackgroundColor: c.paper,
      ),
    );
  }
}
