import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';

/// Bundled Offline Editorial Typography System (`Newsreader` + `Inter` + `NotoSansMalayalam`)
/// matching Part 1.3 of `spec.md`.
abstract final class RocTypeTypography {
  static const String serifFamily = 'Newsreader';
  static const String sansFamily = 'Inter';
  static const List<String> regionalFallbacks = <String>['NotoSansMalayalam'];

  /// Signature Live Output: `Newsreader` Regular 400, 22sp, height 1.48, tracking -0.2
  static TextStyle editorialTranscript({Color? color}) => TextStyle(
        fontFamily: serifFamily,
        fontFamilyFallback: regionalFallbacks,
        fontWeight: FontWeight.w400,
        fontSize: 22,
        height: 1.48,
        letterSpacing: -0.2,
        color: color ?? RocTypeColors.inkPrimary,
      );

  /// Streaming raw interim words before clause polish cross-fade
  static TextStyle editorialStreamingInterim({Color? color}) => TextStyle(
        fontFamily: serifFamily,
        fontFamilyFallback: regionalFallbacks,
        fontWeight: FontWeight.w400,
        fontStyle: FontStyle.italic,
        fontSize: 22,
        height: 1.48,
        letterSpacing: -0.2,
        color: color ?? RocTypeColors.inkMuted,
      );

  /// Modal & Studio Titles: `Newsreader` SemiBold 600, 24sp, tracking -0.3
  static TextStyle editorialSheetTitle({Color? color}) => TextStyle(
        fontFamily: serifFamily,
        fontFamilyFallback: regionalFallbacks,
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 1.24,
        letterSpacing: -0.3,
        color: color ?? RocTypeColors.inkPrimary,
      );

  /// Hero Headline: `Newsreader` Regular 400, 28sp
  static TextStyle editorialHeroPrompt({Color? color}) => TextStyle(
        fontFamily: serifFamily,
        fontFamilyFallback: regionalFallbacks,
        fontWeight: FontWeight.w400,
        fontSize: 28,
        height: 1.25,
        letterSpacing: -0.35,
        color: color ?? RocTypeColors.inkPrimary,
      );

  /// Section & Setup Row Title: `Inter` SemiBold 600, 15sp
  static TextStyle uiCardTitle({Color? color}) => TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: regionalFallbacks,
        fontWeight: FontWeight.w600,
        fontSize: 15,
        height: 1.32,
        letterSpacing: -0.1,
        color: color ?? RocTypeColors.inkPrimary,
      );

  /// Helper descriptions & subtitles: `Inter` Regular 400, 13.5sp, height 1.42
  static TextStyle uiBodyMuted({Color? color}) => TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: regionalFallbacks,
        fontWeight: FontWeight.w400,
        fontSize: 13.5,
        height: 1.42,
        color: color ?? RocTypeColors.inkSecondary,
      );

  /// Primary Pill CTA label: `Inter` SemiBold 600, 15sp
  static TextStyle uiPillCta({Color? color}) => TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: regionalFallbacks,
        fontWeight: FontWeight.w600,
        fontSize: 15,
        height: 1.2,
        letterSpacing: -0.1,
        color: color ?? RocTypeColors.ctaTextWhite,
      );

  /// Footer Micro-Caption & Capsule Pill: `Inter` Medium 500, 12.5sp
  static TextStyle uiFooterCaption({Color? color}) => TextStyle(
        fontFamily: sansFamily,
        fontFamilyFallback: regionalFallbacks,
        fontWeight: FontWeight.w500,
        fontSize: 12.5,
        height: 1.35,
        color: color ?? RocTypeColors.inkMuted,
      );
}
