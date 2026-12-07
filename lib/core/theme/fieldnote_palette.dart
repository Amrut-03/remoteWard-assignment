import 'package:flutter/material.dart';

/// Design tokens that Material's ColorScheme has no slot for: layered surfaces,
/// hairline strokes, the brand gradient and the aurora glow colours.
///
/// Read it with `context.palette`.
@immutable
class FieldnotePalette extends ThemeExtension<FieldnotePalette> {
  const FieldnotePalette({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.stroke,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.accent,
    required this.accentSoft,
    required this.brandGradient,
    required this.auroraColors,
    required this.success,
    required this.warning,
    required this.danger,
    required this.glass,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color stroke;
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;
  final Color accent;
  final Color accentSoft;
  final List<Color> brandGradient;
  final List<Color> auroraColors;
  final Color success;
  final Color warning;
  final Color danger;
  final Color glass;

  LinearGradient get brand =>
      LinearGradient(colors: brandGradient, begin: Alignment.topLeft, end: Alignment.bottomRight);

  static const _iris = Color(0xFF7C6CFF);
  static const _orchid = Color(0xFFB36BFF);
  static const _blush = Color(0xFFFF7AA8);

  static const dark = FieldnotePalette(
    background: Color(0xFF09090F),
    surface: Color(0xFF12121A),
    surfaceRaised: Color(0xFF1B1A25),
    stroke: Color(0x17FFFFFF),
    ink: Color(0xFFF4F3FA),
    inkMuted: Color(0xFFA6A3B8),
    inkSubtle: Color(0xFF6C6A80),
    accent: _iris,
    accentSoft: Color(0x297C6CFF),
    brandGradient: [_iris, _orchid, _blush],
    auroraColors: [Color(0xFF5B4BFF), Color(0xFFB04CFF), Color(0xFF2BB8FF)],
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFFB7185),
    glass: Color(0x0FFFFFFF),
  );

  static const light = FieldnotePalette(
    background: Color(0xFFF6F5FB),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFF0EEF8),
    stroke: Color(0x1A13112B),
    ink: Color(0xFF13112B),
    inkMuted: Color(0xFF5D5A74),
    inkSubtle: Color(0xFF9A97AE),
    accent: Color(0xFF5E4BFF),
    accentSoft: Color(0x1F5E4BFF),
    brandGradient: [Color(0xFF5E4BFF), Color(0xFF9B4BFF), Color(0xFFFF5C93)],
    auroraColors: [Color(0xFFB9B0FF), Color(0xFFE6B8FF), Color(0xFFA8E4FF)],
    success: Color(0xFF059669),
    warning: Color(0xFFD97706),
    danger: Color(0xFFE11D48),
    glass: Color(0xB3FFFFFF),
  );

  @override
  FieldnotePalette copyWith() => this;

  @override
  FieldnotePalette lerp(covariant FieldnotePalette? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    List<Color> l(List<Color> a, List<Color> b) => [for (var i = 0; i < a.length; i++) c(a[i], b[i])];
    return FieldnotePalette(
      background: c(background, other.background),
      surface: c(surface, other.surface),
      surfaceRaised: c(surfaceRaised, other.surfaceRaised),
      stroke: c(stroke, other.stroke),
      ink: c(ink, other.ink),
      inkMuted: c(inkMuted, other.inkMuted),
      inkSubtle: c(inkSubtle, other.inkSubtle),
      accent: c(accent, other.accent),
      accentSoft: c(accentSoft, other.accentSoft),
      brandGradient: l(brandGradient, other.brandGradient),
      auroraColors: l(auroraColors, other.auroraColors),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      danger: c(danger, other.danger),
      glass: c(glass, other.glass),
    );
  }
}

extension PaletteX on BuildContext {
  FieldnotePalette get palette => Theme.of(this).extension<FieldnotePalette>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
