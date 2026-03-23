import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

class AppShadows {
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0F4E45E4),
      blurRadius: 48,
      offset: Offset(0, 24),
    ),
  ];

  static const List<BoxShadow> floatingShadow = [
    BoxShadow(
      color: Color(0x334E45E4),
      blurRadius: 32,
      offset: Offset(0, 16),
    ),
  ];

  static const List<BoxShadow> navShadow = [
    BoxShadow(
      color: Color(0x0A000000),
      blurRadius: 40,
      offset: Offset(0, -10),
    ),
  ];
}

class AppTheme {
  static ThemeData get lightTheme {
    final textTheme = GoogleFonts.interTextTheme(
      const TextTheme(
        displayLarge: TextStyle(
          fontSize: 56,
          fontWeight: FontWeight.w900,
          color: AppColors.onSurface,
          letterSpacing: -1.5,
          height: 1.1,
        ),
        displayMedium: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w800,
          color: AppColors.onSurface,
          letterSpacing: -1.0,
          height: 1.1,
        ),
        displaySmall: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: AppColors.onSurface,
          letterSpacing: -0.8,
          height: 1.1,
        ),
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: AppColors.onSurface,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppColors.onSurface,
          letterSpacing: -0.5,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurfaceVariant,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurfaceVariant,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
          letterSpacing: 0.5,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
          letterSpacing: 0.5,
        ),
        labelSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurfaceVariant,
          letterSpacing: 0.8,
        ),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        primaryContainer: AppColors.primaryContainer,
        onPrimary: AppColors.onPrimary,
        onPrimaryContainer: AppColors.onPrimaryContainer,
        secondary: AppColors.secondary,
        secondaryContainer: AppColors.secondaryContainer,
        onSecondary: AppColors.onSecondary,
        onSecondaryContainer: AppColors.onSecondaryContainer,
        tertiary: AppColors.tertiary,
        tertiaryContainer: AppColors.tertiaryContainer,
        onTertiary: AppColors.onTertiary,
        onTertiaryContainer: AppColors.onTertiaryContainer,
        error: AppColors.error,
        errorContainer: AppColors.errorContainer,
        onError: AppColors.onError,
        onErrorContainer: AppColors.onErrorContainer,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        surfaceContainerHighest: AppColors.surfaceContainerHighest,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        inverseSurface: AppColors.inverseSurface,
        inversePrimary: AppColors.inversePrimary,
      ),
      scaffoldBackgroundColor: AppColors.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppColors.primary.withOpacity(0.2),
            width: 1,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(
          color: AppColors.outline,
          fontWeight: FontWeight.w500,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: Colors.transparent,
        thickness: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    final textTheme = GoogleFonts.interTextTheme(
      const TextTheme(
        displayLarge: TextStyle(
          fontSize: 56,
          fontWeight: FontWeight.w900,
          color: AppDarkColors.onSurface,
          letterSpacing: -1.5,
          height: 1.1,
        ),
        displayMedium: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w800,
          color: AppDarkColors.onSurface,
          letterSpacing: -1.0,
          height: 1.1,
        ),
        displaySmall: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.8,
          height: 1.1,
        ),
        headlineLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.5,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppDarkColors.onSurface,
        ),
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppDarkColors.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppDarkColors.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppDarkColors.onSurfaceVariant,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppDarkColors.onSurfaceVariant,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppDarkColors.onSurface,
          letterSpacing: 0.5,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppDarkColors.onSurface,
          letterSpacing: 0.5,
        ),
        labelSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppDarkColors.onSurfaceVariant,
          letterSpacing: 0.8,
        ),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppDarkColors.primary,
        primaryContainer: AppDarkColors.primaryContainer,
        onPrimary: AppDarkColors.onPrimary,
        onPrimaryContainer: AppDarkColors.onPrimaryContainer,
        secondary: AppDarkColors.secondary,
        secondaryContainer: AppDarkColors.secondaryContainer,
        onSecondary: AppDarkColors.onSecondary,
        onSecondaryContainer: AppDarkColors.onSecondaryContainer,
        tertiary: AppDarkColors.tertiary,
        tertiaryContainer: AppDarkColors.tertiaryContainer,
        onTertiary: AppDarkColors.onTertiary,
        onTertiaryContainer: AppDarkColors.onTertiaryContainer,
        error: AppDarkColors.error,
        errorContainer: AppDarkColors.errorContainer,
        onError: AppDarkColors.onError,
        onErrorContainer: AppDarkColors.onErrorContainer,
        surface: AppDarkColors.surface,
        onSurface: AppDarkColors.onSurface,
        surfaceContainerHighest: AppDarkColors.surfaceContainerHighest,
        onSurfaceVariant: AppDarkColors.onSurfaceVariant,
        outline: AppDarkColors.outline,
        outlineVariant: AppDarkColors.outlineVariant,
        inverseSurface: AppDarkColors.inverseSurface,
        inversePrimary: AppDarkColors.inversePrimary,
      ),
      scaffoldBackgroundColor: AppDarkColors.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppDarkColors.onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppDarkColors.onSurface,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppDarkColors.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppDarkColors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: AppDarkColors.primary.withOpacity(0.4),
            width: 1,
          ),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(
          color: AppDarkColors.outline,
          fontWeight: FontWeight.w500,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppDarkColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9999),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: Colors.transparent,
        thickness: 0,
      ),
    );
  }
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
