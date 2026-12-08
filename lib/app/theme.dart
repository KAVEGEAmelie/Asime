import 'package:material_ui/material_ui.dart';

/// Couleurs de la charte Asime (référence : docs/Asi — maquettes.pdf).
class AppColors {
  static const bissap = Color(0xFFA3195B);
  static const bissapFonce = Color(0xFF6E0E39);
  static const bissapDoux = Color(0xFFF7DCE7);
  static const mangue = Color(0xFFF2A33A);
  static const mangueDoux = Color(0xFFFFE7C2);
  static const mangueTexte = Color(0xFF7A4A06);
  static const feuille = Color(0xFF2E7D5B);
  static const feuilleDoux = Color(0xFFD8F0E3);
  static const feuilleTexte = Color(0xFF1A5A3E);
  static const piment = Color(0xFFC2410C);
  static const pimentDoux = Color(0xFFFFE1D2);
  static const pimentTexte = Color(0xFF9A3412);
  static const creme = Color(0xFFFFF8F0);
  static const blanc = Color(0xFFFFFFFF);
  static const encre = Color(0xFF2A1B24);
  static const gris = Color(0xFF6E5864);
  static const grisClair = Color(0xFFCDBBC4);
  static const ligne = Color(0xFFF3E8E0);
}

/// Styles de texte (mêmes noms que les styles Figma).
class AppText {
  static const _titre = 'Bricolage';
  static const _corps = 'Jakarta';

  static const ecran = TextStyle(fontFamily: _titre, fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: AppColors.encre);
  static const section = TextStyle(fontFamily: _titre, fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.encre);
  static const montantXL = TextStyle(fontFamily: _titre, fontSize: 40, fontWeight: FontWeight.w800, letterSpacing: -1);
  static const montantM = TextStyle(fontFamily: _titre, fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.encre);
  static const montantS = TextStyle(fontFamily: _titre, fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.encre);
  static const corps = TextStyle(fontFamily: _corps, fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.encre);
  static const fort = TextStyle(fontFamily: _corps, fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.encre);
  static const bouton = TextStyle(fontFamily: _corps, fontSize: 14, fontWeight: FontWeight.w700);
  static const petit = TextStyle(fontFamily: _corps, fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.gris);
  static const etiquette = TextStyle(fontFamily: _corps, fontSize: 12, fontWeight: FontWeight.w800);
  static const nav = TextStyle(fontFamily: _corps, fontSize: 11, fontWeight: FontWeight.w700);
}

ThemeData buildTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.bissap,
    onPrimary: AppColors.blanc,
    secondary: AppColors.mangue,
    onSecondary: AppColors.encre,
    error: AppColors.piment,
    onError: AppColors.blanc,
    surface: AppColors.blanc,
    onSurface: AppColors.encre,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.creme,
    fontFamily: 'Jakarta',
    textTheme: const TextTheme(
      headlineMedium: AppText.ecran,
      titleMedium: AppText.section,
      bodyMedium: AppText.corps,
      bodySmall: AppText.petit,
      labelLarge: AppText.bouton,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 48),
        backgroundColor: AppColors.encre,
        foregroundColor: AppColors.blanc,
        textStyle: AppText.bouton,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.blanc,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      hintStyle: AppText.corps.copyWith(color: AppColors.gris),
    ),
    cardTheme: CardThemeData(
      color: AppColors.blanc,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
  );
}
