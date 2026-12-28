import 'package:flutter/material.dart';
abstract final class ElvanoColors {
  static const background = Color(0xFF080B12);
  static const surface = Color(0xFF151B27);
  static const border = Color(0xFF252D3A);
  static const blue = Color(0xFF0866FF);
  static const lime = Color(0xFFB7FF00);
  static const orange = Color(0xFFFF7518);
  static const muted = Color(0xFF929BAA);
}
abstract final class ElvanoTheme {
  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark, scaffoldBackgroundColor: ElvanoColors.background,
    colorScheme: const ColorScheme.dark(primary: ElvanoColors.blue, secondary: ElvanoColors.lime, surface: ElvanoColors.surface, error: Color(0xFFFF5555)),
    cardColor: ElvanoColors.surface, dividerColor: ElvanoColors.border, useMaterial3: true,
    appBarTheme: const AppBarTheme(backgroundColor: ElvanoColors.background, elevation: 0),
    inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: ElvanoColors.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: ElvanoColors.border))),
  );
}
