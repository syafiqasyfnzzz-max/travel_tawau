import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Application Theme Configuration
class AppTheme {
  // Primary Colors
  static const Color primary = Color(0xFF00B4D8);
  static const Color primaryDark = Color(0xFF0096C7);
  static const Color primaryLight = Color(0xFF48CAE4);

  // Secondary Colors
  static const Color secondary = Color(0xFF9D4EDD);
  static const Color secondaryDark = Color(0xFF7209B7);
  static const Color secondaryLight = Color(0xFFC77DFF);

  // Accent Colors
  static const Color accent = Color(0xFFFF006E);
  static const Color accentLight = Color(0xFFFF4D8F);

  // Status Colors
  static const Color success = Color(0xFF06D6A0);
  static const Color warning = Color(0xFFFFBA08);
  static const Color error = Color(0xFFEF476F);
  static const Color info = Color(0xFF118AB2);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFF8F9FA);
  static const Color grey100 = Color(0xFFF1F3F5);
  static const Color grey200 = Color(0xFFE9ECEF);
  static const Color grey300 = Color(0xFFDEE2E6);
  static const Color grey400 = Color(0xFFCED4DA);
  static const Color grey500 = Color(0xFFADB5BD);
  static const Color grey600 = Color(0xFF6C757D);
  static const Color grey700 = Color(0xFF495057);
  static const Color grey800 = Color(0xFF343A40);
  static const Color grey900 = Color(0xFF212529);

  // Background Colors
  static const Color background = Color(0xFFF8FAFB);
  static const Color cardBackground = white;

  // Difficulty Colors
  static const Color difficultyEasy = Color(0xFF06D6A0);
  static const Color difficultyMedium = Color(0xFFFFBA08);
  static const Color difficultyHard = Color(0xFFEF476F);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> get premiumShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.2),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ];

  // Spacing
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing40 = 40.0;
  static const double spacing48 = 48.0;
  static const double spacing64 = 64.0;

  // Border Radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;
  static const double radiusCircle = 999.0;

  // Elevation
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;

  // Font Sizes
  static const double fontSizeXSmall = 12.0;
  static const double fontSizeSmall = 14.0;
  static const double fontSizeMedium = 16.0;
  static const double fontSizeLarge = 18.0;
  static const double fontSizeXLarge = 20.0;
  static const double fontSizeXXLarge = 24.0;
  static const double fontSizeHuge = 32.0;

  // Theme Data
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        error: error,
        surface: cardBackground,
      ),
      scaffoldBackgroundColor: background,
      textTheme: GoogleFonts.interTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: grey900),
        titleTextStyle: GoogleFonts.inter(
          fontSize: fontSizeLarge,
          fontWeight: FontWeight.w600,
          color: grey900,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: spacing24,
            vertical: spacing16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: fontSizeMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          side: const BorderSide(color: primary, width: 2),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing24,
            vertical: spacing16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: fontSizeMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: GoogleFonts.inter(
            fontSize: fontSizeMedium,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spacing16,
          vertical: spacing16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: grey300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: grey300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: error, width: 2),
        ),
        hintStyle: GoogleFonts.inter(color: grey500, fontSize: fontSizeMedium),
        labelStyle: GoogleFonts.inter(color: grey700, fontSize: fontSizeMedium),
      ),
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: elevationLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: primary,
        unselectedItemColor: grey500,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: elevationHigh,
      ),
    );
  }

  // Text Styles
  static TextStyle get h1 => GoogleFonts.inter(
        fontSize: fontSizeHuge,
        fontWeight: FontWeight.bold,
        color: grey900,
      );

  static TextStyle get h2 => GoogleFonts.inter(
        fontSize: fontSizeXXLarge,
        fontWeight: FontWeight.bold,
        color: grey900,
      );

  static TextStyle get h3 => GoogleFonts.inter(
        fontSize: fontSizeXLarge,
        fontWeight: FontWeight.w600,
        color: grey900,
      );

  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: fontSizeLarge,
        fontWeight: FontWeight.normal,
        color: grey800,
      );

  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: fontSizeMedium,
        fontWeight: FontWeight.normal,
        color: grey800,
      );

  static TextStyle get bodySmall => GoogleFonts.inter(
        fontSize: fontSizeSmall,
        fontWeight: FontWeight.normal,
        color: grey700,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: fontSizeXSmall,
        fontWeight: FontWeight.normal,
        color: grey600,
      );

  static TextStyle get button => GoogleFonts.inter(
        fontSize: fontSizeMedium,
        fontWeight: FontWeight.w600,
        color: white,
      );
}
