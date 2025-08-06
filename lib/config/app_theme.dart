// lib/config/app_theme.dart

import 'package:flutter/material.dart';

/// Professional App Theme Configuration for Insta KYC
///
/// This theme provides a professional trading app design system with:
/// - Primary blue color palette
/// - Status colors (green, orange, red)
/// - Professional typography hierarchy
/// - Consistent spacing system
/// - Material Design 3 components
/// - Light and dark mode support
class AppTheme {
  // =================
  // COLOR PALETTE
  // =================

  /// Primary blue color (professional trading app style)
  static const Color primaryBlue = Color(0xFF3B4BA8);

  /// Success green color
  static const Color successGreen = Color(0xFF16A34A);

  /// Warning orange color
  static const Color warningOrange = Color(0xFFF59E0B);

  /// Error red color
  static const Color errorRed = Color(0xFFDC2626);

  /// Neutral gray colors
  static const Color neutralGray = Color(0xFF6B7280);
  static const Color lightGray = Color(0xFFF3F4F6);
  static const Color darkGray = Color(0xFF374151);

  // =================
  // LIGHT THEME
  // =================

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      // =================
      // COLOR SCHEME
      // =================
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        brightness: Brightness.light,
        primary: primaryBlue,
        onPrimary: Colors.white,
        secondary: successGreen,
        onSecondary: Colors.white,
        error: errorRed,
        onError: Colors.white,
        surface: Colors.white,
        onSurface: darkGray,
        background: lightGray,
        onBackground: darkGray,
      ),

      // =================
      // PRIMARY COLOR
      // =================
      primarySwatch: _createMaterialColor(primaryBlue),
      primaryColor: primaryBlue,

      // =================
      // TYPOGRAPHY
      // =================
      textTheme: const TextTheme(
        // Large headers (20px)
        headlineLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: darkGray,
        ),
        // Medium headers (18px)
        headlineMedium: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: darkGray,
        ),
        // Small headers (16px)
        headlineSmall: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: darkGray,
        ),
        // Large title (18px)
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: darkGray,
        ),
        // Medium title (16px)
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: darkGray,
        ),
        // Small title (14px)
        titleSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: darkGray,
        ),
        // Large body text (16px)
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: darkGray,
        ),
        // Medium body text (14px)
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: darkGray,
        ),
        // Small body text (12px)
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: neutralGray,
        ),
        // Large labels (14px)
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: darkGray,
        ),
        // Medium labels (12px)
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: neutralGray,
        ),
        // Small labels (10px)
        labelSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: neutralGray,
        ),
      ),

      // =================
      // APP BAR THEME
      // =================
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),

      // =================
      // CARD THEME
      // =================
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),

      // =================
      // BUTTON THEMES
      // =================
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: primaryBlue,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: primaryBlue, width: 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),

      // =================
      // INPUT DECORATION THEME
      // =================
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: neutralGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: neutralGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: errorRed, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        hintStyle: const TextStyle(
          color: neutralGray,
          fontSize: 14,
        ),
        labelStyle: const TextStyle(
          color: neutralGray,
          fontSize: 14,
        ),
      ),

      // =================
      // FLOATING ACTION BUTTON THEME
      // =================
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),

      // =================
      // DIVIDER THEME
      // =================
      dividerTheme: const DividerThemeData(
        color: lightGray,
        thickness: 1,
        space: 1,
      ),

      // =================
      // LIST TILE THEME
      // =================
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        titleTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: darkGray,
        ),
        subtitleTextStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: neutralGray,
        ),
      ),
    );
  }

  // =================
  // DARK THEME
  // =================

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // =================
      // COLOR SCHEME
      // =================
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        brightness: Brightness.dark,
        primary: primaryBlue,
        onPrimary: Colors.white,
        secondary: successGreen,
        onSecondary: Colors.white,
        error: errorRed,
        onError: Colors.white,
        surface: const Color(0xFF1F2937),
        onSurface: Colors.white,
        background: const Color(0xFF111827),
        onBackground: Colors.white,
      ),

      // =================
      // PRIMARY COLOR
      // =================
      primarySwatch: _createMaterialColor(primaryBlue),
      primaryColor: primaryBlue,

      // Apply similar theme configurations for dark mode
      // (abbreviated for brevity - extends light theme with dark colors)

      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: const Color(0xFF1F2937),
        surfaceTintColor: Colors.transparent,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1F2937),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  // =================
  // HELPER METHODS
  // =================

  /// Create MaterialColor from Color
  static MaterialColor _createMaterialColor(Color color) {
    List strengths = <double>[.05];
    Map<int, Color> swatch = {};
    final int r = color.red, g = color.green, b = color.blue;

    for (int i = 1; i < 10; i++) {
      strengths.add(0.1 * i);
    }

    for (double strength in strengths) {
      final double ds = 0.5 - strength;
      swatch[(strength * 1000).round()] = Color.fromRGBO(
        r + ((ds < 0 ? r : (255 - r)) * ds).round(),
        g + ((ds < 0 ? g : (255 - g)) * ds).round(),
        b + ((ds < 0 ? b : (255 - b)) * ds).round(),
        1,
      );
    }

    return MaterialColor(color.value, swatch);
  }

  // =================
  // STATUS COLORS
  // =================

  /// Get color for different lead statuses
  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
      case 'mobile_verified':
      case 'email_verified':
      case 'documents_collected':
        return warningOrange;
      case 'under_review':
      case 'on_hold':
        return primaryBlue;
      case 'approved':
      case 'account_opened':
        return successGreen;
      case 'rejected':
      case 'cancelled':
        return errorRed;
      default:
        return neutralGray;
    }
  }
}
