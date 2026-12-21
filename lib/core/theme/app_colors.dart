import 'package:flutter/material.dart';

/// VEYA brand color system.
///
/// Calm, reassuring, modern FemTech palette with dedicated
/// feature accents and full dark-mode counterparts.
class AppColors {
  AppColors._();

  // Brand Core (Light)
  static const Color primary = Color(0xFFA78BCE); // Soft lavender
  static const Color primaryDeep = Color(0xFF8B6EB8);
  static const Color primarySoft = Color(0xFFF1EBF8);
  static const Color secondary = Color(0xFF765B91); // Muted plum
  static const Color secondarySoft = Color(0xFFEBE4F2);

  // Neutrals (Light)
  static const Color background = Color(0xFFFAF8FC); // Warm off-white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF4F0F8);
  static const Color border = Color(0xFFE8E2F0);
  static const Color divider = Color(0xFFEEEAF4);

  // Text (Light)
  static const Color textPrimary = Color(0xFF292632); // Deep charcoal
  static const Color textSecondary = Color(0xFF85808D); // Muted grey
  static const Color textTertiary = Color(0xFFA8A3B0);

  // Accents
  static const Color sage = Color(0xFFA7BFA9); // Muted sage
  static const Color sageDeep = Color(0xFF618264);
  static const Color sageSoft = Color(0xFFEDF4EE);

  static const Color rose = Color(0xFFD9A6B3); // Dusty rose
  static const Color roseDeep = Color(0xFFA46173);
  static const Color roseSoft = Color(0xFFF9EFF2);

  // Semantic
  static const Color success = Color(0xFF6E9E79); // Muted green
  static const Color successSoft = Color(0xFFEBF4ED);
  static const Color warning = Color(0xFFC9975C); // Soft amber
  static const Color warningSoft = Color(0xFFFAF1E6);
  static const Color error = Color(0xFFC76E72); // Muted coral/red
  static const Color errorSoft = Color(0xFFFBEBEC);
  static const Color info = Color(0xFF7E92B5);
  static const Color infoSoft = Color(0xFFEEF2F8);

  // Demo badge
  static const Color demoBgLight = Color(0xFFF6ECF2);
  static const Color demoFgLight = Color(0xFF7E4968);
  static const Color demoBgDark = Color(0xFF3A2735);
  static const Color demoFgDark = Color(0xFFE7B8CF);

  // Dark Mode Neutrals (Deep plum + charcoal + muted lavender)
  static const Color darkBackground = Color(0xFF17131E);
  static const Color darkSurface = Color(0xFF221C2C);
  static const Color darkSurfaceAlt = Color(0xFF2C2438);
  static const Color darkBorder = Color(0xFF382F47);
  static const Color darkDivider = Color(0xFF31283F);

  static const Color darkPrimary = Color(0xFFB9A1DB);
  static const Color darkPrimarySoft = Color(0xFF322744);
  static const Color darkSecondary = Color(0xFF9F84BD);

  static const Color darkTextPrimary = Color(0xFFF3EFF7);
  static const Color darkTextSecondary = Color(0xFFABA3B8);
  static const Color darkTextTertiary = Color(0xFF7E768C);

  static const Color darkSage = Color(0xFFAEC7B0);
  static const Color darkSageSoft = Color(0xFF233025);

  static const Color darkRose = Color(0xFFE1B1BD);
  static const Color darkRoseSoft = Color(0xFF37242A);

  static const Color darkSuccessSoft = Color(0xFF213124);
  static const Color darkWarningSoft = Color(0xFF352A1D);
  static const Color darkErrorSoft = Color(0xFF382224);

  // Feature identity accents
  static Color testingAccent(bool isDark) => isDark ? darkPrimary : primaryDeep;
  static Color insightsAccent(bool isDark) => isDark ? darkSecondary : secondary;
  static Color learnAccent(bool isDark) => isDark ? darkSage : sageDeep;
  static Color reportsAccent(bool isDark) => isDark ? darkRose : roseDeep;

  // Soft adaptive helpers
  static Color cardSurface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSurface : surface;

  static Color subtleSurface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkSurfaceAlt
          : surfaceAlt;

  static Color borderColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkBorder : border;

  static Color textMuted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextSecondary
          : textSecondary;

  static Color textMain(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkTextPrimary
          : textPrimary;

  static Color softLavender(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkPrimarySoft
          : primarySoft;

  static Color softSage(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkSageSoft : sageSoft;

  static Color softRose(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkRoseSoft : roseSoft;
}
