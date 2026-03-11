import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Color palette
  // Stitch Design Tokens
  static const Color background = Color(0xFF0D1117); // Carbon Black
  static const Color surface = Color(0xFF161B22);
  static const Color surfaceElevated = Color(0xFF1F2937); // Slate Blue
  static const Color border = Color(0xFF30363D);
  static const Color accent = Color(0xFF00E5FF); // Electric Cyan
  static const Color accentGlow = Color(0xFF53F1FF);
  static const Color accentSecondary = Color(0xFFFF00FF); // Cyber Magenta
  static const Color accentRed = Color(0xFFFF3B5C);
  static const Color accentRedGlow = Color(0xFFFF6B82);
  static const Color accentGold = Color(0xFFFFD700);
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textDim = Color(0xFF484F58);
  static const Color scanline = Color(0x0A00FFCC);
  static const Color terminalGreen = Color(0xFF00FF94);
  static const Color statusBar = Color(0xFF010409);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        surface: surface,
        primary: accent,
        secondary: accentGold,
        error: accentRed,
        onSurface: textPrimary,
        onPrimary: Colors.white,
      ),
      textTheme: GoogleFonts.interTextTheme(
        ThemeData.dark().textTheme.copyWith(
          displayLarge: const TextStyle(color: textPrimary, fontWeight: FontWeight.w800, letterSpacing: -1.5),
          displayMedium: const TextStyle(color: textPrimary, fontWeight: FontWeight.w700, letterSpacing: -1.0),
          headlineLarge: const TextStyle(color: textPrimary, fontWeight: FontWeight.w700),
          headlineMedium: const TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
          titleLarge: const TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
          titleMedium: const TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
          bodyLarge: const TextStyle(color: textPrimary),
          bodyMedium: const TextStyle(color: textSecondary),
          bodySmall: GoogleFonts.robotoMono(color: textDim, fontSize: 12),
          labelLarge: TextStyle(color: accent, fontWeight: FontWeight.w600, letterSpacing: 1.5),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: statusBar,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 2,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
    );
  }

  // Gradient presets
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, Color(0xFF4D3FCC)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient redGradient = LinearGradient(
    colors: [accentRed, Color(0xFFCC2044)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [surface, surfaceElevated],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
