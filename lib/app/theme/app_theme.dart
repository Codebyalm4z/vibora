import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';

/// Application theme definitions built from VIBORA design tokens.
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.coffeeBrown,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.softCream,
      onPrimaryContainer: AppColors.deepCharcoal,
      secondary: AppColors.sageGreen,
      onSecondary: AppColors.deepCharcoal,
      secondaryContainer: AppColors.warmBeige,
      onSecondaryContainer: AppColors.deepCharcoal,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.warmIvory,
      onSurface: AppColors.deepCharcoal,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.warmIvory,
      surfaceContainer: AppColors.softCream,
      surfaceContainerHigh: AppColors.warmBeige,
      outline: AppColors.warmBeige,
      outlineVariant: AppColors.softCream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTypography.bodyFontFamily,
      textTheme: AppTypography.textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
        ),
      ),
    );
  }
}
