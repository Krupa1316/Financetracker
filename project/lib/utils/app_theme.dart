import 'package:flutter/material.dart';

class AppTheme {
  // Dark Theme Colors
  static const Color darkPrimaryColor = Color(0xFF0A0A0B);      // Deep black
  static const Color darkSurfaceColor = Color(0xFF1A1A1B);      // Dark surface
  static const Color darkCardColor = Color(0xFF242426);         // Card background
  static const Color darkBorderColor = Color(0xFF2D2D30);       // Subtle borders
  static const Color darkTextPrimary = Color(0xFFFFFFFF);       // Pure white
  static const Color darkTextSecondary = Color(0xFFB3B3B3);     // Light gray
  static const Color darkTextTertiary = Color(0xFF666666);      // Medium gray
  
  // Light Theme Colors
  static const Color lightPrimaryColor = Color(0xFFFFFFFF);     // Pure white
  static const Color lightSurfaceColor = Color(0xFFFAFAFA);     // Light surface
  static const Color lightCardColor = Color(0xFFFFFFFF);        // Card background
  static const Color lightBorderColor = Color(0xFFE0E0E0);      // Light borders
  static const Color lightTextPrimary = Color(0xFF1A1A1A);      // Dark text
  static const Color lightTextSecondary = Color(0xFF666666);    // Medium gray
  static const Color lightTextTertiary = Color(0xFF999999);     // Light gray
  
  // Accent Colors (same for both themes)
  static const Color accentColor = Color(0xFF00D4FF);       // Bright cyan accent
  static const Color accentSecondary = Color(0xFF0099CC);   // Darker cyan
  
  // Semantic Colors (same for both themes)
  static const Color successColor = Color(0xFF00C896);      // Success green
  static const Color errorColor = Color(0xFFFF4757);       // Error red
  static const Color warningColor = Color(0xFFFFB800);      // Warning amber
  
  // Backward compatibility - keeping old static properties (dark theme as default)
  static const Color primaryColor = darkPrimaryColor;
  static const Color surfaceColor = darkSurfaceColor;
  static const Color cardColor = darkCardColor;
  static const Color borderColor = darkBorderColor;
  static const Color textPrimary = darkTextPrimary;
  static const Color textSecondary = darkTextSecondary;
  static const Color textTertiary = darkTextTertiary;

  // Dynamic getters based on theme
  static Color getColor(String colorName, bool isDark) {
    switch (colorName) {
      case 'primary':
        return isDark ? darkPrimaryColor : lightPrimaryColor;
      case 'surface':
        return isDark ? darkSurfaceColor : lightSurfaceColor;
      case 'card':
        return isDark ? darkCardColor : lightCardColor;
      case 'border':
        return isDark ? darkBorderColor : lightBorderColor;
      case 'textPrimary':
        return isDark ? darkTextPrimary : lightTextPrimary;
      case 'textSecondary':
        return isDark ? darkTextSecondary : lightTextSecondary;
      case 'textTertiary':
        return isDark ? darkTextTertiary : lightTextTertiary;
      default:
        return isDark ? darkPrimaryColor : lightPrimaryColor;
    }
  }
  
  // Chart Colors (for data visualization)
  static const List<Color> chartColors = [
    Color(0xFF00D4FF), // Cyan
    Color(0xFF00C896), // Green
    Color(0xFFFFB800), // Amber
    Color(0xFFFF4757), // Red
    Color(0xFF9C88FF), // Purple
    Color(0xFFFF6B9D), // Pink
    Color(0xFF4ECDC4), // Teal
    Color(0xFFFFE66D), // Yellow
  ];

  static ThemeData lightTheme = _buildTheme(Brightness.light);

  static ThemeData darkTheme = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: getColor('primary', isDark),
      
      // Color Scheme
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: accentColor,
        onPrimary: Colors.white,
        secondary: accentSecondary,
        onSecondary: Colors.white,
        surface: getColor('surface', isDark),
        onSurface: getColor('textPrimary', isDark),
        onSurfaceVariant: getColor('textSecondary', isDark),
        outline: getColor('border', isDark),
        outlineVariant: getColor('border', isDark).withOpacity(0.5),
        surfaceContainerHighest: getColor('card', isDark),
        error: errorColor,
        onError: Colors.white,
      ),
      
      // Typography
      textTheme: _buildTextTheme(isDark),
      
      // App Bar
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: getColor('textPrimary', isDark),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: getColor('textPrimary', isDark),
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(
          color: getColor('textPrimary', isDark),
        ),
        actionsIconTheme: IconThemeData(
          color: getColor('textPrimary', isDark),
        ),
        toolbarHeight: 72,
      ),
      
      // Cards
      cardTheme: CardThemeData(
        color: getColor('card', isDark).withOpacity(isDark ? 0.7 : 0.9),
        elevation: isDark ? 0 : 1,
        shadowColor: Colors.black.withOpacity(isDark ? 0.2 : 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: getColor('border', isDark).withOpacity(0.3),
            width: 1,
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      ),
      
      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          elevation: isDark ? 0 : 2,
          shadowColor: isDark ? Colors.transparent : Colors.black.withOpacity(0.1),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
          minimumSize: const Size(120, 48),
        ),
      ),
      
      // Text Buttons
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentColor,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.25,
          ),
        ),
      ),
      
      // Input Fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? getColor('card', isDark) : Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: getColor('border', isDark),
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: getColor('border', isDark),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: accentColor,
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: TextStyle(
          color: getColor('textSecondary', isDark),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      
      // Navigation Bar
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: getColor('surface', isDark),
        surfaceTintColor: Colors.transparent,
        indicatorColor: accentColor.withOpacity(0.2),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: accentColor,
            );
          }
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: getColor('textTertiary', isDark),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(
              color: accentColor,
              size: 24,
            );
          }
          return IconThemeData(
            color: getColor('textTertiary', isDark),
            size: 24,
          );
        }),
        elevation: isDark ? 0 : 1,
        height: 80,
      ),
      
      // Dividers
      dividerTheme: DividerThemeData(
        color: getColor('border', isDark),
        thickness: 1,
        space: 1,
      ),
    );
  }

  static TextTheme _buildTextTheme(bool isDark) {
    final baseColor = getColor('textPrimary', isDark);
    final secondaryColor = getColor('textSecondary', isDark);
    
    return TextTheme(
      // Headlines
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: baseColor,
        letterSpacing: -1.0,
        height: 1.2,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: baseColor,
        letterSpacing: -0.75,
        height: 1.3,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: baseColor,
        letterSpacing: -0.5,
        height: 1.3,
      ),
      
      // Titles
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: -0.25,
        height: 1.4,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: 0,
        height: 1.4,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: 0.1,
        height: 1.4,
      ),
      
      // Body Text
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: baseColor,
        letterSpacing: 0.15,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: baseColor,
        letterSpacing: 0.25,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: secondaryColor,
        letterSpacing: 0.4,
        height: 1.4,
      ),
      
      // Labels
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: baseColor,
        letterSpacing: 0.1,
        height: 1.4,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
        letterSpacing: 0.5,
        height: 1.3,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
        letterSpacing: 0.5,
        height: 1.3,
      ),
    );
  }

  // Priority-based color intensity
  static Color getColorWithPriority(String baseColor, int priority) {
    final color = Color(int.parse(baseColor.replaceFirst('#', '0xFF')));
    
    switch (priority) {
      case 1: // Low - more transparent
        return color.withOpacity(0.6);
      case 2: // Medium - normal
        return color;
      case 3: // High - more saturated
        return Color.lerp(color, accentColor, 0.2) ?? color;
      default:
        return color;
    }
  }

  // Premium user color palette
  static const List<String> userColors = [
    '#00D4FF', // Cyan
    '#00C896', // Green
    '#FFB800', // Amber
    '#FF4757', // Red
    '#9C88FF', // Purple
    '#FF6B9D', // Pink
    '#4ECDC4', // Teal
    '#FFE66D', // Yellow
    '#74B9FF', // Blue
    '#FD79A8', // Rose
  ];

  // Utility methods for consistent spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Border radius constants
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // Animation durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationMedium = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
}