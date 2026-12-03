import 'package:flutter/material.dart';

class MikadeTheme {
  static const darkGreen = Color(0xFF143D2B);
  static const deepGreen = Color(0xFF0B2E20);
  static const midGreen = Color(0xFF2D6A4F);
  static const softGreen = Color(0xFF40916C);
  static const lightYellow = Color(0xFFFDE68A);
  static const paleYellow = Color(0xFFFEF3C7);
  static const cardBg = Color(0xFF1C4A35);
  static const white = Colors.white;

  static ThemeData get theme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: deepGreen,
      colorScheme: base.colorScheme.copyWith(
        primary: lightYellow,
        onPrimary: deepGreen,
        secondary: softGreen,
        onSecondary: white,
        surface: cardBg,
        onSurface: white,
        tertiary: midGreen,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: deepGreen,
        foregroundColor: white,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: lightYellow,
        foregroundColor: deepGreen,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return lightYellow;
          return midGreen;
        }),
        checkColor: WidgetStateProperty.all(deepGreen),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        hintStyle: const TextStyle(color: Color(0x80FFFFFF)),
        labelStyle: const TextStyle(color: lightYellow),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightYellow, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lightYellow,
          foregroundColor: deepGreen,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: lightYellow),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: darkGreen,
        selectedItemColor: lightYellow,
        unselectedItemColor: Color(0xFF9CC5B0),
        type: BottomNavigationBarType.fixed,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: lightYellow,
        unselectedLabelColor: Color(0xFF9CC5B0),
        indicatorColor: lightYellow,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardBg,
        contentTextStyle: const TextStyle(color: white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
