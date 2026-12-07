import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';

/// Bundled typography scale for VIBORA.
///
/// Uses local bundled `PlayfairDisplay` for editorial headings and `Inter` for
/// body copy and interface elements — no runtime font downloads required.
abstract final class AppTypography {
  static const String displayFontFamily = 'PlayfairDisplay';
  static const String bodyFontFamily = 'Inter';

  static TextTheme get textTheme => const TextTheme(
    displayLarge: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 40,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.5,
      height: 1.15,
      color: AppColors.textPrimary,
    ),
    displayMedium: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.25,
      height: 1.2,
      color: AppColors.textPrimary,
    ),
    headlineLarge: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 28,
      fontWeight: FontWeight.w600,
      height: 1.25,
      color: AppColors.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 24,
      fontWeight: FontWeight.w500,
      height: 1.3,
      color: AppColors.textPrimary,
    ),
    titleLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.35,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
      height: 1.4,
      color: AppColors.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: AppColors.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: AppColors.textSecondary,
    ),
    labelLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      height: 1.2,
      color: AppColors.textPrimary,
    ),
    labelMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.3,
      height: 1.2,
      color: AppColors.textSecondary,
    ),
    bodySmall: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      color: AppColors.textMuted,
    ),
  );
}
