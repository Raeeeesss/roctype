import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';

abstract final class WarmEditorialTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: RocTypeColors.paperCanvas,
      fontFamily: RocTypeTypography.sansFamily,
      colorScheme: const ColorScheme.light(
        primary: RocTypeColors.ctaMatteBlack,
        onPrimary: RocTypeColors.ctaTextWhite,
        secondary: RocTypeColors.accentTerracotta,
        onSecondary: RocTypeColors.surfacePure,
        surface: RocTypeColors.surfacePure,
        onSurface: RocTypeColors.inkPrimary,
        outline: RocTypeColors.hairlineBorder,
      ),
      dividerTheme: const DividerThemeData(
        color: RocTypeColors.hairlineBorder,
        thickness: 0.8,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: RocTypeColors.paperCanvas,
        foregroundColor: RocTypeColors.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: RocTypeTypography.uiCardTitle(
          color: RocTypeColors.inkPrimary,
        ),
      ),
    );
  }

  static ThemeData darkPaper() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: RocTypeColors.darkPaperCanvas,
      fontFamily: RocTypeTypography.sansFamily,
      colorScheme: const ColorScheme.dark(
        primary: RocTypeColors.darkCtaPill,
        onPrimary: RocTypeColors.darkCtaText,
        secondary: RocTypeColors.accentTerracotta,
        onSecondary: RocTypeColors.surfacePure,
        surface: RocTypeColors.darkSurfaceCard,
        onSurface: RocTypeColors.darkInkPrimary,
        outline: RocTypeColors.darkHairlineBorder,
      ),
      dividerTheme: const DividerThemeData(
        color: RocTypeColors.darkHairlineBorder,
        thickness: 0.8,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: RocTypeColors.darkPaperCanvas,
        foregroundColor: RocTypeColors.darkInkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: RocTypeTypography.uiCardTitle(
          color: RocTypeColors.darkInkPrimary,
        ),
      ),
    );
  }
}

class DarkEditorialModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void toggle() => state = !state;
  void setDark(bool value) => state = value;
}

final darkEditorialModeProvider =
    NotifierProvider<DarkEditorialModeNotifier, bool>(
  DarkEditorialModeNotifier.new,
);
