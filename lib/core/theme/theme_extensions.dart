import 'package:flutter/material.dart';

/// BuildContext extension for theme-aware colors
/// Use this instead of AppColors to support dark mode
extension ThemeContext on BuildContext {
  /// Get theme-aware colors based on current theme brightness
  ThemeColors get colors => ThemeColors(this);
}

/// Theme-aware color class that matches AppColors naming
class ThemeColors {
  final BuildContext context;
  ThemeColors(this.context);

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get primary => _isDark ? AppDarkColors.primary : AppColors.primary;
  Color get primaryContainer => _isDark ? AppDarkColors.primaryContainer : AppColors.primaryContainer;
  Color get primaryDim => _isDark ? AppDarkColors.primary : AppColors.primaryDim;
  Color get primaryFixed => _isDark ? AppDarkColors.primary : AppColors.primaryFixed;
  Color get primaryFixedDim => _isDark ? AppDarkColors.primary : AppColors.primaryFixedDim;
  Color get onPrimary => _isDark ? AppDarkColors.onPrimary : AppColors.onPrimary;
  Color get onPrimaryContainer => _isDark ? AppDarkColors.onPrimaryContainer : AppColors.onPrimaryContainer;
  Color get onPrimaryFixed => _isDark ? AppDarkColors.onPrimary : AppColors.onPrimaryFixed;
  Color get onPrimaryFixedVariant => _isDark ? AppDarkColors.onPrimaryContainer : AppColors.onPrimaryFixedVariant;
  Color get inversePrimary => _isDark ? AppDarkColors.inversePrimary : AppColors.inversePrimary;

  Color get secondary => _isDark ? AppDarkColors.secondary : AppColors.secondary;
  Color get secondaryContainer => _isDark ? AppDarkColors.secondaryContainer : AppColors.secondaryContainer;
  Color get secondaryDim => _isDark ? AppDarkColors.secondary : AppColors.secondaryDim;
  Color get secondaryFixed => _isDark ? AppDarkColors.secondaryContainer : AppColors.secondaryFixed;
  Color get secondaryFixedDim => _isDark ? AppDarkColors.secondaryContainer : AppColors.secondaryFixedDim;
  Color get onSecondary => _isDark ? AppDarkColors.onSecondary : AppColors.onSecondary;
  Color get onSecondaryContainer => _isDark ? AppDarkColors.onSecondaryContainer : AppColors.onSecondaryContainer;
  Color get onSecondaryFixed => _isDark ? AppDarkColors.onSecondary : AppColors.onSecondaryFixed;
  Color get onSecondaryFixedVariant => _isDark ? AppDarkColors.onSecondary : AppColors.onSecondaryFixedVariant;

  Color get tertiary => _isDark ? AppDarkColors.tertiary : AppColors.tertiary;
  Color get tertiaryContainer => _isDark ? AppDarkColors.tertiaryContainer : AppColors.tertiaryContainer;
  Color get tertiaryDim => _isDark ? AppDarkColors.tertiary : AppColors.tertiaryDim;
  Color get tertiaryFixed => _isDark ? AppDarkColors.tertiaryContainer : AppColors.tertiaryFixed;
  Color get tertiaryFixedDim => _isDark ? AppDarkColors.tertiaryContainer : AppColors.tertiaryFixedDim;
  Color get onTertiary => _isDark ? AppDarkColors.onTertiary : AppColors.onTertiary;
  Color get onTertiaryContainer => _isDark ? AppDarkColors.onTertiaryContainer : AppColors.onTertiaryContainer;
  Color get onTertiaryFixed => _isDark ? AppDarkColors.onTertiary : AppColors.onTertiaryFixed;
  Color get onTertiaryFixedVariant => _isDark ? AppDarkColors.onTertiary : AppColors.onTertiaryFixedVariant;

  Color get error => _isDark ? AppDarkColors.error : AppColors.error;
  Color get errorContainer => _isDark ? AppDarkColors.errorContainer : AppColors.errorContainer;
  Color get errorDim => _isDark ? AppDarkColors.error : AppColors.errorDim;
  Color get onError => _isDark ? AppDarkColors.onError : AppColors.onError;
  Color get onErrorContainer => _isDark ? AppDarkColors.onErrorContainer : AppColors.onErrorContainer;

  Color get surface => _isDark ? AppDarkColors.surface : AppColors.surface;
  Color get surfaceBright => _isDark ? AppDarkColors.surfaceBright : AppColors.surfaceBright;
  Color get surfaceDim => _isDark ? AppDarkColors.surfaceDim : AppColors.surfaceDim;
  Color get surfaceContainerLowest => _isDark ? AppDarkColors.surfaceContainerLowest : AppColors.surfaceContainerLowest;
  Color get surfaceContainerLow => _isDark ? AppDarkColors.surfaceContainerLow : AppColors.surfaceContainerLow;
  Color get surfaceContainer => _isDark ? AppDarkColors.surfaceContainer : AppColors.surfaceContainer;
  Color get surfaceContainerHigh => _isDark ? AppDarkColors.surfaceContainerHigh : AppColors.surfaceContainerHigh;
  Color get surfaceContainerHighest => _isDark ? AppDarkColors.surfaceContainerHighest : AppColors.surfaceContainerHighest;
  Color get surfaceVariant => _isDark ? AppDarkColors.surfaceVariant : AppColors.surfaceVariant;
  Color get surfaceTint => _isDark ? AppDarkColors.surfaceTint : AppColors.surfaceTint;
  Color get inverseSurface => _isDark ? AppDarkColors.inverseSurface : AppColors.inverseSurface;
  Color get inverseOnSurface => _isDark ? AppDarkColors.inverseOnSurface : AppColors.inverseOnSurface;

  Color get onSurface => _isDark ? AppDarkColors.onSurface : AppColors.onSurface;
  Color get onSurfaceVariant => _isDark ? AppDarkColors.onSurfaceVariant : AppColors.onSurfaceVariant;
  Color get onBackground => _isDark ? AppDarkColors.onBackground : AppColors.onBackground;
  Color get background => _isDark ? AppDarkColors.background : AppColors.background;

  Color get outline => _isDark ? AppDarkColors.outline : AppColors.outline;
  Color get outlineVariant => _isDark ? AppDarkColors.outlineVariant : AppColors.outlineVariant;

  Color get primaryShadow => _isDark ? AppDarkColors.primary.withValues(alpha: 0.33) : AppColors.primaryShadow;
  Color get subtleShadow => AppColors.subtleShadow;
}

// Re-export the color classes for convenience
class AppColors {
  // Primary
  static const Color primary = Color(0xFF4E45E4);
  static const Color primaryContainer = Color(0xFF6760FD);
  static const Color primaryDim = Color(0xFF4135D8);
  static const Color primaryFixed = Color(0xFF6760FD);
  static const Color primaryFixedDim = Color(0xFF5A52F0);
  static const Color onPrimary = Color(0xFFFBF7FF);
  static const Color onPrimaryContainer = Color(0xFF000000);
  static const Color onPrimaryFixed = Color(0xFFFFFFFF);
  static const Color onPrimaryFixedVariant = Color(0xFFEDEAFF);
  static const Color inversePrimary = Color(0xFF8582FF);

  // Secondary
  static const Color secondary = Color(0xFF5E5D72);
  static const Color secondaryContainer = Color(0xFFE3E0F9);
  static const Color secondaryDim = Color(0xFF525166);
  static const Color secondaryFixed = Color(0xFFE3E0F9);
  static const Color secondaryFixedDim = Color(0xFFD5D2EB);
  static const Color onSecondary = Color(0xFFFBF7FF);
  static const Color onSecondaryContainer = Color(0xFF515064);
  static const Color onSecondaryFixed = Color(0xFF3E3D51);
  static const Color onSecondaryFixedVariant = Color(0xFF5B596E);

  // Tertiary
  static const Color tertiary = Color(0xFF755478);
  static const Color tertiaryContainer = Color(0xFFFDD2FD);
  static const Color tertiaryDim = Color(0xFF68486B);
  static const Color tertiaryFixed = Color(0xFFFDD2FD);
  static const Color tertiaryFixedDim = Color(0xFFEEC4EF);
  static const Color onTertiary = Color(0xFFFFF7FA);
  static const Color onTertiaryContainer = Color(0xFF654568);
  static const Color onTertiaryFixed = Color(0xFF513254);
  static const Color onTertiaryFixedVariant = Color(0xFF704E72);

  // Error
  static const Color error = Color(0xFFA8364B);
  static const Color errorContainer = Color(0xFFF97386);
  static const Color errorDim = Color(0xFF6B0221);
  static const Color onError = Color(0xFFFFF7F7);
  static const Color onErrorContainer = Color(0xFF6E0523);

  // Surface hierarchy
  static const Color surface = Color(0xFFF8F9FA);
  static const Color surfaceBright = Color(0xFFF8F9FA);
  static const Color surfaceDim = Color(0xFFD5DBDD);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF1F4F5);
  static const Color surfaceContainer = Color(0xFFEBEEF0);
  static const Color surfaceContainerHigh = Color(0xFFE5E9EB);
  static const Color surfaceContainerHighest = Color(0xFFDEE3E6);
  static const Color surfaceVariant = Color(0xFFDEE3E6);
  static const Color surfaceTint = Color(0xFF4E45E4);
  static const Color inverseSurface = Color(0xFF0C0F10);
  static const Color inverseOnSurface = Color(0xFF9B9D9E);

  // On-surface
  static const Color onSurface = Color(0xFF2D3335);
  static const Color onSurfaceVariant = Color(0xFF5A6062);
  static const Color onBackground = Color(0xFF2D3335);
  static const Color background = Color(0xFFF8F9FA);

  // Outline
  static const Color outline = Color(0xFF767C7E);
  static const Color outlineVariant = Color(0xFFADB3B5);

  // Shadows
  static const Color primaryShadow = Color(0x334E45E4);
  static const Color subtleShadow = Color(0x0A000000);
}

class AppDarkColors {
  static const Color primary = Color(0xFF8582FF);
  static const Color primaryContainer = Color(0xFF3D3599);
  static const Color onPrimary = Color(0xFFFBF7FF);
  static const Color onPrimaryContainer = Color(0xFFEDEAFF);

  static const Color secondary = Color(0xFFC7C4DD);
  static const Color secondaryContainer = Color(0xFF44435A);
  static const Color onSecondary = Color(0xFF1B1B2F);
  static const Color onSecondaryContainer = Color(0xFFE3E0F9);

  static const Color tertiary = Color(0xFFEEC4EF);
  static const Color tertiaryContainer = Color(0xFF5A3D5C);
  static const Color onTertiary = Color(0xFF1F0E20);
  static const Color onTertiaryContainer = Color(0xFFFDD2FD);

  static const Color error = Color(0xFFF97386);
  static const Color errorContainer = Color(0xFF6B0221);
  static const Color onError = Color(0xFFFFF7F7);
  static const Color onErrorContainer = Color(0xFFF97386);

  static const Color surface = Color(0xFF121416);
  static const Color surfaceBright = Color(0xFF2A2D2F);
  static const Color surfaceDim = Color(0xFF0E1011);
  static const Color surfaceContainerLowest = Color(0xFF0A0C0D);
  static const Color surfaceContainerLow = Color(0xFF1A1C1E);
  static const Color surfaceContainer = Color(0xFF1E2022);
  static const Color surfaceContainerHigh = Color(0xFF282A2C);
  static const Color surfaceContainerHighest = Color(0xFF333537);
  static const Color surfaceVariant = Color(0xFF333537);
  static const Color surfaceTint = Color(0xFF8582FF);
  static const Color inverseSurface = Color(0xFFE5E9EB);
  static const Color inverseOnSurface = Color(0xFF2D3335);

  static const Color onSurface = Color(0xFFE3E6E8);
  static const Color onSurfaceVariant = Color(0xFFA0A6A8);
  static const Color onBackground = Color(0xFFE3E6E8);
  static const Color background = Color(0xFF121416);

  static const Color outline = Color(0xFF767C7E);
  static const Color outlineVariant = Color(0xFF464B4D);

  static const Color inversePrimary = Color(0xFF4E45E4);
}
