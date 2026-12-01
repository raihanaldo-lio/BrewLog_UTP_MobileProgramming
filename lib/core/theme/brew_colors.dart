import 'package:flutter/material.dart';

/// Central colour tokens for BREWLOG. Every widget reads colours through
/// `context.brew` - never hard-coded - so Light/Dark stay consistent everywhere.
@immutable
class BrewColors extends ThemeExtension<BrewColors> {
  const BrewColors({
    required this.canvas,
    required this.surface,
    required this.surfaceAlt,
    required this.text,
    required this.textMuted,
    required this.border,
    required this.accent,
    required this.accentStrong,
    required this.onAccentStrong,
    required this.success,
    required this.danger,
    required this.coffee,
    required this.crema,
  });

  /// Page background.
  final Color canvas;

  /// Cards, sheets, inputs, bottom navigation.
  final Color surface;

  /// Subtle tonal blocks (placeholders, stat strips).
  final Color surfaceAlt;

  /// Primary text.
  final Color text;

  /// Secondary text / metadata.
  final Color textMuted;

  /// Hairlines and outlines.
  final Color border;

  /// Brand accent (icons, highlights, stars).
  final Color accent;

  /// Accent for filled buttons and accent-coloured text; tuned for contrast.
  final Color accentStrong;
  final Color onAccentStrong;

  final Color success;
  final Color danger;

  /// Illustration colours (coffee liquid and crema).
  final Color coffee;
  final Color crema;

  // Light mode: canvas #F3EEE5, surface #FFFCF7, text #30231F, accent #A87950
  static const BrewColors light = BrewColors(
    canvas: Color(0xFFF3EEE5),
    surface: Color(0xFFFFFCF7),
    surfaceAlt: Color(0xFFEAE2D4),
    text: Color(0xFF30231F),
    textMuted: Color(0xFF75655B),
    border: Color(0xFFDDD2C0),
    accent: Color(0xFFA87950),
    accentStrong: Color(0xFF8A5F3A),
    onAccentStrong: Color(0xFFFFFCF7),
    success: Color(0xFF4F7A3F),
    danger: Color(0xFFA5473A),
    coffee: Color(0xFF5A3A2A),
    crema: Color(0xFFE9D6BA),
  );

  // Dark mode: canvas #28221E, surface #342C26, text #F0E7DA, accent #C3976D
  static const BrewColors dark = BrewColors(
    canvas: Color(0xFF28221E),
    surface: Color(0xFF342C26),
    surfaceAlt: Color(0xFF3F362F),
    text: Color(0xFFF0E7DA),
    textMuted: Color(0xFFB5A596),
    border: Color(0xFF4D4238),
    accent: Color(0xFFC3976D),
    accentStrong: Color(0xFFC3976D),
    onAccentStrong: Color(0xFF28221E),
    success: Color(0xFF93B67E),
    danger: Color(0xFFE08B7D),
    coffee: Color(0xFF6F4A35),
    crema: Color(0xFFD9BC96),
  );

  @override
  BrewColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceAlt,
    Color? text,
    Color? textMuted,
    Color? border,
    Color? accent,
    Color? accentStrong,
    Color? onAccentStrong,
    Color? success,
    Color? danger,
    Color? coffee,
    Color? crema,
  }) {
    return BrewColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      text: text ?? this.text,
      textMuted: textMuted ?? this.textMuted,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentStrong: accentStrong ?? this.accentStrong,
      onAccentStrong: onAccentStrong ?? this.onAccentStrong,
      success: success ?? this.success,
      danger: danger ?? this.danger,
      coffee: coffee ?? this.coffee,
      crema: crema ?? this.crema,
    );
  }

  @override
  BrewColors lerp(ThemeExtension<BrewColors>? other, double t) {
    if (other is! BrewColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return BrewColors(
      canvas: mix(canvas, other.canvas),
      surface: mix(surface, other.surface),
      surfaceAlt: mix(surfaceAlt, other.surfaceAlt),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      border: mix(border, other.border),
      accent: mix(accent, other.accent),
      accentStrong: mix(accentStrong, other.accentStrong),
      onAccentStrong: mix(onAccentStrong, other.onAccentStrong),
      success: mix(success, other.success),
      danger: mix(danger, other.danger),
      coffee: mix(coffee, other.coffee),
      crema: mix(crema, other.crema),
    );
  }
}

extension BrewThemeContext on BuildContext {
  BrewColors get brew => Theme.of(this).extension<BrewColors>()!;
  TextTheme get tt => Theme.of(this).textTheme;
}

/// Opacity helper that avoids the deprecated `withOpacity` / `.alpha` APIs.
Color tint(Color color, double opacity) =>
    color.withAlpha((opacity.clamp(0.0, 1.0) * 255).round());
