// lib/theme.dart
import 'package:flutter/material.dart';

/// THEME E — Navel UI Kit (phone layout)
/// Beige canvas, sand accent, deep-green micro-elements,
/// large radii, soft shadows, premium spacing.

class AppColors {
  // Final best-match palette (Option B - Premium Sand Beige)
  static const Color background = Color(0xFFE8DDC8); // page canvas
  static const Color surface = Color(0xFFF5EFE4); // card surface (lighter)
  static const Color surfaceAlt =
      Color(0xFFDCCFB8); // section background (darker)
  static const Color borderSoft = Color(0xFFE3D7C2); // soft divider

  // Typography
  static const Color textPrimary = Color(0xFF1C2B1E); // deep charcoal-green
  static const Color textSecondary = Color(0xFF6E746D); // muted gray-green
  static const Color textOnDark = Color(0xFFF7F3EC);

  // Accents
  static const Color accent = Color(0xFFE8C59A); // sand / call-to-action
  static const Color accentSoft = Color(0xFFF3DABD);

  // Small deep-green usage
  static const Color primary = Color(0xFF2D4A42);
  static const Color primaryDark = Color(0xFF11332C);

  // States
  static const Color success = Color(0xFF3BAF7A);
  static const Color error = Color(0xFFE36464);
}

class AppRadii {
  static const double card = 28.0;
  static const double smallCard = 16.0;
  static const double pill = 30.0;
  static const double input = 20.0;
  static const double largeCard = 24.0;
}

class AppShadows {
  static const List<BoxShadow> heavy = [
    BoxShadow(
      color: Colors.black26,
      blurRadius: 18,
      offset: Offset(0, 10),
    )
  ];

  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x22000000),
      blurRadius: 8,
      offset: Offset(0, 6),
    )
  ];
}

/// Typography scale (use GoogleFonts if you want later)
class AppTextStyles {
  static const TextStyle headingXL = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.05,
  );

  static const TextStyle headingL = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle headingM = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyL = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.35,
  );

  static const TextStyle bodyM = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.35,
  );

  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textSecondary,
  );
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,

      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: AppColors.primary,
        onPrimary: AppColors.textOnDark,
        secondary: AppColors.accent,
        onSecondary: AppColors.textPrimary,
        background: AppColors.background,
        onBackground: AppColors.textPrimary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        onError: Colors.white,
      ),

      // text
      textTheme: base.textTheme.copyWith(
        displayLarge: AppTextStyles.headingXL,
        headlineMedium: AppTextStyles.headingL,
        titleMedium: AppTextStyles.headingM,
        bodyLarge: AppTextStyles.bodyL,
        bodyMedium: AppTextStyles.bodyM,
        labelMedium: AppTextStyles.label,
      ),

      // AppBar: beige with deep-green icons/text
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.primaryDark),
        titleTextStyle:
            AppTextStyles.headingM.copyWith(color: AppColors.primaryDark),
        centerTitle: false,
      ),

      // Bottom nav: dark-green strip with sand accent when selected
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.primaryDark,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textOnDark,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
      ),

      // Card style
      cardTheme: CardTheme(
        color: AppColors.surface,
        elevation: 6,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card)),
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.textPrimary,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.smallCard)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textOnDark,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.smallCard)),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryDark,
          side: BorderSide(color: AppColors.borderSoft),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.smallCard)),
        ),
      ),

      // Input fields – pill-like
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: BorderSide(color: AppColors.borderSoft),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: BorderSide(color: AppColors.borderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          borderSide: BorderSide(color: AppColors.primary),
        ),
      ),

      // Chips
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.surface,
        labelStyle: AppTextStyles.bodyM.copyWith(color: AppColors.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  /// Optional dark variant (not needed for initial work)
  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.primaryDark,
      cardTheme: CardTheme(
        color: AppColors.surfaceAlt,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card)),
      ),
      textTheme: base.textTheme.apply(
          bodyColor: AppColors.textOnDark, displayColor: AppColors.textOnDark),
    );
  }
}
