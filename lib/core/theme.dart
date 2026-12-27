import 'package:flutter/material.dart';

/// Warna mendekati tampilan Figma/web yang terlihat (biru dominan).
/// Kode hex persis Figma belum dapat dipastikan; sesuaikan di sini saja.
const kPrimary = Color(0xFF2563EB);
const kBackground = Color(0xFFEEF2FF);
const kSidebar = Color(0xFF1D4ED8);

ThemeData appTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: kPrimary);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: kPrimary,
      foregroundColor: Colors.white,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}
