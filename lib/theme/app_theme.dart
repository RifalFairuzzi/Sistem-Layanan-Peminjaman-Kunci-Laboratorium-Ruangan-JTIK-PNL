import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors - Politeknik Negeri Lhokseumawe & JTIK
  static const Color primaryBlue = Color(0xFF1E3A8A);
  static const Color skyBlue = Color(0xFF0284C7);
  static const Color cobaltBlue = Color(0xFF2563EB);
  static const Color tealAccent = Color(0xFF0D9488);

  // Light Canvas & Surfaces
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F5F9);
  static const Color surfaceHover = Color(0xFFF8FAFC);

  // Status Indicators
  static const Color success = Color(0xFF059669);
  static const Color successLight = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color info = Color(0xFF4F46E5);
  static const Color infoLight = Color(0xFFEEF2FF);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEF2F2);

  // Typography Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Shadows
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.05),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.02),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> islandShadow = [
    BoxShadow(
      color: const Color(0xFF0F172A).withValues(alpha: 0.10),
      blurRadius: 28,
      spreadRadius: 1,
      offset: const Offset(0, 10),
    ),
    BoxShadow(
      color: const Color(0xFF1E3A8A).withValues(alpha: 0.06),
      blurRadius: 12,
      offset: const Offset(0, 2),
    ),
  ];

  // ───── Font Helpers (Plus Jakarta Sans via google_fonts) ─────

  /// Heading Super Bold — untuk judul besar hero
  static TextStyle heroTitle({
    double fontSize = 44,
    Color color = textPrimary,
    double letterSpacing = -1.2,
    double height = 1.22,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );

  /// Heading Section
  static TextStyle sectionTitle({
    double fontSize = 22,
    Color color = textPrimary,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.4,
      );

  /// Card title
  static TextStyle cardTitle({
    double fontSize = 16.5,
    Color color = textPrimary,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: -0.3,
      );

  /// Body Text
  static TextStyle body({
    double fontSize = 14,
    Color color = textSecondary,
    double height = 1.6,
    FontWeight fontWeight = FontWeight.w400,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
      );

  /// Label / Badge Text
  static TextStyle label({
    double fontSize = 11.5,
    Color color = textSecondary,
    FontWeight fontWeight = FontWeight.w600,
    double letterSpacing = 0.2,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
      );

  /// Mono / Technical Label (for hash, code, etc.)
  static TextStyle mono({
    double fontSize = 12,
    Color color = textSecondary,
    FontWeight fontWeight = FontWeight.w500,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );

  static ThemeData get lightTheme {
    final base = GoogleFonts.plusJakartaSansTextTheme();
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: background,
      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        splashFactory: InkSparkle.splashFactory,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          splashFactory: InkSparkle.splashFactory,
        ),
      ),
      textTheme: base.copyWith(
        bodyLarge: base.bodyLarge?.copyWith(color: textPrimary),
        bodyMedium: base.bodyMedium?.copyWith(color: textSecondary),
      ),
      colorScheme: const ColorScheme.light(
        primary: primaryBlue,
        secondary: skyBlue,
        surface: surface,
        error: danger,
      ),
    );
  }
}
