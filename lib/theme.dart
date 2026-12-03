import 'package:flutter/material.dart';

/// Palette de couleurs courante de Mikadé, sélectionnable dans les Réglages.
class MikadePalette {
  final String name;
  final Color bg;        // fond de l'application
  final Color navBar;    // barre d'onglets
  final Color card;      // cartes
  final Color block;     // blocs / éléments secondaires
  final Color muted;     // texte secondaire
  final Color accent;    // accent principal (boutons, jaune par défaut)
  final Color onAccent;  // texte posé sur l'accent
  final Color lightText; // texte clair sur fond

  const MikadePalette({
    required this.name,
    required this.bg,
    required this.navBar,
    required this.card,
    required this.block,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.lightText,
  });

  static const vertFonce = MikadePalette(
    name: 'Vert foncé',
    bg: Color(0xFF0B2E20),
    navBar: Color(0xFF143D2B),
    card: Color(0xFF1C4A35),
    block: Color(0xFF2D6A4F),
    muted: Color(0xFF9CC5B0),
    accent: Color(0xFFFDE68A),
    onAccent: Color(0xFF0B2E20),
    lightText: Color(0xFFD1E8DB),
  );

  static const rose = MikadePalette(
    name: 'Rose et blanc',
    bg: Color(0xFF4A0E2E),
    navBar: Color(0xFF521238),
    card: Color(0xFF6B1E46),
    block: Color(0xFF8A2E5C),
    muted: Color(0xFFE5B8CC),
    accent: Color(0xFFFFD1E3),
    onAccent: Color(0xFF4A0E2E),
    lightText: Color(0xFFF7DDE9),
  );

  static const bordeaux = MikadePalette(
    name: 'Bordeaux',
    bg: Color(0xFF3A0A14),
    navBar: Color(0xFF470D1E),
    card: Color(0xFF5A1230),
    block: Color(0xFF7B1E45),
    muted: Color(0xFFD9A3B8),
    accent: Color(0xFFFFD8BE),
    onAccent: Color(0xFF3A0A14),
    lightText: Color(0xFFF5DCCB),
  );

  static const bleuNuit = MikadePalette(
    name: 'Bleu nuit',
    bg: Color(0xFF0B1E3D),
    navBar: Color(0xFF102546),
    card: Color(0xFF142C52),
    block: Color(0xFF1F3D6B),
    muted: Color(0xFF9DB8DC),
    accent: Color(0xFFFFD166),
    onAccent: Color(0xFF0B1E3D),
    lightText: Color(0xFFD6E4F8),
  );

  static const violet = MikadePalette(
    name: 'Violet',
    bg: Color(0xFF231042),
    navBar: Color(0xFF2B144E),
    card: Color(0xFF33195C),
    block: Color(0xFF452578),
    muted: Color(0xFFBFA9DE),
    accent: Color(0xFFFFD9F2),
    onAccent: Color(0xFF231042),
    lightText: Color(0xFFE4D5F5),
  );

  static const all = [vertFonce, rose, bordeaux, bleuNuit, violet];

  static MikadePalette byName(String? name) {
    for (final p in all) {
      if (p.name == name) return p;
    }
    return vertFonce;
  }
}

/// Accès global à la palette courante (remplace les couleurs en dur).
class AppColors {
  static String currentName = MikadePalette.vertFonce.name;

  static MikadePalette get palette => MikadePalette.byName(currentName);
  static Color get bg => palette.bg;
  static Color get navBar => palette.navBar;
  static Color get card => palette.card;
  static Color get block => palette.block;
  static Color get muted => palette.muted;
  static Color get accent => palette.accent;
  static Color get onAccent => palette.onAccent;
  static Color get lightText => palette.lightText;
}

class MikadeTheme {
  static ThemeData get theme => themeFor(AppColors.palette);

  static ThemeData themeFor(MikadePalette p) {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: p.bg,
      colorScheme: base.colorScheme.copyWith(
        primary: p.accent,
        onPrimary: p.onAccent,
        secondary: p.block,
        onSecondary: Colors.white,
        surface: p.card,
        onSurface: Colors.white,
        tertiary: p.block,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: Colors.white,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.accent;
          return p.block;
        }),
        checkColor: WidgetStateProperty.all(p.onAccent),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
        labelStyle: TextStyle(color: p.accent),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          minimumSize: const Size.fromHeight(52),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.accent),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: p.navBar,
        selectedItemColor: p.accent,
        unselectedItemColor: p.muted,
        type: BottomNavigationBarType.fixed,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.accent,
        unselectedLabelColor: p.muted,
        indicatorColor: p.accent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.card,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
