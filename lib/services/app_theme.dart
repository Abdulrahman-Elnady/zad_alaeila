import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const gold       = Color(0xFFF5A623);
  static const goldDark   = Color(0xFFC07D0A);
  static const goldLight  = Color(0xFFFFD166);
  static const green      = Color(0xFF2ECC71);
  static const greenDark  = Color(0xFF1A9E52);
  static const red        = Color(0xFFE74C3C);
  static const bg         = Color(0xFF0D1117);
  static const surface    = Color(0xFF161B22);
  static const surface2   = Color(0xFF1C2330);
  static const surface3   = Color(0xFF21293A);
  static const textColor  = Color(0xFFF0F6FC);
  static const textMuted  = Color(0xFF8B949E);

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: green,
          error: red,
          surface: surface,
        ),
        textTheme: GoogleFonts.cairoTextTheme(
          const TextTheme(
            bodyLarge:   TextStyle(color: textColor),
            bodyMedium:  TextStyle(color: textColor),
            titleLarge:  TextStyle(color: textColor, fontWeight: FontWeight.w800),
            titleMedium: TextStyle(color: textColor, fontWeight: FontWeight.w700),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface2,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: gold, width: 1.5),
          ),
          hintStyle: const TextStyle(color: textMuted),
          labelStyle: const TextStyle(color: textMuted),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        cardTheme: CardThemeData(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Colors.white10),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: gold,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
        tabBarTheme: const TabBarThemeData(
          labelColor: Colors.black,
          unselectedLabelColor: textMuted,
          indicatorColor: gold,
        ),
      );
}
