import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'brew_colors.dart';

/// Builds the Light and Dark [ThemeData] from the shared [BrewColors] tokens.
///
/// Typography: Playfair Display for headings, DM Sans for everything else.
class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(BrewColors.light, Brightness.light);
  static ThemeData dark() => _build(BrewColors.dark, Brightness.dark);

  static const double radius = 4;

  static ThemeData _build(BrewColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accentStrong,
      onPrimary: c.onAccentStrong,
      secondary: c.accent,
      onSecondary: c.onAccentStrong,
      error: c.danger,
      onError: c.surface,
      surface: c.surface,
      onSurface: c.text,
      outline: c.border,
      outlineVariant: c.border,
    );

    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final body = GoogleFonts.dmSansTextTheme(base.textTheme)
        .apply(bodyColor: c.text, displayColor: c.text);

    TextStyle serif(TextStyle? style, double size, {double height = 1.15}) {
      return GoogleFonts.playfairDisplay(
        textStyle: style,
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: height,
        letterSpacing: -0.3,
        color: c.text,
      );
    }

    final textTheme = body.copyWith(
      displayLarge: serif(body.displayLarge, 46, height: 1.08),
      displayMedium: serif(body.displayMedium, 36),
      displaySmall: serif(body.displaySmall, 30),
      headlineLarge: serif(body.headlineLarge, 28),
      headlineMedium: serif(body.headlineMedium, 24),
      headlineSmall: serif(body.headlineSmall, 20, height: 1.25),
      titleLarge: serif(body.titleLarge, 18, height: 1.25),
      titleMedium: body.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      titleSmall: body.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: body.bodyLarge?.copyWith(fontSize: 16, height: 1.6),
      bodyMedium: body.bodyMedium?.copyWith(fontSize: 14.5, height: 1.5),
      bodySmall: body.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.45,
        color: c.textMuted,
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelMedium: body.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.6,
        color: c.textMuted,
      ),
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[c],
      splashColor: tint(c.accent, 0.10),
      highlightColor: Colors.transparent,
      hoverColor: tint(c.accent, 0.06),
      dividerColor: c.border,
      dividerTheme: DividerThemeData(color: c.border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: c.text),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.accent),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accentStrong,
        selectionColor: tint(c.accent, 0.30),
        selectionHandleColor: c.accentStrong,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accentStrong,
          foregroundColor: c.onAccentStrong,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: shape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.text,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          side: BorderSide(color: c.text.withAlpha(90)),
          shape: shape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accentStrong,
          minimumSize: const Size(0, 44),
          shape: shape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.text,
          minimumSize: const Size(44, 44),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected) ? c.text : c.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.selected) ? c.canvas : c.text;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: c.border)),
          shape: WidgetStatePropertyAll(shape),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.text,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: c.canvas),
        shape: shape,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.text,
          borderRadius: BorderRadius.circular(radius),
        ),
        textStyle: textTheme.labelMedium?.copyWith(color: c.canvas),
        waitDuration: const Duration(milliseconds: 400),
      ),
    );
  }
}
