import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryDark = Color(0xFF1E1E1E); // Fondo principal oscuro
  static const Color secondaryDark = Color(0xFF2C2C2C); // Fondo curvado inferior y diálogos
  static const Color accentGrey = Color(0xFF4A4A4A); // Botones
  static const Color textWhite = Color(0xFFE0E0E0);
  static const Color textGrey = Color(0xFFAAAAAA);
  static const Color accentGreen = Color(0xFF00C853); // Para detalles como los ojos del icono

  static ThemeData get darkTheme {
    return ThemeData(
      primaryColor: primaryDark,
      scaffoldBackgroundColor: primaryDark,
      brightness: Brightness.dark,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textWhite),
        titleTextStyle: TextStyle(
          color: textWhite,
          fontSize: 20,
          fontWeight: FontWeight.w500,
        ),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: textWhite),
        bodyMedium: TextStyle(color: textWhite),
        titleMedium: TextStyle(color: textGrey),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: textWhite,
          foregroundColor: secondaryDark,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: textWhite,
        foregroundColor: secondaryDark,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: secondaryDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        hintStyle: const TextStyle(color: textGrey),
        labelStyle: const TextStyle(color: textGrey),
      ),
    );
  }
}