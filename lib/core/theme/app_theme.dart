import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // ========== ROYAL BRAND PALETTE ==========
  static const Color ROYAL_BRAND = Color(0xFF6366F1); // Indigo Primary
  static const Color ROYAL_BRAND_DARK = Color(0xFF4F46E5);
  static const Color ROYAL_ACCENT = Color(0xFF10B981); // Emerald Accent
  
  // ========== LIGHT MODE (ROYAL) ==========
  static const Color LIGHT_BACKGROUND = Color(0xFFF8FAFC);
  static const Color LIGHT_SURFACE = Color(0xFFFFFFFF);
  static const Color LIGHT_TEXT_PRIMARY = Color(0xFF0F172A);
  static const Color LIGHT_TEXT_SECONDARY = Color(0xFF64748B);
  static const Color LIGHT_BORDER = Color(0xFFE2E8F0);
  
  // ========== DARK MODE (ROYAL) ==========
  static const Color DARK_BACKGROUND = Color(0xFF0F172A);
  static const Color DARK_SURFACE = Color(0xFF1E293B);
  static const Color DARK_TEXT_PRIMARY = Color(0xFFF8FAFC);
  static const Color DARK_TEXT_SECONDARY = Color(0xFF94A3B8);
  static const Color DARK_BORDER = Color(0xFF334155);

  // Semantic
  static const Color SUCCESS = Color(0xFF10B981);
  static const Color WARNING = Color(0xFFF59E0B);
  static const Color DANGER = Color(0xFFEF4444);
  static const Color INFO = Color(0xFF3B82F6);

  static const Color SUCCESS_DARK = Color(0xFF059669);
  static const Color WARNING_DARK = Color(0xFFD97706);
  static const Color DANGER_DARK = Color(0xFFDC2626);
  static const Color INFO_DARK = Color(0xFF2563EB);

  // Borders & Dividers
  static const Color DARK_BORDER_PROMINENT = Color(0xFF475569);
  static const Color LIGHT_BORDER_PROMINENT = Color(0xFFCBD5E1);
  static const Color DARK_BORDER_SUBTLE = Color(0xFF1E293B);
  static const Color LIGHT_BORDER_SUBTLE = Color(0xFFF1F5F9);

  // Hover & States
  static const Color DARK_HOVER = Color(0xFF334155);
  static const Color LIGHT_HOVER = Color(0xFFF1F5F9);
  
  // Specific UI Elements
  static const Color DARK_PANEL = Color(0xFF1E293B);
  static const Color LIGHT_CARD = Color(0xFFFFFFFF);
  
  // Additional Text Shades
  static const Color DARK_TEXT_TERTIARY = Color(0xFF64748B);
  static const Color LIGHT_TEXT_TERTIARY = Color(0xFF94A3B8);

  // Compatibility (Legacy)
  static const primary = ROYAL_BRAND;
  static const secondary = Color(0xFF64748B);
  static const danger = DANGER;
  static const success = SUCCESS;
  static const warning = WARNING;
  static const info = INFO;
  static const background = LIGHT_BACKGROUND;
  static const surface = LIGHT_SURFACE;
  static const border = LIGHT_BORDER;
  static const textPrimary = LIGHT_TEXT_PRIMARY;
  static const textMuted = LIGHT_TEXT_SECONDARY;
  static const darkBackground = DARK_BACKGROUND;
  static const darkSurface = DARK_SURFACE;
  static const darkBorder = DARK_BORDER;
  static const darkText = DARK_TEXT_PRIMARY;
  static const darkTextMuted = DARK_TEXT_SECONDARY;

  // AppColors Legacy Aliases
  static const STAR_PRIMARY = ROYAL_BRAND;
  static const STAR_BACKGROUND = LIGHT_BACKGROUND;
  static const STAR_BORDER = LIGHT_BORDER;
  static const STAR_TEXT_SECONDARY = LIGHT_TEXT_SECONDARY;
  static const STAR_TEXT = LIGHT_TEXT_PRIMARY;
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
}

class AppTheme {
  static ThemeData get lightTheme => _buildTheme(Brightness.light);
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  
  // System theme proxy (uses system brightness)
  static ThemeData get systemTheme => _buildTheme(Brightness.light); 

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final primaryColor = AppColors.ROYAL_BRAND;
    final backgroundColor = isDark ? AppColors.DARK_BACKGROUND : AppColors.LIGHT_BACKGROUND;
    final surfaceColor = isDark ? AppColors.DARK_SURFACE : AppColors.LIGHT_SURFACE;
    final textColor = isDark ? AppColors.DARK_TEXT_PRIMARY : AppColors.LIGHT_TEXT_PRIMARY;
    final subTextColor = isDark ? AppColors.DARK_TEXT_SECONDARY : AppColors.LIGHT_TEXT_SECONDARY;
    final borderColor = isDark ? AppColors.DARK_BORDER : AppColors.LIGHT_BORDER;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: isDark 
        ? ColorScheme.dark(
            primary: primaryColor,
            secondary: AppColors.ROYAL_ACCENT,
            surface: surfaceColor,
            background: backgroundColor,
            error: AppColors.DANGER,
            onPrimary: Colors.white,
            onSurface: textColor,
          )
        : ColorScheme.light(
            primary: primaryColor,
            secondary: AppColors.ROYAL_ACCENT,
            surface: surfaceColor,
            background: backgroundColor,
            error: AppColors.DANGER,
            onPrimary: Colors.white,
            onSurface: textColor,
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: textColor,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: textColor),
        displayMedium: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: textColor),
        headlineMedium: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: textColor),
        titleLarge: GoogleFonts.outfit(fontWeight: FontWeight.w600, color: textColor),
        bodyLarge: GoogleFonts.inter(color: textColor),
        bodyMedium: GoogleFonts.inter(color: textColor),
        bodySmall: GoogleFonts.inter(color: subTextColor),
      ),
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        labelStyle: TextStyle(color: subTextColor),
        hintStyle: TextStyle(color: subTextColor.withOpacity(0.5)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.outfit(fontWeight: FontWeight.w600, fontSize: 16),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surfaceColor,
        indicatorColor: primaryColor.withOpacity(0.1),
        labelTextStyle: MaterialStateProperty.all(
          GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  // Maintaining starAdminTheme as a legacy wrapper if needed, but pointing to lightTheme
  static ThemeData get starAdminTheme => lightTheme;
}
