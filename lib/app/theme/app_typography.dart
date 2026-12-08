import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';

/// Bundled editorial typography system for VIBORA ("Mumbai Royalty").
///
/// - [displayFontFamily] (`DMSerifDisplay`): oversized magazine headlines & masthead
/// - [editorialFontFamily] (`CormorantGaramond`): neighbourhood names & stories
/// - [bodyFontFamily] (`PlusJakartaSans`): modern Gen-Z UI, navigation, & body copy
abstract final class AppTypography {
  static const String displayFontFamily = 'DMSerifDisplay';
  static const String editorialFontFamily = 'CormorantGaramond';
  static const String bodyFontFamily = 'PlusJakartaSans';

  static TextTheme get textTheme => const TextTheme(
    displayLarge: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 44,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.6,
      height: 1.06,
      color: AppColors.textPrimary,
    ),
    displayMedium: TextStyle(
      fontFamily: displayFontFamily,
      fontSize: 34,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.3,
      height: 1.12,
      color: AppColors.textPrimary,
    ),
    headlineLarge: TextStyle(
      fontFamily: editorialFontFamily,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.15,
      color: AppColors.textPrimary,
    ),
    headlineMedium: TextStyle(
      fontFamily: editorialFontFamily,
      fontSize: 26,
      fontWeight: FontWeight.w600,
      height: 1.2,
      color: AppColors.textPrimary,
    ),
    titleLarge: TextStyle(
      fontFamily: editorialFontFamily,
      fontSize: 21,
      fontWeight: FontWeight.w600,
      height: 1.25,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
      height: 1.35,
      color: AppColors.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.55,
      color: AppColors.textPrimary,
    ),
    bodyMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 13.5,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: AppColors.textSecondary,
    ),
    labelLarge: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      height: 1.2,
      color: AppColors.textPrimary,
    ),
    labelMedium: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.4,
      height: 1.25,
      color: AppColors.textSecondary,
    ),
    bodySmall: TextStyle(
      fontFamily: bodyFontFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: AppColors.textMuted,
    ),
  );

  /// Expressive italic pull-quote style for editorial Mumbai storytelling.
  static TextStyle get editorialQuote => const TextStyle(
    fontFamily: editorialFontFamily,
    fontStyle: FontStyle.italic,
    fontSize: 22,
    height: 1.35,
    color: AppColors.deepOxblood,
  );

  /// Tracked uppercase micro-label for section eyebrows and metadata.
  static TextStyle get eyebrow => const TextStyle(
    fontFamily: bodyFontFamily,
    fontSize: 10.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.6,
    height: 1.2,
    color: AppColors.royalBurgundy,
  );

  /// Tabular numeric style for verified stats, counts, and radius badges.
  static TextStyle get statNumber => const TextStyle(
    fontFamily: displayFontFamily,
    fontSize: 28,
    height: 1.05,
    color: AppColors.deepEspresso,
  );
}
