import 'package:material_ui/material_ui.dart';

/// Exact Color Tokens from Part 1.2 of `spec.md` ("Warm Editorial Studio").
abstract final class RocTypeColors {
  /// Main transcription & studio background (warm alabaster paper `#FAF8F5`)
  static const Color paperCanvas = Color(0xFFFAF8F5);

  /// Onboarding outer backdrop & subtle modal header blush fade (`#FCEEE8`)
  static const Color backdropBlush = Color(0xFFFCEEE8);

  /// Top soft linear wash inside permission modal sheet (`#FFF3EC`)
  static const Color sheetHeaderWash = Color(0xFFFFF3EC);

  /// Permission modal sheet, inner settings card, bottom floating waveform dock (`#FFFFFF`)
  static const Color surfacePure = Color(0xFFFFFFFF);

  /// Subtle pressed pill fills, unselected tone chips, inactive keyboard keys (`#F4F0EA`)
  static const Color surfaceSubtle = Color(0xFFF4F0EA);

  /// Warm peach/terracotta radial glow rising behind the bottom waveform dock (`#E8926D` @ 38%)
  static const Color auraTerracottaCore = Color(0x61E8926D);

  /// Outer soft radial falloff blending seamlessly into `paperCanvas` (`#F4B89B` @ 22%)
  static const Color auraPeachEdge = Color(0x38F4B89B);

  /// Highlighted active language link, brand spark emblem, live recording dot (`#D97757`)
  static const Color accentTerracotta = Color(0xFFD97757);

  /// High-contrast editorial serif transcription text & headings (`#1A1918`)
  static const Color inkPrimary = Color(0xFF1A1918);

  /// Helper descriptions, subtitles, caption labels (`#6E6A65`)
  static const Color inkSecondary = Color(0xFF6E6A65);

  /// Inactive waveform bars, subtle dividers, placeholder hints (`#9E9891`)
  static const Color inkMuted = Color(0xFF9E9891);

  /// Center peak active charcoal-grey waveform bars (`#4A4642`)
  static const Color waveformPeak = Color(0xFF4A4642);

  /// Primary pill CTA buttons (`Let's Start`, `Finish`, `Apply Polish`) (`#141413`)
  static const Color ctaMatteBlack = Color(0xFF141413);

  /// Crisp button label text inside `ctaMatteBlack` (`#FFFFFF`)
  static const Color ctaTextWhite = Color(0xFFFFFFFF);

  /// `0.8dp` refined borders on white cards & keyboard container (`#ECE7E1`)
  static const Color hairlineBorder = Color(0xFFECE7E1);

  /// Dimmed warm modal backdrop (`rgba(26, 25, 24, 0.36)`)
  static const Color modalScrimWarm = Color(0x5C1A1918);

  /// Soft warm terracotta dock elevation shadow (`rgba(217, 119, 87, 0.12)`)
  static const Color dockWarmShadow = Color(0x1FD97757);

  /// Verified green status badge for granted permissions (`#2E7D5B`)
  static const Color statusSageGreen = Color(0xFF2E7D5B);
  static const Color statusSageSurface = Color(0xFFEAF5EF);

  /// Optional Dark Editorial Mode (warm obsidian ink, never harsh `#000000`)
  static const Color darkPaperCanvas = Color(0xFF161514);
  static const Color darkSurfaceCard = Color(0xFF211F1D);
  static const Color darkSurfaceSubtle = Color(0xFF2B2825);
  static const Color darkInkPrimary = Color(0xFFF4F0EA);
  static const Color darkInkSecondary = Color(0xFFB5AFA8);
  static const Color darkInkMuted = Color(0xFF7D7770);
  static const Color darkHairlineBorder = Color(0xFF332F2C);
  static const Color darkCtaPill = Color(0xFFF4F0EA);
  static const Color darkCtaText = Color(0xFF141413);
}

final class RocEditorialPalette {
  const RocEditorialPalette({required this.isDark});

  final bool isDark;

  Color get canvas =>
      isDark ? RocTypeColors.darkPaperCanvas : RocTypeColors.paperCanvas;
  Color get card =>
      isDark ? RocTypeColors.darkSurfaceCard : RocTypeColors.surfacePure;
  Color get subtle =>
      isDark ? RocTypeColors.darkSurfaceSubtle : RocTypeColors.surfaceSubtle;
  Color get inkPrimary =>
      isDark ? RocTypeColors.darkInkPrimary : RocTypeColors.inkPrimary;
  Color get inkSecondary =>
      isDark ? RocTypeColors.darkInkSecondary : RocTypeColors.inkSecondary;
  Color get inkMuted =>
      isDark ? RocTypeColors.darkInkMuted : RocTypeColors.inkMuted;
  Color get border =>
      isDark ? RocTypeColors.darkHairlineBorder : RocTypeColors.hairlineBorder;
  Color get ctaFill =>
      isDark ? RocTypeColors.darkCtaPill : RocTypeColors.ctaMatteBlack;
  Color get ctaText =>
      isDark ? RocTypeColors.darkCtaText : RocTypeColors.ctaTextWhite;

  static RocEditorialPalette of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return RocEditorialPalette(isDark: brightness == Brightness.dark);
  }
}
