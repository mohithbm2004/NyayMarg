import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Brand Colors - Premium Legal Gold / Deep Charcoal
  static const Color primary       = Color(0xFFFFB800); // Premium Legal Gold
  static const Color primaryDark   = Color(0xFFE5A500);
  static const Color primaryLight  = Color(0xFFFFF8E1);
  
  static const Color secondary      = Color(0xFF111827); // Deep Slate / Black
  static const Color accent         = Color(0xFFFFB800); // Signature Legal Yellow/Gold
  static const Color accentDark     = Color(0xFFE5A500);

  // Backgrounds
  static const Color pageBg        = Color(0xFFF9FAFB);
  static const Color cardBg        = Color(0xFFFFFFFF);
  static const Color inputBg       = Color(0xFFF3F4F6);
  static const Color navBg         = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary   = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF4B5563);
  static const Color textMuted     = Color(0xFF9CA3AF);

  // Functional
  static const Color success       = Color(0xFF10B981);
  static const Color successBg     = Color(0xFFECFDF5);
  static const Color danger        = Color(0xFFEF4444);
  static const Color error         = Color(0xFFEF4444);
  static const Color dangerBg      = Color(0xFFFEF2F2);
  static const Color warning       = Color(0xFFF59E0B);
  static const Color warningBg     = Color(0xFFFFFBEB);
  static const Color info          = Color(0xFFFFB800); // Signature Legal Yellow/Gold
  static const Color infoBg        = Color(0xFFFFF8E1); // Light Yellow/Gold

  // Neutral
  static const Color border        = Color(0xFFE5E7EB);
  static const Color divider       = Color(0xFFF3F4F6);
  static const Color shadow        = Color(0x0A000000);

  // Legacy Aliases (Fixes widespread 'getter not defined' errors)
  static const Color primaryText   = textPrimary;
  static const Color secondaryText = textSecondary;
  static const Color mutedText     = textMuted;
  static const Color accentLight   = primaryLight;
  static const Color infoLight     = infoBg;
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.pageBg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      onPrimary: AppColors.secondary,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      surface: AppColors.cardBg,
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.divider, thickness: 1),
    textTheme: _buildTextTheme(),
    
    // Modern Rounded Card Theme
    cardTheme: const CardThemeData(
      color: AppColors.cardBg,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),

    // High-Fidelity Input Fields
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.danger, width: 1),
      ),
      labelStyle: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.w500),
      hintStyle: GoogleFonts.inter(color: AppColors.textMuted, fontSize: 14),
      prefixIconColor: AppColors.textSecondary,
      suffixIconColor: AppColors.textSecondary,
    ),

    // Premium Button Styles
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.secondary,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
      ).copyWith(
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return AppColors.primary.withValues(alpha: 0.5);
          return AppColors.primary;
        }),
      ),
    ),
    
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        minimumSize: const Size(double.infinity, 56),
        side: const BorderSide(color: AppColors.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 16),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textSecondary,
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),

    // Top Navigation
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.pageBg,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.outfit(
        fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textPrimary,
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 24),
    ),

    // Bottom Navigation
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.navBg,
      elevation: 0,
      indicatorColor: AppColors.primary,
      indicatorShape: const CircleBorder(),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          );
        }
        return GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: Colors.white, size: 24);
        }
        return const IconThemeData(color: AppColors.textSecondary, size: 24);
      }),
    ),
  );

  static TextTheme _buildTextTheme() => GoogleFonts.interTextTheme().copyWith(
    displayLarge:   GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
    displayMedium:  GoogleFonts.outfit(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineLarge:  GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineMedium: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineSmall:  GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleLarge:     GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleMedium:    GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleSmall:     GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    bodyLarge:      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.textPrimary, height: 1.5),
    bodyMedium:     GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.5),
    bodySmall:      GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.textMuted),
  );
}


