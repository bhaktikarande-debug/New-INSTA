// lib/config/app_theme.dart - COMPLETE THEME WITH STATUS COLOR SUPPORT

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Trading App Theme - Complete Design System with Status Color Support
///
/// This theme file contains all the design system specifications
/// from the comprehensive Flutter trading app project. It can be
/// imported and used in multiple apps for consistent styling.
///
/// Usage:
/// ```dart
/// MaterialApp(
///   theme: AppTheme.lightTheme,
///   darkTheme: AppTheme.darkTheme,
///   themeMode: ThemeMode.system,
/// )
/// ```
class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // =================
  // COLOR PALETTE
  // =================

  /// Primary brand colors
  static const Color primaryBlue = Color(0xFF3B4BA8);
  static const Color primaryBlueDark = Color(0xFF2A3A7A);

  /// Status colors for financial data
  static const Color successGreen = Color(0xFF16A34A);
  static const Color errorRed = Color(0xFFDC2626);
  static const Color warningOrange = Color(0xFFF59E0B);

  /// Text colors
  static const Color textPrimary = Colors.black;
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textWhite = Colors.white;

  /// Background colors
  static const Color backgroundPrimary = Color(0xFFF8F9FA);
  static const Color backgroundCard = Colors.white;
  static const Color backgroundDark = Color(0xFF1E293B);
  static const Color backgroundCardDark = Color(0xFF334155);

  /// Border and divider colors
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderMedium = Color(0xFFCBD5E1);
  static const Color borderDark = Color(0xFF475569);

  /// Gradient colors for portfolio cards
  static const List<Color> portfolioGradient = [
    Color(0xFF3B4BA8),
    Color(0xFF4F46E5),
    Color(0xFF7C3AED),
  ];

  // =================
  // TYPOGRAPHY
  // =================

  /// Page headers (App bar titles, main headings)
  static const TextStyle pageHeader = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.5,
  );

  /// Section titles (Card headers, section dividers)
  static const TextStyle sectionTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.3,
  );

  /// Body text (Primary content, descriptions)
  static const TextStyle bodyText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    letterSpacing: -0.2,
  );

  /// Labels (Field labels, captions)
  static const TextStyle labelText = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    letterSpacing: 0,
  );

  /// Navigation text (Bottom nav, tab labels)
  static const TextStyle navigationText = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    letterSpacing: 0.2,
  );

  /// Status bar text (Time display)
  static const TextStyle statusBarText = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  /// Financial data styles
  static const TextStyle priceText = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    fontFamily: 'monospace', // For number alignment
  );

  static const TextStyle changePositive = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: successGreen,
    fontFamily: 'monospace',
  );

  static const TextStyle changeNegative = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: errorRed,
    fontFamily: 'monospace',
  );

  // =================
  // SPACING SYSTEM
  // =================

  /// Standard spacing values following 8px grid system
  static const double spacing2 = 2.0;
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing40 = 40.0;
  static const double spacing48 = 48.0;

  /// Component-specific spacing
  static const double statusBarHorizontal = 20.0;
  static const double statusBarVertical = 8.0;
  static const double appBarSpacing = 10.0;
  static const double cardPadding = 16.0;
  static const double listItemPadding = 12.0;

  // =================
  // BORDER RADIUS
  // =================

  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;
  static const double radiusXLarge = 16.0;
  static const double radiusPill = 25.0; // For tab buttons

  /// Specific component radius values
  static const double cardRadius = 12.0;
  static const double buttonRadius = 8.0;
  static const double tabRadius = 25.0;
  static const double iconRadius = 4.0;

  // =================
  // ICON SIZES
  // =================

  static const double iconSmall = 16.0;
  static const double iconMedium = 18.0;
  static const double iconLarge = 24.0;
  static const double iconXLarge = 32.0;

  /// Navigation and status icons
  static const double bottomNavIcon = 24.0;
  static const double appBarIcon = 18.0;
  static const double statusIcon = 15.0;
  static const double batteryIconWidth = 24.0;
  static const double batteryIconHeight = 12.0;

  // =================
  // ELEVATION SYSTEM
  // =================

  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
  static const double elevationModal = 16.0;

  // =================
  // ANIMATION DURATIONS
  // =================

  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // =================
  // STATUS COLOR SUPPORT - NEW METHOD
  // =================

  /// Get status color for lead status display
  static Color getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return warningOrange;
      case 'emailVerified':
        return Colors.blue;
      case 'panVerified':
        return Colors.purple;
      case 'bankRegistered':
        return Colors.indigo;
      case 'basicDetailsCompleted':
        return Colors.teal;
      case 'inProgress':
        return Colors.cyan;
      case 'documentsUploaded':
        return primaryBlue;
      case 'esignCompleted':
        return Colors.deepPurple;
      case 'approved':
        return successGreen;
      case 'converted':
        return Colors.green.shade800;
      case 'rejected':
        return errorRed;
      case 'deleted':
        return Colors.grey;
      default:
        return textSecondary;
    }
  }

  // =================
  // THEME DATA
  // =================

  /// Light theme configuration
  static ThemeData get lightTheme {
    return ThemeData(
      // Core theme
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: backgroundPrimary,

      // Color scheme
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        onPrimary: textWhite,
        secondary: textSecondary,
        onSecondary: textWhite,
        surface: backgroundCard,
        onSurface: textPrimary,
        background: backgroundPrimary,
        onBackground: textPrimary,
        error: errorRed,
        onError: textWhite,
      ),

      // App bar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundCard,
        foregroundColor: textPrimary,
        elevation: elevationLow,
        centerTitle: false,
        titleSpacing: appBarSpacing,
        titleTextStyle: pageHeader,
        iconTheme: IconThemeData(
          color: textPrimary,
          size: appBarIcon,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),

      // Bottom navigation theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: backgroundCard,
        selectedItemColor: primaryBlue,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: elevationMedium,
        selectedLabelStyle: navigationText,
        unselectedLabelStyle: navigationText,
        selectedIconTheme: IconThemeData(size: bottomNavIcon),
        unselectedIconTheme: IconThemeData(size: bottomNavIcon),
      ),

      // Tab bar theme
      tabBarTheme: const TabBarTheme(
        labelColor: textWhite,
        unselectedLabelColor: textSecondary,
        labelStyle: bodyText,
        unselectedLabelStyle: bodyText,
        indicator: BoxDecoration(),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
      ),

      // Card theme
      cardTheme: CardTheme(
        color: backgroundCard,
        elevation: elevationLow,
        margin: const EdgeInsets.all(spacing8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),

      // Button themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: textWhite,
          elevation: elevationMedium,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing20,
            vertical: spacing12,
          ),
          textStyle: bodyText.copyWith(
            fontWeight: FontWeight.w600,
            color: textWhite,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing16,
            vertical: spacing8,
          ),
          textStyle: bodyText.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryBlue,
          side: const BorderSide(color: primaryBlue, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing20,
            vertical: spacing12,
          ),
          textStyle: bodyText.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: errorRed),
        ),
        contentPadding: const EdgeInsets.all(spacing16),
        labelStyle: labelText,
        hintStyle: labelText.copyWith(color: textMuted),
      ),

      // List tile theme
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing16,
          vertical: spacing8,
        ),
        titleTextStyle: bodyText,
        subtitleTextStyle: labelText,
        iconColor: textSecondary,
      ),

      // Divider theme
      dividerTheme: const DividerThemeData(
        color: borderLight,
        thickness: 1,
        space: 1,
      ),

      // Icon theme
      iconTheme: const IconThemeData(
        color: textSecondary,
        size: iconLarge,
      ),
    );
  }

  /// Dark theme configuration
  static ThemeData get darkTheme {
    return ThemeData(
      // Core theme
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryBlue,
      scaffoldBackgroundColor: backgroundDark,

      // Color scheme
      colorScheme: const ColorScheme.dark(
        primary: primaryBlue,
        onPrimary: textWhite,
        secondary: textMuted,
        onSecondary: textWhite,
        surface: backgroundCardDark,
        onSurface: textWhite,
        background: backgroundDark,
        onBackground: textWhite,
        error: errorRed,
        onError: textWhite,
      ),

      // App bar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundCardDark,
        foregroundColor: textWhite,
        elevation: elevationLow,
        centerTitle: false,
        titleSpacing: appBarSpacing,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: textWhite,
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(
          color: textWhite,
          size: appBarIcon,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),

      // Bottom navigation theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: backgroundCardDark,
        selectedItemColor: primaryBlue,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: elevationMedium,
        selectedLabelStyle: navigationText,
        unselectedLabelStyle: navigationText,
        selectedIconTheme: IconThemeData(size: bottomNavIcon),
        unselectedIconTheme: IconThemeData(size: bottomNavIcon),
      ),

      // Card theme
      cardTheme: CardTheme(
        color: backgroundCardDark,
        elevation: elevationLow,
        margin: const EdgeInsets.all(spacing8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),

      // Button themes (same as light but with dark surface awareness)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: textWhite,
          elevation: elevationMedium,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: spacing20,
            vertical: spacing12,
          ),
        ),
      ),

      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primaryBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.all(spacing16),
        labelStyle: labelText.copyWith(color: textMuted),
        hintStyle: labelText.copyWith(color: textMuted),
      ),

      // Divider theme
      dividerTheme: const DividerThemeData(
        color: borderDark,
        thickness: 1,
        space: 1,
      ),

      // Icon theme
      iconTheme: const IconThemeData(
        color: textMuted,
        size: iconLarge,
      ),
    );
  }

  // =================
  // COMPONENT STYLES
  // =================

  /// Status bar component decoration
  static BoxDecoration get statusBarDecoration => const BoxDecoration(
        color: backgroundCard,
        border: Border(
          bottom: BorderSide(color: borderLight, width: 0.5),
        ),
      );

  /// Portfolio summary card gradient decoration
  static BoxDecoration get portfolioCardDecoration => BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: portfolioGradient,
        ),
        borderRadius: BorderRadius.circular(cardRadius),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      );

  /// Standard card decoration
  static BoxDecoration get cardDecoration => BoxDecoration(
        color: backgroundCard,
        borderRadius: BorderRadius.circular(cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      );

  /// Tab button decoration (active state)
  static BoxDecoration get activeTabDecoration => BoxDecoration(
        color: primaryBlue,
        borderRadius: BorderRadius.circular(tabRadius),
      );

  /// Tab button decoration (inactive state)
  static BoxDecoration get inactiveTabDecoration => BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(tabRadius),
        border: Border.all(color: borderLight, width: 1),
      );

  /// Bottom navigation active indicator
  static BoxDecoration get activeNavIndicator => const BoxDecoration(
        color: primaryBlue,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(spacing2),
        ),
      );

  // =================
  // HELPER METHODS
  // =================

  /// Get text style for financial change values
  static TextStyle getChangeTextStyle(bool isPositive) {
    return isPositive ? changePositive : changeNegative;
  }

  /// Get color for financial change values
  static Color getChangeColor(bool isPositive) {
    return isPositive ? successGreen : errorRed;
  }

  /// Get icon for financial change direction
  static IconData getChangeIcon(bool isPositive) {
    return isPositive ? Icons.trending_up : Icons.trending_down;
  }

  /// Create gradient container for portfolio cards
  static Container createPortfolioContainer({
    required Widget child,
    EdgeInsets? padding,
  }) {
    return Container(
      padding: padding ?? const EdgeInsets.all(cardPadding),
      decoration: portfolioCardDecoration,
      child: child,
    );
  }

  /// Create standard card container
  static Container createCardContainer({
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
  }) {
    return Container(
      padding: padding ?? const EdgeInsets.all(cardPadding),
      margin: margin ?? const EdgeInsets.all(spacing8),
      decoration: cardDecoration,
      child: child,
    );
  }

  /// Create tab button widget
  static Widget createTabButton({
    required String text,
    required bool isActive,
    required VoidCallback onTap,
    int? badgeCount,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: spacing16,
          vertical: spacing8,
        ),
        decoration: isActive ? activeTabDecoration : inactiveTabDecoration,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: bodyText.copyWith(
                color: isActive ? textWhite : textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (badgeCount != null && badgeCount > 0) ...[
              const SizedBox(width: spacing4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: spacing8,
                  vertical: spacing2,
                ),
                decoration: BoxDecoration(
                  color: isActive ? textWhite : primaryBlue,
                  borderRadius: BorderRadius.circular(spacing12),
                ),
                child: Text(
                  badgeCount.toString(),
                  style: navigationText.copyWith(
                    color: isActive ? primaryBlue : textWhite,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // =================
  // TEXT THEME
  // =================

  /// Complete text theme for app-wide typography
  static TextTheme get textTheme => const TextTheme(
        // Headlines
        headlineLarge: pageHeader,
        headlineMedium: sectionTitle,
        headlineSmall: bodyText,

        // Titles
        titleLarge: sectionTitle,
        titleMedium: bodyText,
        titleSmall: labelText,

        // Body text
        bodyLarge: bodyText,
        bodyMedium: labelText,
        bodySmall: navigationText,

        // Labels
        labelLarge: bodyText,
        labelMedium: labelText,
        labelSmall: navigationText,

        // Display text
        displayLarge: pageHeader,
        displayMedium: sectionTitle,
        displaySmall: bodyText,
      );

  // =================
  // CUSTOM WIDGETS
  // =================

  /// Status bar widget with proper styling
  static Widget buildStatusBar({
    required String time,
    int signalBars = 4,
    bool hasWifi = true,
    int batteryLevel = 80,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: statusBarHorizontal,
        vertical: statusBarVertical,
      ),
      decoration: statusBarDecoration,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Time display
          Text(time, style: statusBarText),

          // Status icons
          Row(
            children: [
              // Signal bars
              ...List.generate(
                  4,
                  (index) => Container(
                        width: spacing2,
                        height: spacing4 + (index * spacing2),
                        margin: const EdgeInsets.only(right: spacing2),
                        decoration: BoxDecoration(
                          color: index < signalBars ? textPrimary : textMuted,
                          borderRadius: BorderRadius.circular(spacing2),
                        ),
                      )),
              const SizedBox(width: spacing8),

              // WiFi icon
              if (hasWifi)
                Icon(
                  Icons.wifi,
                  size: statusIcon,
                  color: textPrimary,
                ),
              const SizedBox(width: spacing8),

              // Battery icon
              Container(
                width: batteryIconWidth,
                height: batteryIconHeight,
                decoration: BoxDecoration(
                  border: Border.all(color: textPrimary, width: 1),
                  borderRadius: BorderRadius.circular(spacing2),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: batteryLevel,
                      child: Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: batteryLevel > 20 ? successGreen : errorRed,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 100 - batteryLevel,
                      child: const SizedBox(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =================
// THEME EXTENSIONS
// =================

/// Custom extension for additional theme properties
extension AppThemeExtension on ThemeData {
  /// Get financial change color based on value
  Color getFinancialColor(double value) {
    if (value > 0) return AppTheme.successGreen;
    if (value < 0) return AppTheme.errorRed;
    return AppTheme.textSecondary;
  }

  /// Get financial change text style
  TextStyle getFinancialTextStyle(double value) {
    return AppTheme.getChangeTextStyle(value >= 0);
  }
}
