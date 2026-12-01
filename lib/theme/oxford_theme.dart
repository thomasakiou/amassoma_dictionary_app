import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OxfordColors {
  OxfordColors._();

  static const navy = Color(0xFF002147);
  static const navyDark = Color(0xFF001733);
  static const blue = Color(0xFF1A4B84);
  static const blueTint = Color(0xFFEAF1FA);
  static const gold = Color(0xFFB38728);
  static const goldTint = Color(0xFFFAF4E4);
  static const canvas = Color(0xFFF5F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEDF1F7);
  static const ink = Color(0xFF121A26);
  static const mutedInk = Color(0xFF5A6577);
  static const hairline = Color(0xFFE1E6EE);
  static const errorBg = Color(0xFFFEF2F2);
  static const errorBorder = Color(0xFFFECACA);
  static const errorInk = Color(0xFF991B1B);
}

ThemeData buildOxfordTheme() {
  final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme();
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: OxfordColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: OxfordColors.navy,
      primary: OxfordColors.navy,
      secondary: OxfordColors.blue,
      surface: OxfordColors.surface,
    ),
    textTheme: baseTextTheme.copyWith(
      headlineMedium: GoogleFonts.merriweather(
        fontSize: 22,
        height: 1.3,
        fontWeight: FontWeight.w700,
        color: OxfordColors.ink,
      ),
      titleLarge: GoogleFonts.merriweather(
        fontSize: 18,
        height: 1.35,
        fontWeight: FontWeight.w700,
        color: OxfordColors.ink,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: OxfordColors.ink,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        fontSize: 15,
        height: 1.55,
        color: OxfordColors.ink,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.45,
        color: OxfordColors.ink,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: OxfordColors.navy,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
    ),
    dividerTheme: const DividerThemeData(
      color: OxfordColors.hairline,
      thickness: 1,
      space: 1,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: OxfordColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: OxfordColors.blueTint,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return GoogleFonts.plusJakartaSans(
          color: selected ? OxfordColors.navy : OxfordColors.mutedInk,
          fontSize: 11.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? OxfordColors.navy : OxfordColors.mutedInk,
          size: 22,
        );
      }),
    ),
  );
}
