import 'package:flutter/material.dart';

/// Identité visuelle officielle du jeu « Sur les traces de la Parole ».
class AppTheme {
  // Palette principale
  static const Color vertProfond = Color(0xFF1B4332);
  static const Color vertMoyen = Color(0xFF2D6A4F);
  static const Color orDoux = Color(0xFFD4AF37);
  static const Color orClair = Color(0xFFF3E5AB);
  static const Color ivoire = Color(0xFFFAF6EE);
  static const Color blancCasse = Color(0xFFF5EFE6);
  static const Color bleuRoyal = Color(0xFF1E3A8A);
  static const Color terracotta = Color(0xFFC25E3E);
  static const Color bordeaux = Color(0xFF722F37);
  static const Color texteSombre = Color(0xFF1F2937);
  static const Color texteDoux = Color(0xFF4B5563);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: vertProfond,
        primary: vertProfond,
        secondary: orDoux,
        surface: ivoire,
        error: bordeaux,
      ),
      scaffoldBackgroundColor: ivoire,
      appBarTheme: const AppBarTheme(
        backgroundColor: vertProfond,
        foregroundColor: ivoire,
        centerTitle: true,
        elevation: 2,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: vertProfond,
          foregroundColor: ivoire,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: blancCasse,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: orDoux, width: 1.2),
        ),
      ),
    );
  }
}
