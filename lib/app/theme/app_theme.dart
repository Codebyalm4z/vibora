import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';

/// Application theme definitions built from VIBORA's rich "Mumbai Royalty" tokens.
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.royalBurgundy,
      onPrimary: AppColors.richWarmIvory,
      primaryContainer: AppColors.warmSand,
      onPrimaryContainer: AppColors.deepEspresso,
      secondary: AppColors.deepForestGreen,
      onSecondary: AppColors.richWarmIvory,
      secondaryContainer: AppColors.mutedPistachio,
      onSecondaryContainer: AppColors.deepEspresso,
      tertiary: AppColors.burntTerracotta,
      onTertiary: AppColors.richWarmIvory,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.richWarmIvory,
      onSurface: AppColors.deepEspresso,
      surfaceContainerLowest: AppColors.lightCard,
      surfaceContainerLow: AppColors.softCream,
      surfaceContainer: AppColors.warmSand,
      surfaceContainerHigh: AppColors.softChampagne,
      outline: AppColors.softChampagne,
      outlineVariant: AppColors.warmSand,
    );

    final borderRadius = BorderRadius.circular(AppSpacing.radiusSm);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: AppTypography.bodyFontFamily,
      textTheme: AppTypography.textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.richWarmIvory,
        foregroundColor: AppColors.deepEspresso,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderStrong,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightCard,
        hintStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: AppColors.mutedBrown,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(color: AppColors.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: const BorderSide(
            color: AppColors.royalBurgundy,
            width: 1.5,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.softCream,
        selectedColor: AppColors.deepOxblood,
        labelStyle: AppTypography.textTheme.labelMedium?.copyWith(
          color: AppColors.warmCharcoal,
        ),
        secondaryLabelStyle: AppTypography.textTheme.labelMedium?.copyWith(
          color: AppColors.richWarmIvory,
          fontWeight: FontWeight.w600,
        ),
        side: const BorderSide(color: AppColors.borderStrong),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.warmSand,
        indicatorColor: AppColors.deepOxblood,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return AppTypography.textTheme.labelMedium?.copyWith(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.deepOxblood : AppColors.warmCharcoal,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 20,
            color: isSelected
                ? AppColors.richWarmIvory
                : AppColors.warmCharcoal,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.warmSand,
        indicatorColor: AppColors.deepOxblood,
        selectedIconTheme: const IconThemeData(
          size: 20,
          color: AppColors.richWarmIvory,
        ),
        unselectedIconTheme: const IconThemeData(
          size: 20,
          color: AppColors.warmCharcoal,
        ),
        selectedLabelTextStyle: AppTypography.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: AppColors.deepOxblood,
        ),
        unselectedLabelTextStyle: AppTypography.textTheme.labelMedium?.copyWith(
          color: AppColors.warmCharcoal,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.deepOxblood,
        contentTextStyle: AppTypography.textTheme.bodyMedium?.copyWith(
          color: AppColors.richWarmIvory,
        ),
        actionTextColor: AppColors.mutedPistachio,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: borderRadius),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.royalBurgundy,
          foregroundColor: AppColors.richWarmIvory,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.deepEspresso,
          backgroundColor: AppColors.lightCard,
          side: const BorderSide(color: AppColors.burnishedBrass),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(borderRadius: borderRadius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.royalBurgundy),
      ),
    );
  }
}
