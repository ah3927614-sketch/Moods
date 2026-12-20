import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData darkTheme(Color accentColor) {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.dark(
        primary: accentColor,
        secondary: accentColor.withOpacity(0.8),
        surface: const Color(0xFF101520),
      ),
      scaffoldBackgroundColor: const Color(0xFF0B0F17),
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
    );
  }

  static TextStyle uiTitle(double size,
      {Color color = Colors.white, FontWeight weight = FontWeight.w700}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  static TextStyle uiBody(double size, {Color color = Colors.white70}) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      color: color,
      height: 1.4,
    );
  }

  static TextStyle arabicStyle(double size, {Color color = Colors.white}) {
    return GoogleFonts.amiri(
      fontSize: size + 4,
      height: 1.9,
      color: color,
      fontWeight: FontWeight.w600,
    );
  }

  static TextStyle urduBodyStyle(double size, {Color color = Colors.white70}) {
    return GoogleFonts.notoNaskhArabic(
      fontSize: size,
      height: 1.95,
      color: color,
    );
  }

  static TextStyle urduTitleStyle(double size, {Color color = Colors.white}) {
    return GoogleFonts.notoNaskhArabic(
      fontSize: size,
      height: 1.5,
      fontWeight: FontWeight.bold,
      color: color,
    );
  }
}
