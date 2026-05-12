// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Pastel renk paleti - Tatlı ve eğlenceli
  static const Color primaryColor = Color(0xFFB8A9C9);
  static const Color secondaryColor = Color(0xFFD4A9A9);
  static const Color accentColor = Color(0xFFF7C59F);
  static const Color goldColor = Color(0xFFE8B74A);
  static const Color darkBg = Color(0xFFFFF8F0);
  static const Color cardBg = Color(0xFFFFF1E6);
  static const Color surfaceBg = Color(0xFFF5EBE0);
  static const Color successColor = Color(0xFF8BC49E);
  static const Color errorColor = Color(0xFFE88B8B);
  static const Color textPrimary = Color(0xFF5D4E60);
  static const Color textSecondary = Color(0xFF8B7E8E);
  static const Color tileBg = Color(0xFFF5E6D8);
  static const Color tileSelected = Color(0xFFB8A9C9);
  static const Color tileExploding = Color(0xFFE88B8B);
  static const Color gridBg = Color(0xFFFAF0E6);

  // Pastel tile renkleri (her hücre için rastgele)
  static const List<Color> pastelTileColors = [
    Color(0xFFE8D5E0), // uçuk lila
    Color(0xFFD4E8D0), // uçuk yeşil
    Color(0xFFF7DFC5), // şeftali
    Color(0xFFD0E0F0), // uçuk mavi
    Color(0xFFF5D5D5), // uçuk pembe
    Color(0xFFF0E6C8), // uçuk sarı
    Color(0xFFD8E8E0), // uçuk mint
    Color(0xFFE0D5F0), // uçuk mor
  ];

  static Color getTileColor(int row, int col) {
    return pastelTileColors[(row * 7 + col * 3) % pastelTileColors.length];
  }

  // Gradient'ler
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFB8A9C9), Color(0xFFD4A9A9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFFFFF8F0), Color(0xFFFFF1E6), Color(0xFFF5EBE0)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFF7DFA5), Color(0xFFE8B74A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF8BC49E), Color(0xFFA8D8B9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: darkBg,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: cardBg,
        error: errorColor,
      ),
      textTheme: GoogleFonts.quicksandTextTheme(
        const TextTheme(
          displayLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
          displayMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
          displaySmall: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
          headlineLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w700),
          headlineMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
          headlineSmall: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
          titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
          titleSmall: TextStyle(color: textSecondary, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(color: textPrimary),
          bodyMedium: TextStyle(color: textSecondary),
          bodySmall: TextStyle(color: textSecondary),
          labelLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          textStyle: GoogleFonts.quicksand(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.quicksand(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // Dekoratif box decoration'lar
  static BoxDecoration get glassDecoration => BoxDecoration(
    color: cardBg,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: secondaryColor.withOpacity(0.3), width: 1.5),
    boxShadow: [
      BoxShadow(
        color: secondaryColor.withOpacity(0.08),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  );

  static BoxDecoration get tileDecoration => BoxDecoration(
    color: tileBg,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: secondaryColor.withOpacity(0.2), width: 1),
    boxShadow: [
      BoxShadow(
        color: Colors.brown.withOpacity(0.08),
        blurRadius: 4,
        offset: const Offset(0, 2),
      ),
    ],
  );

  static BoxDecoration tileSelectedDecoration(Color color) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: Colors.white.withOpacity(0.7), width: 2.5),
    boxShadow: [
      BoxShadow(
        color: color.withOpacity(0.4),
        blurRadius: 10,
        offset: const Offset(0, 3),
      ),
    ],
  );
}
