import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const _primaryPink = Color(0xFFD95F83);
  static const _secondaryGold = Color(0xFFC99248);
  static const _paper = Color(0xFFFAF9F7);
  static const _softBlush = Color(0xFFFFEEF3);
  static const _line = Color(0xFFE5DFDA);
  static const _textCharcoal = Color(0xFF2B2928);

  /// Brand logo text style using the "Cookie" cursive script font.
  static TextStyle get brandLogoStyle => GoogleFonts.cookie(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        color: _primaryPink,
        letterSpacing: 0.5,
      );

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryPink,
        primary: _primaryPink,
        secondary: _secondaryGold,
        surface: Colors.white,
        surfaceContainerHighest: _paper,
        onSurface: _textCharcoal,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: _paper,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: _textCharcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        shape: const Border(bottom: BorderSide(color: _line)),
        titleTextStyle: GoogleFonts.fraunces(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: _textCharcoal,
          letterSpacing: 1.4,
        ),
      ),
      textTheme: GoogleFonts.nunitoTextTheme(base.textTheme).apply(
        bodyColor: _textCharcoal,
        displayColor: _textCharcoal,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: _line),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: _textCharcoal,
        foregroundColor: Colors.white,
        elevation: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: _primaryPink,
        labelStyle: const TextStyle(color: _textCharcoal),
        secondaryLabelStyle: const TextStyle(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: _line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: _line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: _line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(2),
          borderSide: const BorderSide(color: _textCharcoal, width: 1.2),
        ),
        labelStyle: TextStyle(color: _textCharcoal.withValues(alpha: 0.7)),
        hintStyle: TextStyle(color: _textCharcoal.withValues(alpha: 0.42)),
      ),
      dividerTheme: const DividerThemeData(color: _line, thickness: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 0,
        indicatorColor: _softBlush,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 10,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: _textCharcoal,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? _primaryPink
                : _textCharcoal.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

