import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color primaryGreen = Color(0xFF123524);
  static const Color primaryGreenLight = Color(0xFF2F6B4F);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color backgroundOffWhite = Color(0xFFF7F7F5);
  static const Color textPrimary = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF6B6B68);
  static const Color borderSubtle = Color(0xFFE7E7E3);
  static const Color errorRed = Color(0xFFB3261E);

  static ThemeData get lightTheme {
    final textTheme = GoogleFonts.manropeTextTheme().copyWith(
      displayLarge: GoogleFonts.manrope(
        color: textPrimary,
        fontWeight: FontWeight.w800,
      ),
      displayMedium: GoogleFonts.manrope(
        color: textPrimary,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: GoogleFonts.manrope(
        color: textPrimary,
        fontWeight: FontWeight.w500,
      ),
      bodyMedium: GoogleFonts.manrope(
        color: textSecondary,
        fontWeight: FontWeight.w400,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        secondary: primaryGreenLight,
        surface: surfaceWhite,
        error: errorRed,
        onPrimary: surfaceWhite,
        onSecondary: surfaceWhite,
        onSurface: textPrimary,
        onError: surfaceWhite,
      ),
      scaffoldBackgroundColor: backgroundOffWhite,
      textTheme: textTheme,
      
      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundOffWhite,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: primaryGreen),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: surfaceWhite,
          elevation: 0,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.manrope(fontWeight: FontWeight.w700),
        ),
      ),
      
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderSubtle, width: 1),
        ),
      ),
      
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceWhite,
        selectedItemColor: primaryGreen,
        unselectedItemColor: textSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
      ),
    );
  }
}
