import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'fieldnote_palette.dart';

abstract final class AppRadius {
  static const sm = 12.0;
  static const md = 18.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const pill = 999.0;
}

abstract final class AppMotion {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const slow = Duration(milliseconds: 520);

  /// Quick start, long soft landing. Used for most entrances.
  static const emphasized = Cubic(0.2, 0, 0, 1);
  static const spring = Curves.easeOutBack;
}

abstract final class AppTheme {
  static ThemeData get dark => _build(Brightness.dark, FieldnotePalette.dark);
  static ThemeData get light => _build(Brightness.light, FieldnotePalette.light);

  static ThemeData _build(Brightness brightness, FieldnotePalette p) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final isDark = brightness == Brightness.dark;

    final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
        .apply(bodyColor: p.ink, displayColor: p.ink)
        .copyWith(
          displaySmall: GoogleFonts.plusJakartaSans(
            fontSize: 34,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
            color: p.ink,
          ),
          headlineMedium: GoogleFonts.plusJakartaSans(
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
            color: p.ink,
          ),
          titleLarge: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: p.ink,
          ),
          titleMedium: GoogleFonts.plusJakartaSans(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
            color: p.ink,
          ),
          bodyLarge: GoogleFonts.plusJakartaSans(fontSize: 16, height: 1.5, color: p.ink),
          bodyMedium: GoogleFonts.plusJakartaSans(fontSize: 14, height: 1.5, color: p.inkMuted),
          labelLarge: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.1),
          labelMedium: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: p.inkMuted,
          ),
        );

    final scheme = ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: brightness,
    ).copyWith(primary: p.accent, surface: p.surface, onSurface: p.ink, error: p.danger, outline: p.stroke);

    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      textTheme: textTheme,
      extensions: [p],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: p.ink,
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceRaised.withValues(alpha: isDark ? 0.7 : 1),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        hintStyle: textTheme.bodyLarge?.copyWith(color: p.inkSubtle),
        labelStyle: textTheme.bodyLarge?.copyWith(color: p.inkMuted),
        floatingLabelStyle: textTheme.labelMedium?.copyWith(color: p.accent),
        errorStyle: textTheme.labelMedium?.copyWith(color: p.danger, letterSpacing: 0),
        border: border(p.stroke),
        enabledBorder: border(p.stroke),
        focusedBorder: border(p.accent, 1.6),
        errorBorder: border(p.danger.withValues(alpha: 0.7)),
        focusedErrorBorder: border(p.danger, 1.6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.surfaceRaised,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: p.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: p.stroke),
        ),
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.inkSubtle,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      ),
      dividerTheme: DividerThemeData(color: p.stroke, thickness: 1, space: 1),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: 0.3),
        selectionHandleColor: p.accent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
